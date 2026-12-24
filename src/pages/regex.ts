// The tester for regular expressions: /regex/#re=[0-9]%2B&text=… . Pattern and
// text stay in the browser: a part of the address after "#" isn't sent to the
// server, and it's only written there for the "Copy link" button.
import "../site/common.ts";
import "./hub.css";
import "./calculator.css";
import "./explain.css";
import "./regex.css";
import { describeRegex, matchLine, parseRegex, RegexError, regexWarnings, replaceLine, replacementProblem, sedCommand, shellQuote, type Flavour, type Match, type Regex } from "../site/regex.ts";
import { regexUrl } from "../site/routes.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const pattern = $<HTMLInputElement>("pattern");
const flavour = $<HTMLSelectElement>("flavour");
const ignoreCase = $<HTMLInputElement>("ignore-case");
const text = $<HTMLTextAreaElement>("text");
const replacement = $<HTMLInputElement>("replacement");

const SAMPLE = `2026-03-14 09:12:05 INFO  login ada@example.org from 192.0.2.17
2026-03-14 09:12:44 ERROR disk /dev/sda1 is 97% full
2026-03-14 09:13:02 WARN  try 3 of 5: https://example.com/api?id=42
name="Ada Lovelace" color="#0af" background="#ff8800"
The the cat sat on the mat, far from the caterpillar.

  two spaces in front, and one at the end${" "}
call +44 20 7946 0958`;

const EXAMPLES: Array<[what: string, pattern: string]> = [
  ["A number", "[0-9]+"],
  ["A date such as 2026-03-14", "[0-9]{4}-[0-9]{2}-[0-9]{2}"],
  ["A time, with or without seconds", "[0-9]{2}:[0-9]{2}(:[0-9]{2})?"],
  ["One of several words", "ERROR|WARN"],
  ["A whole word, not a part of one", "\\<cat\\>"],
  ["A line that begins with a word", "^The"],
  ["Text between double quotes", '"[^"]*"'],
  ["An e-mail address, roughly", "[[:alnum:]._%+-]+@[[:alnum:].-]+\\.[[:alpha:]]{2,}"],
  ["An IPv4 address, roughly", "([0-9]{1,3}\\.){3}[0-9]{1,3}"],
  ["A web address", "https?://[^[:space:]\"<>]+"],
  ["A colour such as #ff8800 or #0af", "#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})\\>"],
  ["A name and its value", '([[:alpha:]]+)="([^"]*)"'],
  ["The same word twice in a row", "\\<([[:alpha:]]+) \\1\\>"],
  ["An empty line, or one with only spaces", "^[[:space:]]*$"],
  ["Spaces at the end of a line", "[[:blank:]]+$"],
];

for (const [what, re] of EXAMPLES) {
  const row = document.createElement("tr");
  const link = document.createElement("a");
  link.href = regexUrl({ re, ignoreCase: re.includes("\\1") });
  const code = document.createElement("code");
  code.textContent = re;
  link.append(code);
  const cell = document.createElement("td");
  cell.append(link);
  row.insertCell().textContent = what;
  row.append(cell);
  $("examples").append(row);
}

/** A page that hangs is worse than one that stops looking. In milliseconds, for all lines together. */
const TIME_LIMIT = 500;
const MAX_ROWS = 20;

const plural = (n: number, one: string, more: string) => `${n} ${n === 1 ? one : more}`;

function show() {
  $("copy-status").textContent = "";
  const re = pattern.value;
  let regex: Regex | undefined;
  let problem = "";
  try {
    if (re !== "") regex = parseRegex(re, flavour.value as Flavour);
  } catch (error) {
    if (!(error instanceof RegexError)) throw error;
    problem = error.message;
  }
  $("regex-problem").textContent = problem;
  pattern.setAttribute("aria-invalid", String(problem !== ""));
  for (const id of ["parts-section", "commands-section"]) $(id).hidden = !regex;
  $("warnings").replaceChildren(
    ...(regex ? regexWarnings(regex) : []).map((warning) => {
      const p = document.createElement("p");
      p.className = "warning mistake";
      p.textContent = warning;
      return p;
    }),
  );
  showMatches(regex);
  if (!regex) return;
  showParts(regex);
  showCommands(regex);
}

function showMatches(regex: Regex | undefined) {
  const lines = text.value.replace(/\n$/, "").split("\n");
  const wrong = regex ? replacementProblem(regex, replacement.value) : undefined;
  $("replacement-problem").textContent = wrong ?? "";
  const replaces = regex !== undefined && replacement.value !== "" && !wrong;

  const rows: HTMLElement[] = [];
  const replaced: HTMLElement[] = [];
  const all: Match[] = [];
  let found = 0;
  let looked = 0;
  let stopped = "";
  const until = performance.now() + TIME_LIMIT;
  for (const line of lines) {
    let result: ReturnType<typeof matchLine> = { matches: [], found: false };
    let after = line;
    if (regex && !stopped) {
      try {
        result = matchLine(regex, line, ignoreCase.checked, until);
        if (replaces) after = replaceLine(regex, line, replacement.value, ignoreCase.checked, until);
        looked++;
      } catch (error) {
        if (!(error instanceof RegexError)) throw error;
        stopped = error.message;
        result = { matches: [], found: false };
      }
    }
    if (result.found) found++;
    all.push(...result.matches);
    rows.push(lineWithMarks(line, result, regex !== undefined && !stopped));
    const row = document.createElement("span");
    row.className = after === line ? "line other" : "line";
    row.textContent = `${after}\n`;
    replaced.push(row);
  }
  $("lines").replaceChildren(...rows);
  $("replaced").hidden = !replaces || stopped !== "";
  $("replaced-lines").replaceChildren(...(replaces && !stopped ? replaced : []));

  let summary = "";
  if (regex) {
    summary = found === 0 ? "No line matches." : `${found} of ${plural(lines.length, "line matches", "lines match")}${all.length > 0 ? `, in ${plural(all.length, "place", "places")}` : ""}.`;
    if (found > 0 && all.length === 0) summary += " There's nothing to mark: the pattern fits there without taking any text.";
    else if (found === lines.length && matchLine(regex, "").found) summary += " The pattern also fits a line without any text, so every line matches.";
    if (stopped) summary = `${stopped} ${looked === 0 ? "So this page can't say whether a line matches." : `Of the ${plural(looked, "line", "lines")} before that, ${found} ${found === 1 ? "matches" : "match"}.`} grep in the terminal has no such limit.`;
  } else if (pattern.value === "") summary = "Type a pattern above, or choose one of those below.";
  else summary = "The pattern has an error, so nothing was looked at.";
  $("found").textContent = summary;
  showGroups(regex, all);
}

function lineWithMarks(line: string, { matches, found }: { matches: Match[]; found: boolean }, searched: boolean): HTMLElement {
  const row = document.createElement("span");
  row.className = found || !searched ? "line" : "line other";
  const chars = [...line];
  let pos = 0;
  for (const match of matches) {
    row.append(chars.slice(pos, match.start).join(""));
    const mark = document.createElement("mark");
    mark.textContent = match.groups[0]!;
    row.append(mark);
    pos = match.end;
  }
  row.append(`${chars.slice(pos).join("")}\n`);
  return row;
}

/** What the parentheses hold, for each match. */
function showGroups(regex: Regex | undefined, matches: Match[]) {
  const box = $("groups");
  box.replaceChildren();
  if (!regex || regex.groups === 0 || matches.length === 0) return;
  const table = document.createElement("table");
  const head = table.createTHead().insertRow();
  const names = Array.from({ length: Math.min(regex.groups, 9) + 1 }, (_, i) => (i === 0 ? "Found" : `\\${i}`));
  for (const name of names) {
    const th = document.createElement("th");
    th.scope = "col";
    th.textContent = name;
    head.append(th);
  }
  const body = table.createTBody();
  for (const match of matches.slice(0, MAX_ROWS)) {
    const row = body.insertRow();
    for (const i of names.keys()) {
      const code = document.createElement("code");
      code.textContent = match.groups[i] ?? "";
      row.insertCell().append(code);
    }
  }
  const p = document.createElement("p");
  p.textContent = "What the parentheses hold. In sed, \\1 stands for the first pair; in Bash, that's ${BASH_REMATCH[1]}.";
  const wrap = document.createElement("div");
  wrap.className = "table-wrap";
  wrap.tabIndex = 0;
  wrap.append(table);
  box.className = "prose";
  box.append(p, wrap);
  if (matches.length > MAX_ROWS) {
    const more = document.createElement("p");
    more.className = "muted";
    more.textContent = `These are the first ${MAX_ROWS}.`;
    box.append(more);
  }
}

function showParts(regex: Regex) {
  const parts = describeRegex(regex);
  if (ignoreCase.checked) parts.unshift({ text: "-i", meaning: "Capitals and small letters count as the same, everywhere in the pattern", depth: 0 });
  $("parts").replaceChildren(
    ...parts.flatMap(({ text, meaning, depth }) => {
      const dt = document.createElement("dt");
      const dd = document.createElement("dd");
      for (const e of [dt, dd]) e.style.setProperty("--depth", String(depth));
      const code = document.createElement("code");
      code.textContent = text;
      dt.append(code);
      dd.textContent = meaning;
      return [dt, dd];
    }),
  );
}

function showCommands(regex: Regex) {
  const ext = regex.flavour === "extended";
  const i = ignoreCase.checked;
  const commands: Array<[what: string, command: string]> = [
    ["The lines that match", `grep ${ext ? "-E " : ""}${i ? "-i " : ""}${regex.source.startsWith("-") ? "-e " : ""}${shellQuote(regex.source)} file.txt`],
    ["Only what was found", `grep -o${ext ? "E" : ""}${i ? "i" : ""} ${regex.source.startsWith("-") ? "-e " : ""}${shellQuote(regex.source)} file.txt`],
    [replacement.value === "" ? "Delete it" : "Replace it", `sed ${ext ? "-E " : ""}${shellQuote(sedCommand(regex.source, replacement.value, `g${i ? "I" : ""}`))} file.txt`],
  ];
  if (ext) commands.push(["In a script", `${i ? "shopt -s nocasematch\n" : ""}pattern=${shellQuote(regex.source)}\nif [[ $line =~ $pattern ]]; then\n  echo "found: \${BASH_REMATCH[0]}"\nfi`]);
  $("command-status").textContent = "";
  $("commands").replaceChildren(
    ...commands.map(([what, command]) => {
      const li = document.createElement("li");
      const label = document.createElement("span");
      label.textContent = what;
      const pre = document.createElement("pre");
      pre.tabIndex = 0;
      pre.textContent = command;
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = "Copy";
      button.setAttribute("aria-label", `Copy: ${what}`);
      button.addEventListener("click", async () => {
        const done = await copied(command);
        button.textContent = done ? "Copied" : "Not possible here";
        button.setAttribute("aria-label", `${button.textContent}: ${what}`);
        $("command-status").textContent = done ? `Copied: ${what}` : "Copying isn't possible here.";
      });
      li.append(label, pre, button);
      return li;
    }),
  );
  $("library-note").hidden = !ext || !/\\[bBwWsS<>1-9]/.test(regex.source.replaceAll("\\\\", ""));
}

async function copied(what: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(what);
    return true;
  } catch {
    return false;
  }
}

/** Shows the result at once, unless the last one took a while: then it waits until nobody types any more. */
let took = 0;
let waiting: ReturnType<typeof setTimeout> | undefined;
function showSoon() {
  clearTimeout(waiting);
  const work = () => {
    const start = performance.now();
    show();
    took = performance.now() - start;
  };
  if (took < 50) work();
  else waiting = setTimeout(work, 250);
}
for (const input of [pattern, flavour, ignoreCase, text, replacement]) input.addEventListener("input", showSoon);
$("regex-form").addEventListener("submit", (e) => e.preventDefault());
$("copy-link").addEventListener("click", async () => {
  const url = regexUrl({
    re: pattern.value,
    basic: flavour.value === "basic",
    ignoreCase: ignoreCase.checked,
    replacement: replacement.value,
    text: text.value === SAMPLE ? undefined : text.value,
  });
  history.replaceState(null, "", url);
  $("copy-status").textContent = (await copied(location.origin + url)) ? "Link copied." : "Copying isn't possible here. The link is in the address bar.";
});

/** Without a text in the address, the one on the page stays: so the examples can be tried on one's own text. */
function fromAddress() {
  const state = new URLSearchParams(location.hash.slice(1));
  if (!state.has("re")) return;
  pattern.value = state.get("re")!;
  flavour.value = state.has("basic") ? "basic" : "extended";
  ignoreCase.checked = state.has("i");
  replacement.value = state.get("with") ?? "";
  if (state.has("text")) text.value = state.get("text")!;
}
function open() {
  fromAddress();
  show();
  $("regex-form").scrollIntoView({ block: "start" });
}
addEventListener("hashchange", open);
// The same example once more: the address stays the same, but the pattern may have been changed.
$("examples").addEventListener("click", (e) => {
  const link = (e.target as Element).closest("a");
  if (link && link.hash === location.hash && !e.ctrlKey && !e.metaKey && !e.shiftKey) open();
});
text.value = SAMPLE;
pattern.value = EXAMPLES[1][1];
fromAddress();
show();
