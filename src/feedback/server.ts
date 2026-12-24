// The site's server side (Cloudflare Pages Functions in functions/api/), using
// the D1 database bound as FEEDBACK_DB:
// - POST /api/feedback saves learner feedback. Nothing in it identifies the
//   sender. To limit how much one sender can send per day, a hash of the date and
//   the IP address is counted in a table of its own. A hash like that can be
//   turned back by trying all addresses, so those rows go with the first message of a later day.
// - POST /api/usage adds 1 to an anonymous counter (see usage.ts). Crawlers
//   are counted apart from learners.
import { FEEDBACK_LIMITS, parseFeedback } from "./feedback.ts";
import { isCrawler, parseUsage, type CountedDevice } from "./usage.ts";

/** The part of Cloudflare's D1 API used here. */
export interface D1Like {
  prepare(sql: string): {
    bind(...values: unknown[]): {
      run(): Promise<unknown>;
      first<T>(): Promise<T | null>;
    };
  };
}

export interface FeedbackEnv {
  FEEDBACK_DB?: D1Like;
  /** The site's own files, on Cloudflare Pages. */
  ASSETS?: { fetch(url: URL): Promise<Response> };
}

const SCHEMA = `CREATE TABLE IF NOT EXISTS feedback (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  created_at TEXT NOT NULL,
  challenge TEXT NOT NULL,
  kind TEXT NOT NULL,
  rating TEXT,
  comment TEXT,
  hints INTEGER,
  last_check TEXT,
  device TEXT,
  sender TEXT NOT NULL
)`;

const status = (code: number) => new Response(null, { status: code });

const SENDERS_SCHEMA = `CREATE TABLE IF NOT EXISTS senders (
  day TEXT NOT NULL,
  sender TEXT NOT NULL,
  count INTEGER NOT NULL,
  PRIMARY KEY (day, sender)
)`;

/** One connection has a whole /64 of IPv6 addresses, so those count as one. */
export function network(ip: string): string {
  if (!ip.includes(":")) return ip;
  const [start, end] = ip.split("::");
  const groups = start.split(":").filter(Boolean);
  if (end !== undefined) {
    const last = end.split(":").filter(Boolean);
    while (groups.length + last.length < 8) groups.push("0");
    groups.push(...last);
  }
  return groups.slice(0, 4).map((g) => g.toLowerCase().replace(/^0+(?=.)/, "")).join(":");
}

async function senderHash(ip: string, day: string): Promise<string> {
  const bytes = new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(`${day} ${network(ip)}`)));
  return [...bytes.slice(0, 12)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

/** Whether the site has this exercise ("grep-it") or document ("commands/grep"). */
async function exists(name: string, request: Request, env: FeedbackEnv): Promise<boolean> {
  if (!env.ASSETS) return true; // in tests
  for (const path of name.includes("/") ? [name] : [`challenges/${name}`, `practice/${name}`]) {
    if ((await env.ASSETS.fetch(new URL(`/${path}/`, request.url))).ok) return true;
  }
  return false;
}

/** The JSON body of a request from the site's own pages, or the response to send instead. */
async function readBody(request: Request, env: FeedbackEnv): Promise<{ db: D1Like; body: unknown } | Response> {
  const db = env.FEEDBACK_DB;
  if (!db) return status(503);
  if (request.headers.get("Origin") !== new URL(request.url).origin) return status(403);
  if (Number(request.headers.get("Content-Length") ?? 0) > FEEDBACK_LIMITS.body) return status(413);
  const text = await request.text();
  if (text.length > FEEDBACK_LIMITS.body) return status(413);
  try {
    return { db, body: JSON.parse(text) };
  } catch {
    return status(400);
  }
}

const USAGE_SCHEMA = `CREATE TABLE IF NOT EXISTS usage (
  day TEXT NOT NULL,
  challenge TEXT NOT NULL,
  event TEXT NOT NULL,
  device TEXT NOT NULL,
  count INTEGER NOT NULL,
  PRIMARY KEY (day, challenge, event, device)
)`;

export async function handleUsage(request: Request, env: FeedbackEnv, now = new Date()): Promise<Response> {
  const read = await readBody(request, env);
  if (read instanceof Response) return read;
  const usage = parseUsage(read.body);
  if (typeof usage === "string") return new Response(usage, { status: 400 });
  if (!(await exists(usage.challenge, request, env))) return new Response("no such challenge", { status: 400 });
  // Of the User-Agent, only this one word is kept.
  const device: CountedDevice = isCrawler(request.headers.get("User-Agent")) ? "bot" : usage.device;
  await read.db.prepare(USAGE_SCHEMA).bind().run();
  await read.db
    .prepare(
      "INSERT INTO usage (day, challenge, event, device, count) VALUES (?, ?, ?, ?, 1) ON CONFLICT (day, challenge, event, device) DO UPDATE SET count = count + 1",
    )
    .bind(now.toISOString().slice(0, 10), usage.challenge, usage.event, device)
    .run();
  return status(204);
}

export async function handleFeedback(request: Request, env: FeedbackEnv, now = new Date()): Promise<Response> {
  const read = await readBody(request, env);
  if (read instanceof Response) return read;
  const { db, body } = read;
  const feedback = parseFeedback(body);
  if (typeof feedback === "string") return new Response(feedback, { status: 400 });
  if (feedback.spam) return status(204); // the hidden field was filled in: a bot
  if (!(await exists(feedback.challenge, request, env))) return new Response("no such page", { status: 400 });

  const day = now.toISOString().slice(0, 10);
  const sender = await senderHash(request.headers.get("CF-Connecting-IP") ?? "", day);
  await db.prepare(SENDERS_SCHEMA).bind().run();
  await db.prepare("DELETE FROM senders WHERE day <> ?").bind(day).run();
  const sent = await db.prepare("SELECT count FROM senders WHERE day = ? AND sender = ?").bind(day, sender).first<{ count: number }>();
  if ((sent?.count ?? 0) >= FEEDBACK_LIMITS.perSenderPerDay) return status(429);
  await db
    .prepare("INSERT INTO senders (day, sender, count) VALUES (?, ?, 1) ON CONFLICT (day, sender) DO UPDATE SET count = count + 1")
    .bind(day, sender)
    .run();
  await db.prepare(SCHEMA).bind().run();

  await db
    .prepare(
      "INSERT INTO feedback (created_at, challenge, kind, rating, comment, hints, last_check, device, sender) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
    )
    .bind(
      now.toISOString(),
      feedback.challenge,
      feedback.kind,
      feedback.rating ?? null,
      feedback.comment ?? null,
      feedback.hints ?? null,
      feedback.lastCheck ?? null,
      feedback.device ?? null,
      "", // the column is from when the hash was kept here
    )
    .run();
  return status(204);
}
