// The crontab explainer: /cron/#30 8 * * 1-5. Nothing is sent anywhere.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import "./calculator.css";
import { cronWarnings, describeCron, FIELD_NAMES, nextRuns, onCalendar, parseCron } from "../site/cron.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const input = $<HTMLInputElement>("cron-line");
const result = $("cron-result");

function el(tag: string, className = "", text = "") {
  const e = document.createElement(tag);
  if (className) e.className = className;
  e.textContent = text;
  return e;
}

/** The clock on the wall here, as cron.ts wants it. */
function now(): Date {
  const d = new Date();
  return new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate(), d.getHours(), d.getMinutes(), d.getSeconds()));
}
const asText = (d: Date) =>
  d.toLocaleString("en-GB", { timeZone: "UTC", weekday: "short", day: "numeric", month: "short", year: "numeric", hour: "2-digit", minute: "2-digit" });

function show() {
  $("copy-status").textContent = "";
  if (input.value.trim() === "") return result.replaceChildren();
  const job = parseCron(input.value);
  if (typeof job === "string") return result.replaceChildren(el("p", "warning", job));
  const parts: HTMLElement[] = [el("p", "when", describeCron(job))];
  if (job.fields.length > 0) {
    const fields = el("dl", "cron-fields");
    for (const [i, field] of job.fields.entries()) {
      const div = el("div");
      div.append(el("dt", "", FIELD_NAMES[i]), el("dd", "", field));
      fields.append(div);
    }
    parts.push(fields);
  }
  for (const warning of cronWarnings(job)) parts.push(el("p", "warning", warning));
  const runs = nextRuns(job, now(), 5);
  if (runs.length > 0) {
    const note = el("p", "muted");
    note.append("This is right if the server's clock shows the same time as yours. Many servers run on UTC. Type ", el("code", "", "date"), " there to see it.");
    const list = el("ol", "next-runs");
    for (const run of runs) list.append(el("li", "", asText(run)));
    parts.push(el("h2", "", "The next times"), list, note);
  }
  // The same for a systemd timer.
  const more = el("a", "", "What else a timer needs") as HTMLAnchorElement;
  more.href = "/guides/systemd-timers/";
  const timer = el("p", "muted");
  timer.append(job.schedule ? "It goes under [Timer]. " : "", more);
  parts.push(el("h2", "", "The same for a systemd timer"), el("pre", "timer", (job.schedule ? onCalendar(job).map((c) => `OnCalendar=${c}`) : ["OnBootSec=1min"]).join("\n")), timer);
  result.replaceChildren(...parts);
}

const address = () => {
  const line = input.value.trim();
  return line ? `#${encodeURIComponent(line)}` : "";
};
input.addEventListener("input", () => {
  show();
  history.replaceState(null, "", address() || location.pathname);
});
$("cron-form").addEventListener("submit", (e) => e.preventDefault());
$("copy-link").addEventListener("click", async () => {
  try {
    await navigator.clipboard.writeText(`${location.origin}${location.pathname}${address()}`);
    $("copy-status").textContent = "Link copied.";
  } catch {
    $("copy-status").textContent = "Copy the address of this page instead.";
  }
});

function fromAddress() {
  try {
    input.value = decodeURIComponent(location.hash.slice(1));
  } catch {
    input.value = ""; // Not our link.
  }
  show();
}
addEventListener("hashchange", () => {
  if (location.hash === "#main") return;
  fromAddress();
  $("cron-form").scrollIntoView({ block: "center" });
});
if (location.hash && location.hash !== "#main") fromAddress();
if (!input.value) {
  input.value = "30 8 * * 1-5";
  show();
}
pageDrawn();
