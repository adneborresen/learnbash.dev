// Anonymous usage counts: the challenge page reports what happens (POST
// /api/usage) and the server only adds 1 to a counter per day, challenge,
// event and phone/computer. Nothing about the visitor is sent or stored.
// Crawlers get counters of their own (see isCrawler).

export const USAGE_EVENTS = [
  "opened", // the challenge page was opened
  "downloaded", // Linux has arrived in the browser (the large download is done)
  "started", // Linux is running and the challenge is set up
  "load-failed", // Linux couldn't be downloaded
  "start-failed", // Linux was downloaded, but it or the challenge didn't start
  "checked", // Check was pressed
  "solved", // solved for the first time in this browser
  "hint-1",
  "hint-2",
  "hint-3",
  "reset",
] as const;

export type UsageEvent = (typeof USAGE_EVENTS)[number];

export interface Usage {
  challenge: string;
  event: UsageEvent;
  device: "phone" | "computer";
}

/** What a count is kept under: the device the page reported, or "bot" for a crawler. */
export type CountedDevice = Usage["device"] | "bot";

// Search engines and other crawlers open every page in the sitemap and run its
// scripts, often as a phone. Counted as learners they look like
// visitors for whom Linux never starts. They say what they are in the
// User-Agent header, which is only looked at here and never stored.
// (?<!cu) because Cubot makes phones.
const CRAWLER =
  /(?<!cu)bot\b|crawl|spider|slurp|archiver|headless|lighthouse|preview|googleother|google-inspectiontool|google-pagerenderer|mediapartners-google|external(?:hit|agent|fetcher)/i;

/** Whether a User-Agent header is a crawler's or another automated browser's. Browsers always send one. */
export const isCrawler = (userAgent: string | null): boolean => !userAgent || CRAWLER.test(userAgent);

const isObject = (v: unknown): v is Record<string, unknown> => typeof v === "object" && v !== null && !Array.isArray(v);

export function parseUsage(body: unknown): Usage | string {
  if (!isObject(body)) return "expected an object";
  const { challenge, event, device } = body;
  if (typeof challenge !== "string" || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(challenge) || challenge.length > 60) return "bad challenge";
  if (!USAGE_EVENTS.includes(event as UsageEvent)) return "bad event";
  if (device !== "phone" && device !== "computer") return "bad device";
  return { challenge, event: event as UsageEvent, device };
}
