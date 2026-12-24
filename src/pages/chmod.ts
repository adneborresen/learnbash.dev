// The chmod calculator: /chmod/#755. The number, the letters and the boxes
// show the same permissions; changing one changes the others.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import "./calculator.css";
import { describeMode, letters, modeWarnings, octal, parseMode, type Target } from "../site/file-mode.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const number = $<HTMLInputElement>("number");
const text = $<HTMLInputElement>("letters");
const target = $<HTMLSelectElement>("target");
const problem = $("mode-problem");

let mode = 0o644;

for (const [who, shift] of [["Owner", 6], ["Group", 3], ["Everyone else", 0]] as const) {
  const row = document.createElement("tr");
  row.innerHTML = `<th scope="row">${who}</th>`;
  for (const [what, bit] of [["read", 4], ["write", 2], ["run or enter", 1]] as const) {
    const cell = document.createElement("td");
    cell.innerHTML = `<label><input type="checkbox" data-bit="${bit << shift}" aria-label="${who}: ${what}"></label>`;
    row.append(cell);
  }
  $("bits").append(row);
}
const boxes = [...document.querySelectorAll<HTMLInputElement>("[data-bit]")];

function show(typedIn?: HTMLInputElement) {
  problem.textContent = "";
  if (typedIn !== number) number.value = octal(mode);
  if (typedIn !== text) text.value = letters(mode);
  for (const box of boxes) box.checked = (mode & Number(box.dataset.bit)) !== 0;
  if (mode & 0o7000) $<HTMLDetailsElement>("special").open = true;
  const kind = target.value as Target;
  $("x-name").textContent = kind === "folder" ? "Enter" : "Run";
  $("mode-command").textContent = `chmod ${octal(mode)} ${kind === "folder" ? "FOLDER" : "FILE"}`;
  $("copy-status").textContent = "";
  const list = document.createElement("ul");
  for (const sentence of describeMode(mode, kind)) {
    const li = document.createElement("li");
    li.textContent = sentence;
    list.append(li);
  }
  const notes = modeWarnings(mode, kind).map((warning) => {
    const p = document.createElement("p");
    p.className = "warning";
    p.textContent = warning;
    return p;
  });
  $("meaning").replaceChildren(list, ...notes);
}

function set(value: number, typedIn?: HTMLInputElement) {
  mode = value;
  show(typedIn);
  history.replaceState(null, "", `#${octal(mode)}`);
}

for (const input of [number, text]) {
  input.addEventListener("input", () => {
    const parsed = parseMode(input.value);
    if (!parsed) return; // still typing
    if (parsed.target) target.value = parsed.target;
    set(parsed.mode, input);
  });
  input.addEventListener("change", () => {
    if (parseMode(input.value)) return show();
    problem.textContent = `"${input.value.trim()}" isn't possible. ${input === number ? "The number has three or four digits from 0 to 7, such as 755." : "Nine letters are needed, such as rwxr-xr-x."}`;
  });
}
for (const box of boxes) box.addEventListener("change", () => set(mode ^ Number(box.dataset.bit)));
target.addEventListener("change", () => show());
$("mode-form").addEventListener("submit", (e) => e.preventDefault());
$("copy-command").addEventListener("click", async () => {
  try {
    await navigator.clipboard.writeText($("mode-command").textContent!);
    $("copy-status").textContent = "Copied.";
  } catch {
    $("copy-status").textContent = "Copying isn't possible here. Select the command instead.";
  }
});

function fromAddress() {
  const parsed = parseMode(decodeURIComponent(location.hash.slice(1).replace(/%(?![0-9A-Fa-f]{2})/g, "")));
  if (!parsed) return;
  mode = parsed.mode;
  // The folders among the common permissions.
  target.value = parsed.target ?? (mode & 0o3000 ? "folder" : "file");
  show();
}
addEventListener("hashchange", () => {
  fromAddress();
  $("mode-form").scrollIntoView({ block: "center" });
});
show();
fromAddress();
pageDrawn();
