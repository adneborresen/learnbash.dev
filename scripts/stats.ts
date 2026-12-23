// How far learners get, from the anonymous usage counts (src/feedback/usage.ts).
//   npm run stats          the last 7 days
//   npm run stats -- 30    the last 30 days
// Uses wrangler, logged in to the Cloudflare account (npx wrangler login).
import { loadAllExercises } from "./lib/challenges.ts";
import { hasTable, query, type Row } from "./lib/d1.ts";

const days = Math.max(1, Math.trunc(Number(process.argv[2] ?? 7)) || 7);
const since = new Date(Date.now() - (days - 1) * 86_400_000).toISOString().slice(0, 10);

// Two counts were added later than the rest: "downloaded", and crawlers under
// the device "bot". One query brings the day each first appeared, plus:
//   n  the count for the whole period
//   m  the count since the day after "downloaded" first appeared. Only from then on
//      can a visitor who left during the download be told from one whose Linux didn't
//      start (on the first day itself, the old version of the page was still in use).
const FIRST_DOWNLOADED = "(SELECT date(MIN(day), '+1 day') FROM usage WHERE event = 'downloaded')";
const rows = hasTable("usage")
  ? query(`SELECT challenge, event, device, SUM(count) AS n,
             SUM(CASE WHEN day >= ${FIRST_DOWNLOADED} THEN count ELSE 0 END) AS m,
             ${FIRST_DOWNLOADED} AS first_downloaded,
             (SELECT MIN(day) FROM usage WHERE device = 'bot') AS first_bot
           FROM usage WHERE day >= '${since}' GROUP BY challenge, event, device`)
  : []; // nothing counted yet
const firstDownloaded = rows[0]?.first_downloaded as string | null | undefined;
const firstBot = rows[0]?.first_bot as string | null | undefined;

const sum = (of: Row[], field: "n" | "m") => of.reduce((total, r) => total + Number(r[field]), 0);
const learners = rows.filter((r) => r.device !== "bot");
const count = (challenge: string, event: string, device?: string) =>
  sum(learners.filter((r) => r.challenge === challenge && r.event === event && (!device || r.device === device)), "n");

console.log(`Since ${since} (${days} day${days === 1 ? "" : "s"}). "solved" counts each browser once per challenge.\n`);
const { challenges, practice } = loadAllExercises();
console.table(
  [...challenges, ...practice].map((c) => {
    const opened = count(c.meta.id, "opened");
    const solved = count(c.meta.id, "solved");
    return {
      challenge: c.meta.id,
      opened,
      "on phone": count(c.meta.id, "opened", "phone"),
      started: count(c.meta.id, "started"),
      "load failed": count(c.meta.id, "load-failed") + count(c.meta.id, "start-failed"),
      checked: count(c.meta.id, "checked"),
      solved,
      "solved %": opened ? Math.round((100 * solved) / opened) : "",
      "hint 1": count(c.meta.id, "hint-1"),
      "hint 3": count(c.meta.id, "hint-3"),
      resets: count(c.meta.id, "reset"),
    };
  }),
);

// Getting Linux running is the same for every challenge and differs per device.
// Each visit is counted at opened, downloaded and started, so a visit that
// stopped without an error is the difference between two of them.
if (firstDownloaded && firstDownloaded > new Date().toISOString().slice(0, 10)) {
  console.log('\n"downloaded" is counted since today. From tomorrow on, there is a table here of where getting Linux running stops.');
} else if (firstDownloaded) {
  const from = firstDownloaded > since ? firstDownloaded : since;
  console.log(`\nGetting Linux running, all challenges together, since ${from}${from === since ? "" : ' (the first full day on which "downloaded" was counted)'}:`);
  const loading = (device: string) => {
    const of = (event: string) => sum(learners.filter((r) => r.device === device && r.event === event), "m");
    const [opened, downloaded, started, loadFailed, startFailed] = ["opened", "downloaded", "started", "load-failed", "start-failed"].map(of);
    return {
      opened,
      "left during download": Math.max(0, opened - downloaded - loadFailed),
      "download failed": loadFailed,
      downloaded,
      "stopped while starting": Math.max(0, downloaded - started - startFailed),
      "start failed": startFailed,
      started,
      "started %": opened ? Math.round((100 * started) / opened) : "",
    };
  };
  console.table({ phone: loading("phone"), computer: loading("computer") });
} else if (rows.length) {
  console.log('\n"downloaded" hasn\'t been counted yet, so there\'s no table of where getting Linux running stops.');
}

if (firstBot) {
  const opened = sum(rows.filter((r) => r.device === "bot" && r.event === "opened"), "n");
  const before = firstBot > since ? ` Before ${firstBot} they were counted as phones or computers.` : "";
  console.log(`\nCrawlers, not included above: ${opened} page${opened === 1 ? "" : "s"} opened.${before}`);
} else if (rows.length) {
  console.log("\nNo crawlers counted so far. Older counts include them, often as phones.");
}
