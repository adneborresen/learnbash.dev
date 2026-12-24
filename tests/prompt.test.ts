// The prompt builder: what the page shows is what Bash prints.
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { describe, expect, test } from "vitest";
import { bashPrompt, COLOURS, fromAddress, KINDS, PRESETS, preview, promptCode, promptNotes, toAddress, zshPrompt, type Colour, type Kind, type Part, type Situation } from "../src/site/prompt.ts";

const ANSI: Record<string, string> = { "": "", red: "31", green: "32", yellow: "33", blue: "34", magenta: "35", cyan: "36", grey: "90", alarm: "41;97" };

/** The prompt that Bash prints in this folder after a command with this status. */
function inBash(parts: Part[], folder: string, status: number): string {
  const script = `cd "$1"; ${promptCode(parts, "bash")}\n(exit ${status}); printf '%s' "\${PS1@P}"`;
  const out = execFileSync("bash", ["--norc", "-c", script, "bash", folder], { encoding: "utf8", env: { PATH: process.env.PATH, HOME: path.dirname(folder), LANG: "C.UTF-8" } });
  // eslint-disable-next-line no-control-regex
  return out.replace(/[\x01\x02]/g, "");
}

/** The same from the preview, with colours where Bash would switch them. */
function expected(parts: Part[], at: Situation): string {
  // A part that shows nothing still switches its colour: compare the pieces, not the codes.
  return preview(parts, at).map((p) => `<${[p.bold ? "1" : "", ANSI[p.colour]].filter(Boolean).join(";")}>${p.text}`).join("");
}
function pieces(printed: string): string {
  let code = "";
  let out = "";
  for (const m of printed.matchAll(/\x1b\[([\d;]*)m|([^\x1b]+)/g)) {
    if (m[2] === undefined) code = m[1].replace(/^0;?/, "");
    else out += `<${code}>${m[2]}`;
  }
  return out;
}
/** Neighbours with the same looks are one piece. */
const joined = (text: string) => {
  let last = "";
  return text.replace(/<([\d;]*)>/g, (all, code: string) => (code === last ? "" : ((last = code), all))).replace(/^<>/, "");
};

const p = (kind: Kind, colour: Colour = "", bold = false, text = ""): Part => ({ kind, colour, bold, text });

describe("prompt builder", () => {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), "prompt-"));
  const project = path.join(home, "shop");
  fs.mkdirSync(project);
  execFileSync("git", ["init", "-q", "-b", "main", project]);
  const root = process.getuid?.() === 0;
  const at = (folder: string, status: number): Situation => ({
    user: os.userInfo().username, host: os.hostname().split(".")[0], path: folder === home ? path.basename(home) : "~/shop", folder: "shop",
    time: "", seconds: "", date: "", branch: "main", status, root,
  });
  const fixed = (parts: Part[]) => parts.filter((x) => x.kind !== "time" && x.kind !== "seconds" && x.kind !== "date");

  const strange = [p("text", "red", false, "a\\b $HOME `id` 'x' \"y\" 100% !! \\u "), p("status", "cyan"), p("git", "result", true), p("text", "", true, "$(id)"), p("sign"), p("text", "alarm", false, "(x) ")];
  for (const [name, parts] of [...PRESETS, ["strange text", strange], ["only text", [p("text", "", false, "> ")]], ["nothing", []]] as Array<[string, Part[]]>) {
    test(`Bash prints the preview: ${name}`, () => {
      for (const status of [0, 2]) {
        expect(joined(pieces(inBash(fixed(parts), project, status)))).toBe(joined(expected(fixed(parts), at(project, status))));
      }
    });
  }

  test("time and date", () => {
    expect(inBash([p("time"), p("text", "", false, "|"), p("seconds"), p("text", "", false, "|"), p("date")], project, 0)).toMatch(/^\d\d:\d\d\|\d\d:\d\d:\d\d\|\d{4}-\d\d-\d\d$/);
  });

  test("every colour is between \\[ and \\], so that Bash counts the line's length right", () => {
    for (const [, parts] of PRESETS) expect(bashPrompt(parts).replace(/\\\[.*?\\\]/g, "")).not.toContain("\\e");
    expect(bashPrompt(PRESETS[0][1])).toBe("\\[\\e[1;32m\\]\\u@\\h\\[\\e[0m\\]:\\[\\e[1;34m\\]\\w\\[\\e[0m\\]\\$ ");
  });

  test("zsh", () => {
    expect(zshPrompt(PRESETS[0][1])).toBe("%B%F{green}%n@%m%b%f:%B%F{blue}%~%b%f%# ");
    expect(promptCode([p("text", "", false, "100% 'x' $y ")], "zsh")).toBe("setopt PROMPT_SUBST\nPROMPT='100%% '\\''x'\\'' \\$y '");
    expect(promptCode([p("text", "", false, "100% "), p("sign")], "zsh")).toBe("PROMPT='100%% %#'");
    expect(promptCode([p("text", "", false, "$y"), p("git")], "zsh")).toContain("setopt PROMPT_SUBST\nPROMPT='\\$y$(prompt_git)'");
  });

  test("an address holds the whole prompt", () => {
    for (const [, parts] of [...PRESETS, ["", strange] as const]) expect(fromAddress(toAddress(parts))).toEqual(parts);
    const all = (Object.keys(KINDS) as Kind[]).flatMap((kind) => (Object.keys(COLOURS) as Colour[]).map((colour) => p(kind, colour, colour === "red", kind === "text" ? "-b.=ä" : "")));
    for (const one of all) expect(fromAddress(toAddress([one]))).toEqual([one]);
    for (const bad of ["", "755", "user-pink", "text", "user=x", "text=%0A", "text=%", "constructor", "user..host"]) expect(fromAddress(bad), bad).toBeUndefined();
  });

  test("notes", () => {
    expect(promptNotes(PRESETS[0][1], "bash")).toEqual([]);
    expect(promptNotes([p("sign")], "bash").join(" ")).toMatch(/space at the end.*folder/);
    expect(promptNotes([], "bash").join(" ")).toContain("empty prompt");
  });
});
