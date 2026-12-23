// The prompt builder: a list of parts, what they look like, and the lines for
// ~/.bashrc and ~/.zshrc. tests/prompt.test.ts compares the preview with what
// Bash prints.

export type Shell = "bash" | "zsh";
export type Kind = "user" | "host" | "path" | "folder" | "time" | "seconds" | "date" | "git" | "status" | "sign" | "newline" | "text";
/** result: green, and red after a command that failed. alarm: white on red. */
export type Colour = "" | "red" | "green" | "yellow" | "blue" | "magenta" | "cyan" | "grey" | "result" | "alarm";

export interface Part {
  kind: Kind;
  colour: Colour;
  bold: boolean;
  /** Only for kind "text". */
  text: string;
}

export const KINDS: Record<Kind, string> = {
  user: "User name", host: "Machine", path: "Folder, whole path", folder: "Folder, only its name", time: "Time", seconds: "Time with seconds", date: "Date",
  git: "Git branch", status: "Exit status after a failure", sign: "$ or #", newline: "New line", text: "Text",
};
export const COLOURS: Record<Colour, string> = {
  "": "no colour", red: "red", green: "green", yellow: "yellow", blue: "blue", magenta: "magenta", cyan: "cyan", grey: "grey", result: "green, red after a failure", alarm: "white on red",
};

const part = (kind: Kind, colour: Colour = "", bold = false, text = ""): Part => ({ kind, colour, bold, text });
const text = (value: string, colour: Colour = "", bold = false): Part => part("text", colour, bold, value);

export const PRESETS: Array<[name: string, parts: Part[]]> = [
  ["Like Ubuntu", [part("user", "green", true), text("@", "green", true), part("host", "green", true), text(":"), part("path", "blue", true), part("sign"), text(" ")]],
  ["Short", [part("folder", "blue", true), text(" "), part("sign", "result"), text(" ")]],
  ["With Git", [part("status", "red"), part("path", "blue", true), part("git", "yellow"), text(" "), part("sign"), text(" ")]],
  ["Two lines", [part("time", "grey"), text(" "), part("user", "green"), text("@", "green"), part("host", "green"), text(" "), part("path", "blue", true), part("git", "yellow"), part("newline"), part("sign", "result", true), text(" ")]],
  ["Important server", [text(" LIVE ", "alarm", true), text(" "), part("host", "", true), text(":"), part("path"), part("sign"), text(" ")]],
];

/** Runs a function in the prompt without losing $?: the next one needs it too. */
const FUNCTIONS = {
  git: (shell: Shell) => `# " (main)" in a Git project, otherwise nothing
prompt_git() {
  local code=$? branch
  branch=$(git branch --show-current 2> /dev/null)
  if [[ -n $branch ]]; then printf ' (%s)' "${shell === "zsh" ? "${branch//\\%/%%}" : "$branch"}"; fi
  return "$code"
}`,
  status: () => `# "[1] " after a command that failed, otherwise nothing
prompt_status() {
  local code=$?
  if (( code != 0 )); then printf '[%s] ' "$code"; fi
  return "$code"
}`,
  colour: () => `# the number of a colour: green, or red after a command that failed
prompt_colour() {
  local code=$?
  if (( code == 0 )); then printf 32; else printf 31; fi
  return "$code"
}`,
};

const BASH: Record<Exclude<Kind, "text">, string> = {
  user: "\\u", host: "\\h", path: "\\w", folder: "\\W", time: "\\A", seconds: "\\t", date: "\\D{%F}", git: "$(prompt_git)", status: "$(prompt_status)", sign: "\\$", newline: "\\n",
};
const ZSH: Record<Exclude<Kind, "text">, string> = {
  user: "%n", host: "%m", path: "%~", folder: "%1~", time: "%D{%H:%M}", seconds: "%D{%H:%M:%S}", date: "%D{%Y-%m-%d}", git: "$(prompt_git)", status: "%(?..[%?] )", sign: "%#", newline: "\n",
};
const CODES: Record<Colour, string> = { "": "", red: "31", green: "32", yellow: "33", blue: "34", magenta: "35", cyan: "36", grey: "90", result: "$(prompt_colour)", alarm: "41;97" };
const ZSH_COLOURS: Record<Colour, string> = { "": "", red: "%F{red}", green: "%F{green}", yellow: "%F{yellow}", blue: "%F{blue}", magenta: "%F{magenta}", cyan: "%F{cyan}", grey: "%F{8}", result: "%(?.%F{green}.%F{red})", alarm: "%K{red}%F{15}" };

/** Bash reads the prompt twice: first the codes with a backslash, then $ and backticks. */
const bashText = (value: string) => value.replace(/\\/g, "\\\\\\\\").replace(/[$`]/g, "\\\\$&");
const zshText = (value: string, escape: boolean) => {
  const escaped = escape ? value.replace(/[\\$`]/g, "\\$&") : value;
  return escaped.replace(/%/g, "%%");
};
const quoted = (value: string) => `'${value.replace(/'/g, `'\\''`)}'`;

/** The value of PS1. */
export function bashPrompt(parts: Part[]): string {
  let out = "";
  let now = "0";
  const change = (code: string) => {
    if (code !== now) out += `\\[\\e[${(now = code)}m\\]`;
  };
  for (const p of parts) {
    change([p.bold ? "1" : "0", CODES[p.colour]].filter(Boolean).join(";"));
    out += p.kind === "text" ? bashText(p.text) : BASH[p.kind];
  }
  change("0");
  return out;
}

/**
 * Whether the line needs PROMPT_SUBST. Text with $, ` or \ needs it too: Oh My
 * Zsh switches it on, and the text would run as a command there if it weren't
 * escaped. Escaped, it is only right with the option.
 */
const substitutes = (parts: Part[]) => parts.some((p) => p.kind === "git" || (p.kind === "text" && /[\\$`]/.test(p.text)));

/** The value of PROMPT. */
export function zshPrompt(parts: Part[]): string {
  const escape = substitutes(parts);
  let out = "";
  let now = "";
  const change = (code: string) => {
    if (code === now) return;
    if (now) out += `${now.includes("%B") ? "%b" : ""}${/%F/.test(now) ? "%f" : ""}${/%K/.test(now) ? "%k" : ""}`;
    out += now = code;
  };
  for (const p of parts) {
    change((p.bold ? "%B" : "") + ZSH_COLOURS[p.colour]);
    out += p.kind === "text" ? zshText(p.text, escape) : ZSH[p.kind];
  }
  change("");
  return out;
}

/** The lines for ~/.bashrc or ~/.zshrc. */
export function promptCode(parts: Part[], shell: Shell): string {
  const has = (kind: Kind) => parts.some((p) => p.kind === kind);
  const lines: string[] = [];
  if (has("git")) lines.push(FUNCTIONS.git(shell));
  if (shell === "zsh") {
    if (substitutes(parts)) lines.push("setopt PROMPT_SUBST");
    lines.push(`PROMPT=${quoted(zshPrompt(parts))}`);
  } else {
    if (has("status")) lines.push(FUNCTIONS.status());
    if (parts.some((p) => p.colour === "result")) lines.push(FUNCTIONS.colour());
    lines.push(`PS1=${quoted(bashPrompt(parts))}`);
  }
  return lines.join("\n");
}

export interface Situation {
  user: string;
  host: string;
  path: string;
  folder: string;
  time: string;
  seconds: string;
  date: string;
  /** Empty: this folder isn't in a Git project. */
  branch: string;
  status: number;
  root?: boolean;
}

export interface Piece {
  text: string;
  colour: Exclude<Colour, "result">;
  bold: boolean;
}

/** What the prompt shows there. */
export function preview(parts: Part[], at: Situation, shell: Shell = "bash"): Piece[] {
  const show: Record<Exclude<Kind, "text">, string> = {
    user: at.user, host: at.host, path: at.path, folder: at.folder, time: at.time, seconds: at.seconds, date: at.date,
    git: at.branch && ` (${at.branch})`, status: at.status === 0 ? "" : `[${at.status}] `, sign: at.root ? "#" : shell === "zsh" ? "%" : "$", newline: "\n",
  };
  return parts
    .map((p) => ({ text: p.kind === "text" ? p.text : show[p.kind], colour: p.colour === "result" ? (at.status === 0 ? "green" : "red") : p.colour, bold: p.bold }) satisfies Piece)
    .filter((p) => p.text !== "");
}

/** What may trip people up with this prompt. */
export function promptNotes(all: Part[], shell: Shell): string[] {
  const parts = all.filter((p) => p.kind !== "text" || p.text !== "");
  const notes: string[] = [];
  const last = parts.at(-1);
  if (parts.length === 0) notes.push("An empty prompt shows nothing at all: you can't see where the shell waits for you.");
  else if (last?.kind !== "newline" && !/\s$/.test(last?.kind === "text" ? last.text : "")) notes.push("Without a space at the end, your commands stick to the prompt.");
  if (parts.length > 0 && !parts.some((p) => p.kind === "path" || p.kind === "folder")) notes.push("It doesn't show the folder. Look with pwd before you delete something.");
  if (parts.some((p) => p.kind === "git")) notes.push("Git is asked again for each prompt. In very large projects, that takes a moment.");
  if (parts.some((p) => p.kind === "text" && /[^\x20-\x7e]/.test(p.text))) notes.push("It has characters outside ASCII. Not every terminal has them in its font, and some show them too wide.");
  if (shell === "zsh" && parts.some((p) => p.kind === "sign")) notes.push("Zsh ends its prompt with % where Bash has $. For root, both show #.");
  return notes;
}

const PLACE = /^([a-z]+)(?:-([a-z]+))?(-b)?(?:=(.*))?$/;

/** The parts as they stand in an address: user-green-b.text=%40.host. */
export const toAddress = (parts: Part[]): string =>
  parts.length === 0 ? "empty" : parts.map((p) => `${p.kind}${p.colour && `-${p.colour}`}${p.bold ? "-b" : ""}${p.kind === "text" ? `=${encodeURIComponent(p.text).replace(/[.'()*!~]/g, (c) => `%${c.charCodeAt(0).toString(16).toUpperCase()}`)}` : ""}`).join(".");

export const MOST_PARTS = 40;
/** The page neither takes nor reads these: a terminal would obey them (U+009B begins a colour, like Esc and [). */
export const CONTROL_CHARACTERS = /[\x00-\x1f\x7f-\x9f]/g;

/** Undefined if it isn't one of ours. */
export function fromAddress(address: string): Part[] | undefined {
  const parts: Part[] = [];
  if (address === "empty") return parts;
  for (const piece of address.split(".")) {
    const m = PLACE.exec(piece);
    if (!m || !Object.hasOwn(KINDS, m[1])) return undefined;
    const bold = m[3] !== undefined || m[2] === "b";
    const colour = m[2] === "b" ? "" : (m[2] ?? "");
    if (!Object.hasOwn(COLOURS, colour) || (m[1] === "text") !== (m[4] !== undefined)) return undefined;
    let value = "";
    try {
      value = decodeURIComponent(m[4] ?? "");
    } catch {
      return undefined;
    }
    if (value.search(CONTROL_CHARACTERS) >= 0 || value.length > 60) return undefined;
    parts.push({ kind: m[1] as Kind, colour: colour as Colour, bold, text: value });
  }
  return parts.length > MOST_PARTS ? undefined : parts;
}
