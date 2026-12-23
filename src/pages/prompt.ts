// The prompt builder: /prompt/#user-green-b.sign, or #zsh:… for zsh.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import "./calculator.css";
import "./prompt.css";
import { Drawer } from "../site/drawer.ts";
import { COLOURS, CONTROL_CHARACTERS, fromAddress, KINDS, MOST_PARTS, PRESETS, preview, promptCode, promptNotes, toAddress, type Colour, type Kind, type Part, type Shell, type Situation } from "../site/prompt.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const list = $("parts");
const shell = $<HTMLSelectElement>("shell");
const kind = $<HTMLSelectElement>("kind");
const copy = $<HTMLButtonElement>("copy");
const tryIt = $<HTMLButtonElement>("try");
const drawer = new Drawer(undefined, tryIt, copy);
/** What "Try it" saves in the machine. */
const TRY_FILE = "prompt.sh";

let parts: Part[] = structuredClone(PRESETS[0][1]);

function el<K extends keyof HTMLElementTagNameMap>(tag: K, className = "", text = ""): HTMLElementTagNameMap[K] {
  const e = document.createElement(tag);
  if (className) e.className = className;
  e.textContent = text;
  return e;
}
const option = (value: string, text: string) => new Option(text, value);

const two = (n: number) => String(n).padStart(2, "0");
/** A short session: home, then a Git project, then after a command that failed. */
function situations(): [Situation, Situation, Situation] {
  const d = new Date();
  const time = `${two(d.getHours())}:${two(d.getMinutes())}`;
  const home: Situation = {
    user: "ada", host: "desk", path: "~", folder: "~", time, seconds: `${time}:${two(d.getSeconds())}`,
    date: `${d.getFullYear()}-${two(d.getMonth() + 1)}-${two(d.getDate())}`, branch: "", status: 0,
  };
  const shop: Situation = { ...home, path: "~/projects/shop", folder: "shop", branch: "main" };
  return [home, shop, { ...shop, status: 1 }];
}

function drawn(some: Part[], at: Situation): HTMLElement[] {
  return preview(some, at, shell.value as Shell).map((piece) => el("span", `c-${piece.colour || "none"}${piece.bold ? " b" : ""}`, piece.text));
}

/** Everything but the list of parts, which has the keyboard focus. */
function show() {
  const [home, shop, failed] = situations();
  $("preview").replaceChildren(
    ...drawn(parts, home), "cd projects/shop\n",
    ...drawn(parts, shop), "cat old.txt\n", "cat: old.txt: No such file or directory\n",
    ...drawn(parts, failed), el("span", "cursor", " "),
  );
  $("preview").scrollTop = $("preview").scrollHeight;
  const zsh = shell.value === "zsh";
  $("file").textContent = zsh ? "~/.zshrc" : "~/.bashrc";
  $("prompt-code").textContent = promptCode(parts, shell.value as Shell);
  // Only what is new: a screen reader would read the same notes again for each letter that is typed.
  const notes = promptNotes(parts, shell.value as Shell);
  if (notes.join("\n") !== [...$("notes").children].map((p) => p.textContent).join("\n")) $("notes").replaceChildren(...notes.map((note) => el("p", "warning", note)));
  tryIt.hidden = $("try-note").hidden = zsh;
  $("copy-status").textContent = "";
}

function changed() {
  show();
  history.replaceState(null, "", `#${shell.value === "zsh" ? "zsh:" : ""}${toAddress(parts)}`);
}

function row(part: Part, index: number): HTMLLIElement {
  const li = el("li");
  const name = KINDS[part.kind];
  const label = el("span", "part-name", name);
  li.append(label);
  if (part.kind === "text") {
    // Otherwise the field looks empty.
    const nameIt = () => (label.textContent = /^ +$/.test(part.text) ? (part.text.length === 1 ? "Text: a space" : `Text: ${part.text.length} spaces`) : name);
    nameIt();
    const input = el("input");
    input.type = "text";
    input.maxLength = 60;
    input.value = part.text;
    input.autocomplete = "off";
    input.autocapitalize = "off";
    input.spellcheck = false;
    input.setAttribute("aria-label", `Part ${index + 1}: text`);
    input.addEventListener("input", () => {
      // Such as a tab that was pasted.
      if (input.value.search(CONTROL_CHARACTERS) >= 0) input.value = input.value.replace(CONTROL_CHARACTERS, "");
      part.text = input.value;
      nameIt();
      changed();
    });
    li.append(input);
  }
  const looks = el("span", "looks");
  if (part.kind !== "newline") {
    const colour = el("select");
    colour.setAttribute("aria-label", `Part ${index + 1}, ${name}: colour`);
    colour.append(...Object.entries(COLOURS).map(([value, text]) => option(value, text)));
    colour.value = part.colour;
    colour.addEventListener("change", () => {
      part.colour = colour.value as Colour;
      changed();
    });
    const bold = el("label");
    const box = el("input");
    box.type = "checkbox";
    box.checked = part.bold;
    box.setAttribute("aria-label", `Part ${index + 1}, ${name}: bold`);
    box.addEventListener("change", () => {
      part.bold = box.checked;
      changed();
    });
    bold.append(box, " bold");
    looks.append(colour, bold);
  }
  const buttons = el("span", "moves");
  const button = (sign: string, what: string, off: boolean, action: () => void) => {
    const b = el("button", "", sign);
    b.type = "button";
    b.disabled = off;
    b.title = what;
    b.setAttribute("aria-label", `Part ${index + 1}, ${name}: ${what.toLowerCase()}`);
    b.addEventListener("click", action);
    buttons.append(b);
  };
  button("↑", "Move up", index === 0, () => move(index, -1));
  button("↓", "Move down", index === parts.length - 1, () => move(index, 1));
  button("✕", "Remove", false, () => {
    parts.splice(index, 1);
    draw();
    changed();
    $("parts-status").textContent = `${name} removed.`;
    (list.children[Math.min(index, parts.length - 1)]?.querySelector<HTMLElement>(".moves button:last-child") ?? kind).focus();
  });
  li.append(looks, buttons);
  return li;
}

function move(index: number, by: -1 | 1) {
  parts.splice(index + by, 0, ...parts.splice(index, 1));
  draw();
  changed();
  $("parts-status").textContent = `${KINDS[parts[index + by].kind]} is part ${index + by + 1} now.`;
  const [up, down] = list.children[index + by].querySelectorAll<HTMLButtonElement>(".moves button");
  const again = by < 0 ? up : down;
  (again.disabled ? (by < 0 ? down : up) : again).focus();
}

function draw() {
  list.replaceChildren(...parts.map(row));
  $<HTMLButtonElement>("add").disabled = parts.length >= MOST_PARTS;
}

kind.append(...Object.entries(KINDS).map(([value, text]) => option(value, text)));
kind.value = "git";
$("add").addEventListener("click", () => {
  const next: Part = { kind: kind.value as Kind, colour: "", bold: false, text: "" };
  // Before the sign and the space at the end, where it is wanted most often.
  let at = parts.length;
  if (next.kind !== "text" && parts[at - 1]?.kind === "text" && parts[at - 1].text.trim() === "") at--;
  if (next.kind !== "text" && next.kind !== "sign" && parts[at - 1]?.kind === "sign") at--;
  parts.splice(at, 0, next);
  draw();
  changed();
  $("parts-status").textContent = `${KINDS[next.kind]} is part ${at + 1} now.`;
  list.children[at].querySelector<HTMLElement>("input, select, button")?.focus();
});
for (const [name, preset] of PRESETS) {
  const button = el("button", "", name);
  button.type = "button";
  button.addEventListener("click", () => {
    parts = structuredClone(preset);
    draw();
    changed();
  });
  $("presets").append(button);
}
shell.addEventListener("change", changed);

copy.addEventListener("click", async () => {
  const done = await navigator.clipboard?.writeText($("prompt-code").textContent!).then(() => true, () => false);
  $("copy-status").textContent = done ? "Copied." : "Copying isn't possible here. Select the lines instead.";
});
tryIt.addEventListener("click", () => {
  const code = promptCode(parts, "bash");
  drawer.type(`source ~/${TRY_FILE}`, tryIt, (m) => m.session!.writeFile(TRY_FILE, `${code}\n`));
});

/** False if there is nothing of ours in the address. */
function read(): boolean {
  const [, zsh, address] = /^#(zsh:)?(.*)$/.exec(location.hash) ?? [];
  const found = address ? fromAddress(address) : undefined;
  if (!found) return false;
  parts = found;
  shell.value = zsh ? "zsh" : "bash";
  return true;
}
addEventListener("hashchange", () => {
  // "Skip to content" puts #main there, and the prompt would be lost with the next reload.
  if (!read()) return changed();
  draw();
  show();
});
// Most visitors with a Mac have zsh.
if (!read() && /^Mac/.test(navigator.platform)) shell.value = "zsh";
draw();
show();
pageDrawn();
