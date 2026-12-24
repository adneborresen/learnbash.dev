// The command explainer: /explain/#<command line>. The line stays in the
// browser: a part of the address after "#" isn't sent to the server.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import "./explain.css";
import data from "virtual:command-data";
import { describeCron, parseCron } from "../site/cron.ts";
import { CRON_URL, REGEX_URL } from "../site/routes.ts";
import { explainCommand, type ExplainedPart } from "../site/explain.ts";
import { commandWarnings, type Warning } from "../site/explain-warnings.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const input = $<HTMLTextAreaElement>("command");
const output = $("explanation");

const EXAMPLES = [
  `grep -rn "TODO" src | wc -l`,
  `find . -name '*.log' -mtime +30 -delete`,
  `tar -czf backup.tar.gz ~/documents`,
  `sort access.log | uniq -c | sort -rn | head -n 5`,
  `for f in *.jpeg; do mv -- "$f" "\${f%.jpeg}.jpg"; done`,
  `ps aux | awk '$3 > 50 {print $2, $11}'`,
  `make > build.log 2>&1 && echo done || tail build.log`,
  `[[ -f "$1" ]] || { echo "usage: $0 FILE" >&2; exit 1; }`,
  `docker run --rm -it -v "$PWD":/app -w /app node npm test`,
];

let nextId = 0;

/** The line itself, each explained part linked to its explanation. */
function render(parts: ExplainedPart[], warnings: Warning[]) {
  const line = document.createElement("pre");
  line.className = "command-line";
  line.tabIndex = 0;
  const list = document.createElement("dl");

  const add = (part: ExplainedPart, depth: number) => {
    if (!part.note) return undefined;
    const id = `part-${nextId++}`;
    const dt = document.createElement("dt");
    dt.id = id;
    dt.style.setProperty("--depth", String(depth));
    const code = document.createElement("code");
    code.textContent = part.text.length > 200 ? `${part.text.slice(0, 200)}…` : part.text.replace(/\n$/, "");
    dt.append(code);
    const dd = document.createElement("dd");
    dd.style.setProperty("--depth", String(depth));
    dd.textContent = part.note;
    if (part.url) {
      const a = document.createElement("a");
      a.href = part.url;
      if (part.url.startsWith(REGEX_URL)) a.textContent = "Try this pattern";
      else {
        a.textContent = "More";
        a.setAttribute("aria-label", `More about ${part.text}`);
      }
      dd.append(" ", a);
    }
    list.append(dt, dd);
    for (const inner of part.inside ?? []) add(inner, depth + 1);
    return { id, dt, dd };
  };

  nextId = 0;
  for (const part of parts) {
    const row = add(part, 0);
    if (!row) {
      line.append(part.text);
      continue;
    }
    const span = document.createElement("span");
    span.textContent = part.text;
    span.className = "part-text";
    const mark = (on: boolean) => [span, row.dt, row.dd].forEach((e) => e.classList.toggle("marked", on));
    for (const e of [span, row.dt, row.dd]) {
      e.addEventListener("pointerenter", () => mark(true));
      e.addEventListener("pointerleave", () => mark(false));
    }
    span.addEventListener("click", () => row.dt.scrollIntoView({ block: "center", behavior: "smooth" }));
    line.append(span);
  }
  const notes = warnings.map(({ kind, text }) => {
    const p = document.createElement("p");
    p.className = `warning ${kind}`;
    const strong = document.createElement("strong");
    strong.textContent = kind === "danger" ? "Careful:" : "Probably a mistake:";
    p.append(strong, ` ${text}`);
    return p;
  });
  output.replaceChildren(line, ...notes, list);
}

function explain(text: string) {
  let line = text.trim();
  if (line === "") return output.replaceChildren();
  // A line of a crontab: the schedule has its own page, the command is explained here.
  const job = parseCron(line);
  if (typeof job === "object") line = job.command.replaceAll("\\%", "%");
  const parts = explainCommand(line, data);
  render(parts, commandWarnings(line, parts));
  if (typeof job === "object") {
    const p = document.createElement("p");
    const a = document.createElement("a");
    a.href = `${CRON_URL}#${encodeURIComponent(text.trim())}`;
    a.textContent = "More about the schedule";
    p.append(`This is a line for a crontab. When it runs: ${describeCron(job)} `, a);
    if (line === "") output.replaceChildren(p);
    else output.prepend(p);
  }
}

$("explain-form").addEventListener("submit", (e) => {
  e.preventDefault();
  const line = input.value.trim();
  history.replaceState(null, "", line ? `#${encodeURIComponent(line)}` : location.pathname);
  explain(line);
});
input.addEventListener("keydown", (e) => {
  if (e.key === "Enter" && !e.shiftKey && !e.isComposing) {
    e.preventDefault();
    $<HTMLFormElement>("explain-form").requestSubmit();
  }
});
$("copy-link").addEventListener("click", async () => {
  const line = input.value.trim();
  const status = $("explain-status");
  try {
    await navigator.clipboard.writeText(`${location.origin}${location.pathname}${line ? `#${encodeURIComponent(line)}` : ""}`);
    status.textContent = "Link copied.";
  } catch {
    status.textContent = "Copy the address of this page instead.";
  }
});

function fromAddress() {
  let line = "";
  try {
    line = decodeURIComponent(location.hash.slice(1));
  } catch {
    // Not our link.
  }
  if (line && !document.getElementById(line)) {
    input.value = line;
    explain(line);
  }
}
addEventListener("hashchange", fromAddress);

for (const example of EXAMPLES) {
  const li = document.createElement("li");
  const a = document.createElement("a");
  a.href = `#${encodeURIComponent(example)}`;
  const code = document.createElement("code");
  code.textContent = example;
  a.append(code);
  li.append(a);
  $("explain-examples").append(li);
}
fromAddress();
pageDrawn();
if (matchMedia("(pointer: fine)").matches && !location.hash) input.focus();
