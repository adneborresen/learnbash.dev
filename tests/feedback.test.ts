// The feedback and usage endpoints (src/feedback/server.ts), with SQLite
// standing in for Cloudflare D1 (both are SQLite, so the SQL is tested as it
// runs there).
import { DatabaseSync } from "node:sqlite";
import { expect, test } from "vitest";
import { FEEDBACK_LIMITS, parseFeedback } from "../src/feedback/feedback.ts";
import { handleFeedback, handleUsage, network, type D1Like } from "../src/feedback/server.ts";
import { isCrawler } from "../src/feedback/usage.ts";

function fakeD1() {
  const sqlite = new DatabaseSync(":memory:");
  const db: D1Like = {
    prepare: (sql) => ({
      bind: (...values) => {
        const stmt = sqlite.prepare(sql);
        const args = values as Array<string | number | null>;
        return {
          run: async () => stmt.run(...args),
          first: async <T,>() => (stmt.get(...args) as T | undefined) ?? null,
        };
      },
    }),
  };
  const rows = () => sqlite.prepare("SELECT * FROM feedback ORDER BY id").all() as Array<Record<string, unknown>>;
  const counts = () => sqlite.prepare("SELECT * FROM usage ORDER BY day, challenge, event, device").all() as Array<Record<string, unknown>>;
  const senders = () => sqlite.prepare("SELECT * FROM senders").all() as Array<Record<string, unknown>>;
  return { db, rows, counts, senders };
}

const ORIGIN = "https://learnbash.dev";
const NOW = new Date("2026-10-18T12:00:00Z");

// What browsers and crawlers send as User-Agent.
const CHROME = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Safari/537.36";
const BROWSERS = [
  CHROME,
  "Mozilla/5.0 (iPhone; CPU iPhone OS 18_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.6 Mobile/15E148 Safari/604.1",
  "Mozilla/5.0 (Linux; Android 16; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Mobile Safari/537.36",
  "Mozilla/5.0 (X11; Linux x86_64; rv:144.0) Gecko/20100101 Firefox/144.0",
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.6 Safari/605.1.15",
  "Mozilla/5.0 (Linux; Android 13; CUBOT NOTE 21) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Mobile Safari/537.36",
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Safari/537.36 Edg/141.0.0.0",
  "Mozilla/5.0 (Linux; Android 14; SAMSUNG SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/28.0 Chrome/130.0.0.0 Mobile Safari/537.36",
];
const GOOGLEBOT =
  "Mozilla/5.0 (Linux; Android 6.0.1; Nexus 5X Build/MMB29P) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Mobile Safari/537.36 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)";
const CRAWLERS = [
  GOOGLEBOT,
  "Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko; compatible; bingbot/2.0; +http://www.bing.com/bingbot.htm) Chrome/116.0.1938.76 Safari/537.36",
  "Mozilla/5.0 (Linux; Android 6.0.1; Nexus 5X Build/MMB29P) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Mobile Safari/537.36 (compatible; GoogleOther)",
  "Mozilla/5.0 (compatible; Google-InspectionTool/1.0;)",
  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) HeadlessChrome/141.0.0.0 Safari/537.36",
  "Mozilla/5.0 (Linux; Android 11; moto g power (2022)) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Mobile Safari/537.36 Chrome-Lighthouse",
  "Mozilla/5.0 (compatible; AhrefsSiteAudit/6.1; +http://ahrefs.com/robot/site-audit)",
  "Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko; compatible; GPTBot/1.2; +https://openai.com/gptbot)",
  "Mozilla/5.0 (compatible; Baiduspider-render/2.0; +http://www.baidu.com/search/spider.html)",
  "Mozilla/5.0 (iPhone; CPU iPhone OS 7_0 like Mac OS X) AppleWebKit/537.51.1 (KHTML, like Gecko) Version/7.0 Mobile/11A465 Safari/9537.53 BingPreview/1.0b",
  "facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)",
];

function post(body: unknown, { origin = ORIGIN, ip = "203.0.113.7", path = "/api/feedback", userAgent = CHROME as string | null } = {}) {
  return new Request(`${ORIGIN}${path}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Origin: origin, "CF-Connecting-IP": ip, ...(userAgent === null ? {} : { "User-Agent": userAgent }) },
    body: typeof body === "string" ? body : JSON.stringify(body),
  });
}

const problem = { challenge: "back-on-track", kind: "problem", comment: "  Hint 3 failed for me  ", hints: 2, lastCheck: "You're in ~/projects.", device: "phone" };

test("accepts reports about exercises and documents, and no other names", () => {
  const report = (challenge: string) => parseFeedback({ challenge, kind: "problem", comment: "A typo." });
  for (const name of ["look-around", "commands/grep", "howto/ask-yes-or-no"]) expect(report(name), name).toMatchObject({ challenge: name });
  for (const name of ["", "/grep", "commands/", "a/b/c", "../x", "Commands/grep", "commands/<b>", "x".repeat(61)]) expect(report(name), name).toBe("bad challenge");
});

test("saves a report with its context, without the sender's address", async () => {
  const { db, rows, senders } = fakeD1();
  expect((await handleFeedback(post(problem), { FEEDBACK_DB: db }, NOW)).status).toBe(204);
  expect((await handleFeedback(post({ challenge: "look-around", kind: "rating", rating: "up" }), { FEEDBACK_DB: db }, NOW)).status).toBe(204);
  const [report, rating] = rows();
  expect(report).toMatchObject({
    created_at: "2026-10-18T12:00:00.000Z",
    challenge: "back-on-track",
    kind: "problem",
    rating: null,
    comment: "Hint 3 failed for me",
    hints: 2,
    last_check: "You're in ~/projects.",
    device: "phone",
  });
  // Nothing in the message tells who sent it.
  expect(report.sender).toBe("");
  expect(JSON.stringify([rows(), senders()])).not.toContain("203.0.113.7");
  expect(senders()).toEqual([{ day: "2026-10-18", sender: expect.stringMatching(/^[0-9a-f]{24}$/), count: 2 }]);
  expect(rating).toMatchObject({ challenge: "look-around", kind: "rating", rating: "up", comment: null });
});

test("rejects invalid feedback", async () => {
  const { db, rows } = fakeD1();
  const send = (body: unknown) => handleFeedback(post(body), { FEEDBACK_DB: db }, NOW).then((r) => r.status);
  expect(await send("not json")).toBe(400);
  expect(await send({ ...problem, challenge: "../etc" })).toBe(400);
  expect(await send({ ...problem, kind: "praise" })).toBe(400);
  expect(await send({ ...problem, comment: "   " })).toBe(400);
  expect(await send({ challenge: "look-around", kind: "rating" })).toBe(400);
  expect(await send({ ...problem, hints: -1 })).toBe(400);
  expect(await send({ ...problem, comment: "x".repeat(FEEDBACK_LIMITS.comment + 1) })).toBe(400);
  expect(await send({ ...problem, comment: "x".repeat(FEEDBACK_LIMITS.body) })).toBe(413);
  expect(rows).toThrow(); // nothing valid arrived, so the table was never even created
});

test("only accepts feedback from the site's own pages", async () => {
  const { db } = fakeD1();
  expect((await handleFeedback(post(problem, { origin: "https://evil.example" }), { FEEDBACK_DB: db }, NOW)).status).toBe(403);
});

test("quietly drops messages that filled in the hidden field", async () => {
  const { db, rows } = fakeD1();
  expect((await handleFeedback(post({ ...problem, website: "http://spam.example" }), { FEEDBACK_DB: db }, NOW)).status).toBe(204);
  expect(rows).toThrow();
});

test("limits how much one sender can send per day", async () => {
  const { db, rows, senders } = fakeD1();
  const send = (ip: string, now = NOW) => handleFeedback(post(problem, { ip }), { FEEDBACK_DB: db }, now).then((r) => r.status);
  for (let i = 0; i < FEEDBACK_LIMITS.perSenderPerDay; i++) expect(await send("198.51.100.1")).toBe(204);
  expect(await send("198.51.100.1")).toBe(429);
  expect(await send("198.51.100.2")).toBe(204); // someone else
  expect(await send("198.51.100.1", new Date("2026-10-19T00:00:01Z"))).toBe(204); // the next day
  expect(rows()).toHaveLength(FEEDBACK_LIMITS.perSenderPerDay + 2);
  expect(senders().map((s) => s.day)).toEqual(["2026-10-19"]); // the day before is gone
});

test("all IPv6 addresses of one connection count as one sender", () => {
  for (const ip of ["2001:db8:1:2:3:4:5:6", "2001:DB8:1:2::9", "2001:0db8:0001:0002::", "2001:db8:1:2:ffff:ffff:ffff:ffff"]) expect(network(ip), ip).toBe("2001:db8:1:2");
  expect(network("2001:db8::1")).toBe("2001:db8:0:0");
  expect(network("::1")).toBe("0:0:0:0");
  expect(network("203.0.113.7")).toBe("203.0.113.7");
});

test("only accepts names of pages that exist", async () => {
  const pages = ["/challenges/look-around/", "/practice/back-on-track/", "/commands/grep/"];
  const ASSETS = { fetch: async (url: URL) => new Response(null, { status: pages.includes(url.pathname) ? 200 : 404 }) };
  const { db, counts } = fakeD1();
  const feedback = (challenge: string) => handleFeedback(post({ ...problem, challenge }), { FEEDBACK_DB: db, ASSETS }, NOW).then((r) => r.status);
  const usage = (challenge: string) =>
    handleUsage(post({ challenge, event: "opened", device: "phone" }, { path: "/api/usage" }), { FEEDBACK_DB: db, ASSETS }, NOW).then((r) => r.status);
  for (const name of ["look-around", "back-on-track", "commands/grep"]) expect(await feedback(name), name).toBe(204);
  for (const name of ["made-up", "commands/made-up"]) expect(await feedback(name), name).toBe(400);
  expect(await usage("look-around")).toBe(204);
  expect(await usage("made-up")).toBe(400);
  expect(counts()).toHaveLength(1);
});

test("control characters are left out, line breaks stay", () => {
  const parsed = parseFeedback({ ...problem, comment: "one\r\ntwo\u001b[2J\u0007\tthree\u009b", lastCheck: "\u001b]0;x\u0007fine" });
  expect(parsed).toMatchObject({ comment: "one\ntwo[2J\tthree", lastCheck: "]0;xfine" });
  expect(parseFeedback({ ...problem, comment: "\u001b\u0000" })).toMatch(/./);
});

test("says so when the database isn't set up", async () => {
  expect((await handleFeedback(post(problem), {}, NOW)).status).toBe(503);
});

test("usage: only counts, per day, challenge, event and device", async () => {
  const { db, counts } = fakeD1();
  const send = (body: unknown, now = NOW) => handleUsage(post(body, { path: "/api/usage" }), { FEEDBACK_DB: db }, now).then((r) => r.status);
  const opened = { challenge: "look-around", event: "opened", device: "phone" };
  expect(await send(opened)).toBe(204);
  expect(await send(opened)).toBe(204);
  expect(await send({ ...opened, device: "computer" })).toBe(204);
  expect(await send({ ...opened, event: "solved" })).toBe(204);
  expect(await send(opened, new Date("2026-10-19T08:00:00Z"))).toBe(204);
  expect(counts()).toEqual([
    { day: "2026-10-18", challenge: "look-around", event: "opened", device: "computer", count: 1 },
    { day: "2026-10-18", challenge: "look-around", event: "opened", device: "phone", count: 2 },
    { day: "2026-10-18", challenge: "look-around", event: "solved", device: "phone", count: 1 },
    { day: "2026-10-19", challenge: "look-around", event: "opened", device: "phone", count: 1 },
  ]);

  expect(await send({ ...opened, event: "clicked-ad" })).toBe(400);
  expect(await send({ ...opened, device: "tablet" })).toBe(400);
  expect(await send({ ...opened, challenge: "Look Around" })).toBe(400);
  expect((await handleUsage(post(opened, { path: "/api/usage", origin: "https://evil.example" }), { FEEDBACK_DB: db }, NOW)).status).toBe(403);
  expect(counts()).toHaveLength(4);
});

test("usage: tells crawlers from browsers by their User-Agent", () => {
  for (const userAgent of BROWSERS) expect(isCrawler(userAgent), userAgent).toBe(false);
  for (const userAgent of CRAWLERS) expect(isCrawler(userAgent), userAgent).toBe(true);
  expect(isCrawler(null)).toBe(true); // every browser sends one
  expect(isCrawler("")).toBe(true);
});

test("usage: counts crawlers apart from learners, and keeps nothing else about them", async () => {
  const { db, counts } = fakeD1();
  const send = (body: unknown, userAgent: string | null) =>
    handleUsage(post(body, { path: "/api/usage", userAgent }), { FEEDBACK_DB: db }, NOW).then((r) => r.status);
  // A crawler renders the page as a phone: it opens it, and the large download fails.
  const opened = { challenge: "look-around", event: "opened", device: "phone" };
  expect(await send(opened, GOOGLEBOT)).toBe(204);
  expect(await send({ ...opened, event: "load-failed" }, GOOGLEBOT)).toBe(204);
  expect(await send(opened, null)).toBe(204);
  expect(await send(opened, BROWSERS[1])).toBe(204);
  expect(await send({ ...opened, event: "downloaded" }, BROWSERS[1])).toBe(204);
  expect(await send({ ...opened, event: "start-failed" }, BROWSERS[1])).toBe(204);
  expect(counts()).toEqual([
    { day: "2026-10-18", challenge: "look-around", event: "downloaded", device: "phone", count: 1 },
    { day: "2026-10-18", challenge: "look-around", event: "load-failed", device: "bot", count: 1 },
    { day: "2026-10-18", challenge: "look-around", event: "opened", device: "bot", count: 2 },
    { day: "2026-10-18", challenge: "look-around", event: "opened", device: "phone", count: 1 },
    { day: "2026-10-18", challenge: "look-around", event: "start-failed", device: "phone", count: 1 },
  ]);
  expect(JSON.stringify(counts())).not.toContain("Googlebot");

  // The page can't claim to be a crawler itself.
  expect(await send({ ...opened, device: "bot" }, BROWSERS[1])).toBe(400);
});
