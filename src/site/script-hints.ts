// Looks through a whole script for the mistakes that people make while they
// learn (the "Look for mistakes" button of the playground). It works on the
// parts found by explain.ts, so that text in quotes isn't mistaken for code.
// ShellCheck knows far more; this explains the common ones in plain words.
// Rather too few hints than wrong ones: a learner can't tell the difference.
import { explainCommand, type CommandData, type ExplainedPart } from "./explain.ts";
import { commandWarnings } from "./explain-warnings.ts";

export interface ScriptHint {
  /** Numbers of the lines, starting at 1. */
  lines: number[];
  /** danger: may destroy something. mistake: probably doesn't do what was meant. tip: works, but breaks easily. */
  kind: "danger" | "mistake" | "tip";
  /** With code between ‹ and ›. */
  text: string;
  /** A page with more about it. */
  url?: string;
}

interface Word {
  text: string;
  line: number;
  /** Its place among all words of the script. */
  order: number;
  /** It stands in a command line in double quotes: variables are filled in before that line is taken apart. */
  filled: boolean;
}
/** A loop from its first word to its done. */
interface Round {
  kind: "while" | "for";
  line: number;
  /** What it reads its input with: while read … */
  read?: Command;
  /** The input comes through a pipe. */
  piped: boolean;
  /** Behind done: < list.txt */
  redirections: string[];
  /** Behind the do. */
  inBody: boolean;
  /** Its first and its last word, and the last one behind it in the same function. */
  from: number;
  to: number;
  end: number;
}
interface Command extends Word {
  words: Word[];
  /** What comes behind it: |, &&, ||, ; or "" at the end of the line. */
  after: string;
  /** What stands before it: if, while, !, |, && … or "" */
  before: string;
  inFunction: boolean;
  /** Assignments in front of it, for this command only. */
  assignments: Word[];
  /** The loops around it, the innermost last. */
  rounds: Round[];
  /** Another shell runs it, or this one later: ssh web1 '…', trap '…' EXIT. */
  elsewhere: boolean;
}
interface Test {
  open: "[" | "[[";
  line: number;
  words: Word[];
  closed: boolean;
  after: string;
  before: string;
}
/** Where a piece of the script stands. */
interface Place {
  inFunction: boolean;
  rounds: Round[];
  elsewhere: boolean;
  filled: boolean;
}
interface Loop extends Word {
  variable: string;
  values: Word[];
}

const NO_DATA: CommandData = { commands: {}, pages: [] };
const SEPARATORS = new Set(["|", "|&", "||", "&&", ";", "&", "(", ")", ";;", ";&", ";;&"]);
const KEYWORDS = new Set(["if", "then", "elif", "else", "fi", "while", "until", "do", "done", "esac", "{", "}", "!", "time"]);
const ASSIGNMENT = /^([A-Za-z_]\w*)(\[[^\]]*\])?(\+?)=([\s\S]*)$/;
/** They read NAME=$value like an assignment, without splitting it. */
const DECLARES = new Set(["local", "export", "readonly", "declare", "typeset"]);
const lineBreaks = (text: string) => text.split("\n").length - 1;

/** The script taken apart: commands, tests, loops and assignments, each with its line. */
class Outline {
  commands: Command[] = [];
  tests: Test[] = [];
  loops: Loop[] = [];
  assignments: Word[] = [];
  /** (( )) on their own, with what comes behind. */
  calculations: Array<Word & { after: string; before: string }> = [];
  functions = new Map<string, number>();
  /** Lines with "else if". */
  elseIfs: number[] = [];
  /** Words of all kinds in which variables are looked up, in their order. */
  words: Word[] = [];
  rounds: Round[] = [];
  /** Here-documents without an end: the word that should end them. */
  endless: Word[] = [];
  private count = 0;

  constructor(parts: ExplainedPart[]) {
    this.read(parts, 1, { inFunction: false, rounds: [], elsewhere: false, filled: false });
  }

  private read(parts: ExplainedPart[], line: number, { inFunction: nested, rounds: around, elsewhere, filled }: Place): void {
    const make = (text: string, line: number): Word => ({ text, line, order: ++this.count, filled });
    let command: Command | undefined;
    let test: Test | undefined;
    let loop: Loop | undefined;
    let pending: Word[] = [];
    let before = "";
    let afterCase = false;
    let last: { after: string } | undefined;
    /** Open braces since a function's own one. */
    let depth = nested ? 1 : 0;
    let opens = false;
    const bodies: boolean[] = [];
    const hereTexts: Word[] = [];
    const rounds = [...around];
    const finished: Round[] = [];
    let done: Round | undefined;
    const begin = (kind: Round["kind"], line: number) => {
      const round: Round = { kind, line, piped: /^\|&?$/.test(before), redirections: [], inBody: false, from: this.count, to: Infinity, end: Infinity };
      rounds.push(round);
      this.rounds.push(round);
    };
    /** The end of a function: what comes now can't be meant to use its loops. */
    const leave = () => {
      for (const r of finished.splice(0)) r.end = this.count;
    };

    const end = (sign: string) => {
      if (last && last.after === "") last.after = sign;
      if (sign === "" && test) {
        test = undefined; // a [ that was never closed
      }
      if (sign !== "") last = undefined;
      command = undefined;
      loop = undefined;
      done = undefined;
      pending = [];
      before = sign === ";" || sign === "&" ? "" : sign;
    };

    for (const part of parts) {
      const { text } = part;
      const at = line;
      line += lineBreaks(text);
      if (!part.note) {
        // After a | or &&, the line goes on in the next one.
        if (text.includes("\n") && (command || test || !/^(\|\|?|\|&|&&)$/.test(before))) {
          end("");
          last = undefined;
        }
        continue;
      }
      if (text.startsWith("#") && /^(A comment|Says which)/.test(part.note)) continue;
      if (hereTexts.length > 0 && /^The (text itself|end of the text)/.test(part.note)) {
        // The body of a here-document, and then the line that ends it. Quotes in it are ordinary letters.
        if (part.note.startsWith("The end")) hereTexts.shift();
        else if (!part.note.includes("taken literally")) this.words.push(make(`"${text.replace(/["']/g, " ")}"`, at));
        continue;
      }
      const word = make(text, at);
      if (/^\d*<<-?[^<]/.test(text)) {
        hereTexts.push({ ...word, text: text.replace(/^\d*<<-?\s*|["'\\]/g, "") });
        command?.words.push(word);
        continue;
      }
      if (part.inside) this.readInside(part, at, { inFunction: depth > 0, rounds: rounds.filter((r) => r.inBody), elsewhere, filled: false });

      if (test) {
        if (text === (test.open === "[" ? "]" : "]]")) {
          test.closed = true;
          last = test;
          test = undefined;
        } else {
          test.words.push(word);
          this.words.push(word);
          if (test.open === "[" && SEPARATORS.has(text)) {
            test = undefined;
            end(text);
          }
        }
        continue;
      }
      if (SEPARATORS.has(text)) {
        // A function's body can be in ( ) as well.
        if (text === "(") {
          bodies.push(opens);
          if (opens) depth++;
          opens = false;
        } else if (text === ")" && bodies.pop() && --depth === 0) leave();
        end(text);
        continue;
      }
      const defined = /^(?:function\s+)?([\w.:-]+)\s*(\(\s*\))?$/.exec(text);
      if (defined && /^Defines a function/.test(part.note)) {
        if (!this.functions.has(defined[1])) this.functions.set(defined[1], at);
        if (depth === 0) leave();
        opens = true;
        end("");
        continue;
      }
      if (command) {
        command.words.push(word);
        this.words.push(word);
        continue;
      }
      if (loop) {
        if (text !== "in") {
          loop.values.push(word);
          this.words.push(word);
        }
        continue;
      }
      if (text === "[" || text === "[[") {
        test = { open: text, line: at, words: [], closed: false, after: "", before };
        this.tests.push(test);
        continue;
      }
      if (KEYWORDS.has(text)) {
        if (text === "{") {
          if (opens || depth > 0) depth++;
          opens = false;
        } else if (text === "}" && depth > 0 && --depth === 0) leave();
        if (text === "if" && before === "else") this.elseIfs.push(at);
        if (text === "while" || text === "until") begin("while", at);
        if (text === "do" && rounds.length > around.length) rounds.at(-1)!.inBody = true;
        if (text === "done" && rounds.length > around.length) {
          done = rounds.pop()!;
          done.to = this.count;
          finished.push(done);
        }
        before = text;
        continue;
      }
      if (afterCase) {
        afterCase = false; // the value; then "in" and the patterns
        this.words.push(word);
        continue;
      }
      if (text === "case") {
        afterCase = true;
        continue;
      }
      const forName = /^(?:for|select)\s+(\w+)$/.exec(text);
      if (forName) {
        loop = { ...word, variable: forName[1], values: [] };
        this.loops.push(loop);
        begin("for", at);
        continue;
      }
      if (text.startsWith("((") || /^for\s*\(\(/.test(text)) {
        const calculation = { ...word, after: "", before };
        if (text.startsWith("((")) this.calculations.push(calculation);
        else begin("for", at);
        last = calculation;
        this.words.push({ ...word, text: `$${text.replace(/^for\s*/, "")}` });
        continue;
      }
      if (part.command) {
        command = { ...word, words: [], after: "", before, inFunction: depth > 0, assignments: pending, rounds: rounds.filter((r) => r.inBody), elsewhere };
        this.commands.push(command);
        const round = rounds.at(-1);
        if (text === "read" && round?.kind === "while" && !round.inBody) round.read ??= command;
        last = command;
        pending = [];
        this.words.push(word);
        continue;
      }
      if (ASSIGNMENT.test(text)) {
        this.assignments.push(word);
        pending.push(word);
        this.words.push(word);
        continue;
      }
      if (/^\d*[<>&]/.test(text)) {
        this.words.push(word);
        done?.redirections.push(text);
      }
    }
    this.endless.push(...hereTexts);
    if (around.length > 0 || nested || elsewhere) leave();
  }

  /** Commands in $( ), ` ` and <( ), and in quotes for another shell. Nothing behind them belongs to them. */
  private readInside(part: ExplainedPart, line: number, place: Place): void {
    const forShell = part.note!.startsWith("A whole command line");
    const inner = { ...place, elsewhere: place.elsewhere || forShell, filled: forShell && part.text.startsWith('"') };
    const starts = part.inside!.flatMap((p, i) => (p.at === undefined ? [] : [i]));
    for (const [i, from] of starts.entries()) this.read(part.inside!.slice(from, starts[i + 1]), line + lineBreaks(part.text.slice(0, part.inside![from].at)), inner);
  }
}

/** Spaces in place of the text, but the same lines. */
const blank = (text: string) => text.replace(/[^\n]/g, " ");
/** The word without what's in single quotes or behind a backslash. Everything else keeps its place. */
const filledIn = (word: string) => word.replace(/\\[\s\S]/g, blank).replace(/"(?:[^"`]|`[^`]*`)*"|'[^']*'/g, (q) => (q[0] === "'" ? blank(q) : q));
/** The line in which a place inside a word stands. */
const lineAt = (word: Word, at: number) => word.line + lineBreaks(word.text.slice(0, at));

/** Variables and $( ) in a word that stand outside of double quotes. */
function unquoted(word: string): Array<{ text: string; at: number }> {
  const found: Array<{ text: string; at: number }> = [];
  let double = false;
  for (let i = 0; i < word.length; i++) {
    const c = word[i];
    if (c === "\\") i++;
    else if (c === '"') double = !double;
    else if (c === "'" && !double) i = Math.max(i, word.indexOf("'", i + 1));
    else if (c === "$" || c === "`") {
      const text = c === "`" ? word.slice(i, word.indexOf("`", i + 1) + 1 || word.length) : expansion(word.slice(i));
      if (text.length < 2) continue;
      if (!double) found.push({ text, at: i });
      i += text.length - 1;
    }
  }
  return found;
}

/** The $name, ${…}, $(…) or $((…)) at the beginning of the text. */
function expansion(text: string): string {
  const simple = /^\$([A-Za-z_]\w*|[0-9?@*#$!_-])/.exec(text);
  if (simple) return simple[0];
  const open = text[1];
  if (open !== "{" && open !== "(") return "$";
  const close = open === "{" ? "}" : ")";
  let depth = 0;
  for (let i = 1; i < text.length; i++) {
    if (text[i] === "\\") i++;
    else if (text[i] === "'" && open === "(") i = Math.max(i, text.indexOf("'", i + 1));
    else if (text[i] === open) depth++;
    else if (text[i] === close && --depth === 0) return text.slice(0, i + 1);
  }
  return text;
}

/** The text without what Bash puts in: $name, ${…}, $(…), $((…)) and `…`. */
function withoutExpansions(text: string): string {
  let rest = "";
  for (let i = 0; i < text.length; i++) {
    if (text[i] === "$") i += expansion(text.slice(i)).length - 1;
    else if (text[i] === "`") i = text.indexOf("`", i + 1) < 0 ? text.length : text.indexOf("`", i + 1);
    else rest += text[i];
  }
  return rest;
}

/** The variable of $name or ${name…}, if it's one that could contain spaces. */
const nameOf = (variable: string) => /^\$\{?([A-Za-z_]\w*|[0-9]+)/.exec(variable)?.[1];
/** The text without its quotes. */
const plain = (word: string) => word.replace(/["']/g, "");
const isRedirection = (word: string) => /^(\d*|&)[<>]/.test(word);
const bare = (word: string) => word.replace(/\\.|'[^']*'|"(?:\\.|[^"\\])*"/g, "");

/** Names used as $name, ${name}, and in calculations. */
function namesUsed(word: string): Array<{ name: string; at: number }> {
  return [...filledIn(word).matchAll(/\$\{?[#!]?([A-Za-z_]\w*)/g)].map((m) => ({ name: m[1], at: m.index }));
}

/** One letter more, less or different, two swapped, or only other capitals. */
function looksLike(a: string, b: string): boolean {
  if (a === b || Math.abs(a.length - b.length) > 1) return false;
  if (a.toLowerCase() === b.toLowerCase()) return true;
  if (Math.min(a.length, b.length) < 4) return false;
  let i = 0;
  while (i < a.length && a[i] === b[i]) i++;
  let [x, y] = [a.slice(i), b.slice(i)];
  if (x.length >= 2 && y.length >= 2 && x[0] === y[1] && x[1] === y[0] && x.slice(2) === y.slice(2)) return true;
  if (/\d$/.test(a) || /\d$/.test(b) || a + "s" === b || b + "s" === a) return false; // file1 and file2, name and names
  if (x.length === y.length) [x, y] = [x.slice(1), y.slice(1)];
  else if (x.length > y.length) x = x.slice(1);
  else y = y.slice(1);
  return x === y;
}

/** The right way to write "~/my photos". */
const homePath = (word: string) => `Write ‹"$HOME/${plain(word.replace(/^[\d<>\s]*/, "")).slice(2)}"›.`;
const TAKES_FILES = new Set(["cd", "ls", "cat", "cp", "mv", "rm", "mkdir", "rmdir", "touch", "ln", "head", "tail", "less", "wc", "sort", "uniq", "tar", "chmod", "chown", "find", "source", ".", "rsync", "scp", "du", "stat", "tee", "bash", "sh", "nano", "diff"]);

/** They get single files, which the shell finds for *.txt. (find, tar and rsync have patterns of their own.) */
const TAKES_NAMES = new Set(["rm", "cat", "cp", "mv", "ls", "head", "tail", "wc", "chmod", "chown", "sort", "less", "du", "touch"]);
/** Bash itself fills these in: always a number. */
const NUMBERS = new Set(["EUID", "UID", "RANDOM", "SRANDOM", "SECONDS", "LINENO", "PPID", "BASHPID", "OPTIND", "SHLVL", "EPOCHSECONDS"]);
/** The value of a variable that nobody knows before the script runs. */
const UNKNOWN = "$unknown";
/** Commands that print numbers or IDs, so that splitting their output is right. */
const PRINTS_IDS = /^(\$\(|`)\s*(sudo\s+)?(seq|nproc|id -u|jobs|pgrep|pidof|lsof\b.*\s-\w*t|(docker|podman)\b.*\s-\w*q)\b/;
/** kill $(…), apt install $(…): the command wants a list. */
function takesList(line: string): boolean {
  return /^(sudo )?(kill|wait|(docker|podman)( container| image)? (stop|start|restart|kill|rm|rmi)|(apt|apt-get|dnf|yum|apk|brew|pip3?|npm|zypper)\b.* (install|add|remove)|pacman)\b/.test(line);
}

const list = (words: string[]) => (words.length < 2 ? words.join("") : `${words.slice(0, -1).join(", ")} and ${words.at(-1)}`);

export function scriptHints(script: string): ScriptHint[] {
  const other = /^#!.*\b(awk|gawk|sed|python[\d.]*|perl|node|ruby|php|make)\b/.exec(script)?.[1];
  if (other) return [{ lines: [1], kind: "tip", text: `The first line gives this script to ${other}, so the rest isn't checked: this only knows Bash.`, url: "/syntax/shebang/" }];
  const parts = explainCommand(script, NO_DATA);
  const all = new Outline(parts);
  const hints = new Map<string, ScriptHint>();
  const add = (kind: ScriptHint["kind"], line: number, text: string, url?: string) => {
    const known = hints.get(text);
    if (known) known.lines = [...new Set([...known.lines, line])].sort((a, b) => a - b);
    else hints.set(text, { lines: [line], kind, text, url });
  };
  const danger = (line: number, text: string, url?: string) => add("danger", line, text, url);
  const mistake = (line: number, text: string, url?: string) => add("mistake", line, text, url);
  const tip = (line: number, text: string, url?: string) => add("tip", line, text, url);

  const lines = script.split("\n");
  const stopsAtErrors = all.commands.some((c) => c.text === "set" && (c.words.some((w) => /^-[A-Za-z]*e/.test(w.text)) || c.words.some((w) => w.text === "errexit"))) || /^#!.*\s-e/.test(script);

  const stopsAtUnset = all.commands.some((c) => c.text === "set" && c.words.some((w) => /^-[A-Za-z]*u/.test(w.text) || w.text === "nounset"));

  // ---- the first line
  const shebang = lines.findIndex((l) => l.startsWith("#!"));
  if (shebang > 0 && lines.slice(0, shebang).every((l) => /^\s*(#|$)/.test(l))) mistake(shebang + 1, "The line with ‹#!› only counts if it's the very first one, without anything above it.", "/syntax/shebang/");
  else if (shebang < 0 && /^\s+#!/.test(script)) mistake(1, "The ‹#!› must be the first two characters of the script, without a space or an empty line in front.", "/syntax/shebang/");
  else if (shebang !== 0 && lines.filter((l) => l.trim() !== "").length >= 3) tip(1, "The first line doesn't say which program runs the script. Put ‹#!/bin/bash› there, or it may be run by another shell.", "/syntax/shebang/");
  const forSh = /^#!\s*(\/usr)?\/bin\/(env\s+)?(sh|dash)\b/.test(script);
  if (forSh) {
    const found: Array<[line: number, what: string]> = [];
    for (const t of all.tests) if (t.open === "[[") found.push([t.line, "[[ ]]"]);
    for (const c of all.calculations) found.push([c.line, "(( ))"]);
    for (const a of all.assignments) if (/^\w+\+?=\(/.test(a.text)) found.push([a.line, "lists in parentheses"]);
    for (const w of all.words) {
      if (/^\d*<<</.test(w.text)) found.push([w.line, "<<<"]);
      if (/^[<>]\(/.test(w.text)) found.push([w.line, `${w.text[0]}( )`]);
      if (/\$\{\w+(\^|,|\/|:\d|\[)/.test(w.text)) found.push([w.line, /\$\{\w+(\^\^?|,,?|\/\/?|:|\[)/.exec(w.text)![0].replace(/\w+/, "x") + (w.text.includes("[") ? "…]}" : "…}")]);
    }
    if (found.length > 0) mistake(1, `The first line gives the script to ‹sh›, but it uses what only Bash knows: ${list([...new Set(found.map(([, what]) => (what.includes(" in ") ? what : `‹${what}›`)))].slice(0, 4))} (line ${found[0][0]}). Write ‹#!/bin/bash›.`, "/guides/bash-sh-zsh/");
  }

  // ---- what kind of variables there are
  const arrays = new Set<string>();
  /** Those made with declare -A. */
  const byName = new Set<string>();
  const values = new Map<string, string[]>();
  /** Those made with declare -i: they calculate. */
  const integers = new Set<string>();
  /** Where a variable gets a new value. */
  const sets: Array<{ name: string; order: number }> = [];
  const set = (name: string, value: string, order?: number) => {
    values.set(name, [...(values.get(name) ?? []), value]);
    if (order !== undefined) sets.push({ name, order });
  };
  /** Assignments of all kinds, also those behind local and the like. */
  const given = [...all.assignments, ...all.commands.filter((c) => DECLARES.has(c.text)).flatMap((c) => c.words.filter((w) => ASSIGNMENT.test(w.text)))];
  /** What read, mapfile or getopts fills. */
  const filledBy = (c: Command) => {
    const words = c.words.map((w) => w.text);
    const names = words.filter((w) => /^[A-Za-z_]\w*$/.test(w));
    const takes = c.text === "read" ? /^-[a-z]*[adinNptu]$/ : /^-[a-zA-Z]$/;
    const own = names.filter((w) => !takes.test(words[words.indexOf(w) - 1] ?? "") || /^-[a-z]*a$/.test(words[words.indexOf(w) - 1] ?? ""));
    return c.text === "getopts" ? own.slice(-1) : own;
  };
  let othersSet = false; // variables may come from somewhere else
  for (const a of all.assignments) {
    const [, name, index, , value] = ASSIGNMENT.exec(a.text)!;
    if (value.startsWith("(") || index) arrays.add(name);
    set(name, value, a.order);
  }
  for (const l of all.loops) set(l.variable, l.values.length > 0 && l.values.every((v) => /^(\{-?\d+\.\.-?\d+(\.\.\d+)?\}|[\w.,:@%+/-]+|\$\(seq [^)]*\)|"?\$\{!\w+\[@\]\}"?)$/.test(v.text)) ? "0" : UNKNOWN, l.order);
  for (const c of all.commands) {
    const words = c.words.map((w) => w.text);
    const names = () => words.filter((w) => /^[A-Za-z_]\w*$/.test(w));
    if (DECLARES.has(c.text)) {
      const isArray = words.some((w) => /^-[a-z]*[aA]/.test(w));
      const isNumber = words.some((w) => /^-[a-z]*i/.test(w));
      for (const w of c.words) {
        const m = ASSIGNMENT.exec(w.text);
        const name = m?.[1] ?? /^[A-Za-z_]\w*$/.exec(w.text)?.[0];
        if (!name) continue;
        if (words.some((o) => /^-[a-z]*A/.test(o))) byName.add(name);
        if (isNumber) integers.add(name);
        if (isArray || m?.[4].startsWith("(")) arrays.add(name);
        if (m) set(name, isNumber ? "0" : m[4], w.order);
        else values.set(name, values.get(name) ?? []);
        if (words.some((o) => /^-[a-z]*n/.test(o))) othersSet = true; // a reference to another variable
      }
    } else if (c.text === "read" || c.text === "getopts" || c.text === "mapfile" || c.text === "readarray") {
      for (const name of filledBy(c)) set(name, UNKNOWN, c.order);
      if (c.text === "mapfile" || c.text === "readarray") names().slice(-1).forEach((n) => arrays.add(n));
      else if (c.text === "read") words.forEach((w, i) => /^-[a-z]*a$/.test(w) && arrays.add(words[i + 1]));
    } else if (c.text === "printf") {
      const at = words.indexOf("-v");
      if (at >= 0) set(plain(words[at + 1] ?? "").replace(/\[.*/, ""), UNKNOWN, c.order);
    } else if (c.text === "let") c.words.forEach((w) => /^["']?[A-Za-z_]\w*/.test(w.text) && set(/[A-Za-z_]\w*/.exec(w.text)![0], "0", w.order));
    else if (["source", ".", "eval", "wait", "coproc"].includes(c.text)) othersSet = true;
  }
  for (const m of script.matchAll(/\(\(\s*([A-Za-z_]\w*)\s*(?:=[^=]|\+\+|--|[-+*/]=)/g)) set(m[1], "0");
  for (const c of all.calculations) for (const m of c.text.matchAll(/([A-Za-z_]\w*)\s*(?:=(?!=)|\+\+|--|[-+*/%]=)|(?:\+\+|--)([A-Za-z_]\w*)/g)) sets.push({ name: m[1] ?? m[2], order: c.order });
  for (const m of script.matchAll(/\$\{([A-Za-z_]\w*):?=/g)) set(m[1], UNKNOWN);
  // Only numbers or plain words such as list.txt go in, so quotes make no difference.
  const isHarmless = (name: string, empty = false) => {
    const known = values.get(name);
    if (known === undefined) return NUMBERS.has(name) && !forSh;
    return known !== undefined && known.length > 0 && known.every((v) => (empty && plain(v) === "") || /^([\w.,:@%+/-]+|\$\(\(.*\)\)|\$#|\$\{#[^}]*\}|\$\?|\$\$|\$!)$/.test(plain(v)));
  };
  const elements = (name: string) => `"\${${name}[@]}"`;

  // ---- variables without quotes
  const withoutQuotes = (word: Word, where: "argument" | "test" | "redirection", wantsList = false) => {
    if (word.filled) return;
    for (const { text: variable, at } of unquoted(word.text)) {
      const line = lineAt(word, at);
      if (/^\$(\(\(|[?#$!-]|\{#|\{!\w+\[)/.test(variable)) continue;
      if (/^\$([@*]$|\{[@*]|\{\w+\[[@*]\])/.test(variable)) {
        mistake(line, `Without quotes, ‹${variable}› is split at every space, so “two words” become two. Write ‹"${variable.replace("*", "@")}"›.`, "/syntax/positional-parameters/");
        continue;
      }
      const name = nameOf(variable);
      if (name && isHarmless(name, where === "argument")) continue;
      if (/^(\$\(|`)/.test(variable)) {
        if (where !== "test" && !wantsList && !PRINTS_IDS.test(variable)) mistake(line, `Without quotes, the output of ${variable.length > 40 || variable.includes("\n") ? "this command" : `‹${variable}›`} is split at every space. If it's meant as one value, put it in double quotes.`, "/syntax/word-splitting/");
        continue;
      }
      if (!name) continue;
      if (where === "redirection") tip(line, `Put ‹${variable}› in quotes: if it's empty or has a space in it, Bash says “ambiguous redirect”.`, "/errors/ambiguous-redirect/");
      else if (where === "test") mistake(line, `Without quotes, this test breaks when ‹${variable}› is empty or has a space in it. Write ‹"${variable}"›, or use ‹[[ ]]›.`, "/errors/unary-operator-expected/");
      else mistake(line, `Without quotes, ‹${variable}› is split at every space, and a ‹*› in it becomes file names. Write ‹"${variable}"›.`, "/syntax/word-splitting/");
    }
  };

  for (const a of all.assignments) {
    const [, name, , , value] = ASSIGNMENT.exec(a.text)!;
    // In a message, "~/list.txt" is fine. So: is it used as a file anywhere?
    const uses = (w: Word) => new RegExp(`^(\\d*[<>]+\\s*)?"?\\$\\{?${name}\\b`).test(w.text);
    const asFile = all.commands.some((c) => c.words.some((w) => uses(w) && (TAKES_FILES.has(c.text) || isRedirection(w.text)))) || all.tests.some((t) => t.words.some((w, i) => uses(w) && /^-[a-z]$/.test(t.words[i - 1]?.text ?? "")));
    if (asFile && /^["']~\/\S*["']$/.test(value)) mistake(a.line, `In quotes, ‹~› isn't your home folder. ${homePath(value)}`, "/syntax/quoting/");
  }

  // ---- lists and calculations
  for (const a of given) {
    const [, name, index, plus, value] = ASSIGNMENT.exec(a.text)!;
    if (value.startsWith("(")) {
      const items = value.replace(/^\(|\)$/g, "").replace(/"[^"]*"|'[^']*'/g, "x").trim().split(/\s+/);
      if ((items.length > 1 && items.slice(0, -1).every((i) => /.,$/.test(i))) || (items.length === 1 && /^\w+(,\w+)+$/.test(items[0]))) mistake(a.line, `The elements of a list are separated by spaces only. Here, the commas become part of them. Write ‹${name}=(a b c)›.`, "/syntax/arrays/");
    }
    if (!integers.has(name) && !/version|tag|build|mode|date/i.test(value + name)) {
      const sum = /^\$\{?([A-Za-z_]\w*|\d)\}?([+*])\$?\{?([A-Za-z_]\w*|\d+)\}?$/.exec(value) ?? /^([A-Za-z_]\w*)([-+*])(\d+)$/.exec(value);
      const number = (n: string) => /^\d+$/.test(n) || (values.get(n) ?? []).every((v) => /^(-?\d+|\$[\s\S]*)$/.test(plain(v)) || v === value);
      const operand = (n: string, dollar: boolean) => (dollar && /^\d+$/.test(n) ? `$${n}` : n);
      if (sum && (value.startsWith("$") || sum[1] === name) && number(sum[1]) && number(sum[3])) mistake(a.line, `Bash doesn't calculate here: ‹${name}› becomes a text with a ‹${sum[2]}› in it. Write ‹${name}=$((${operand(sum[1], value.startsWith("$"))} ${sum[2]} ${operand(sum[3], /[+*]\$/.test(value))}))›.`, "/syntax/arithmetic/");
    }
    if (plus && /^\(\$\{?\w+\}?\)$/.test(value)) mistake(a.line, `Without quotes, ‹${value.slice(1, -1)}› becomes several elements if it has a space in it. Write ‹${name}+=("${value.slice(1, -1)}")›.`, "/syntax/arrays/");
    const key = index && plain(index.slice(1, -1));
    if (key && /^[A-Za-z][\w .-]*$/.test(key) && !values.has(key) && !byName.has(name) && !othersSet) mistake(a.line, `For names in the brackets, Bash needs the line ‹declare -A ${name}› first. Without it, ‹[${key}]› counts as ‹[0]›.`, "/syntax/associative-arrays/");
  }

  // ---- commands
  /** Variables that are used behind a place, before they get a new value there. */
  const usedBehind = (from: number, to: number) =>
    new Set(all.words.filter((w) => w.order > from && w.order <= to).flatMap((w) => namesUsed(w.text).map((n) => n.name).filter((name) => !sets.some((s) => s.name === name && s.order > from && s.order < w.order))));
  const keepsLoops = !script.includes("lastpipe");
  for (const c of all.commands) {
    const name = c.text;
    const words = c.words.map((w) => w.text);
    const line = c.line;

    const dollar = /^\$\{?([A-Za-z_]\w*)\}?=/.exec(name);
    if (dollar && !c.elsewhere) mistake(line, `To set a variable, write its name without the ‹$›: ‹${dollar[1]}=…›`, "/syntax/variables/");
    if (c.assignments.length > 0 && /^[-+*/%]$/.test(name)) {
      mistake(line, `Bash doesn't calculate here: it sets the variable and then looks for a command called ‹${name}›. Write ‹${ASSIGNMENT.exec(c.assignments.at(-1)!.text)![1]}=$((…))›.`, "/syntax/arithmetic/");
      continue;
    }
    const before = c.assignments.length === 1 ? ASSIGNMENT.exec(c.assignments[0].text)! : undefined;
    if (before && before[1] !== "IFS" && before[1] === before[1].toLowerCase() && before[4] === "") {
      mistake(line, `There must be no space after the ‹=›. Like this, ‹${before[1]}› is empty, and ‹${name}› is a command.`, "/syntax/variables/");
      continue;
    }
    if (DECLARES.has(name)) {
      for (const w of c.words) {
        if (/^\$\w+/.test(w.text) && name !== "export") mistake(w.line, `‹${name}› takes the name of the variable, without the ‹$›.`, "/syntax/local-variables/");
        const m = ASSIGNMENT.exec(w.text);
        if (m && name !== "export" && /^"?\$\((?!\()/.test(m[4]) && c.inFunction && stopsAtErrors) tip(w.line, `With ‹set -e›, the script goes on if this command fails, because ‹${name}› itself succeeds. Write two lines: first ‹${name} ${m[1]}›, then ‹${m[1]}=$(…)›.`, "/guides/strict-mode/");
      }
      if (name === "local" && !c.inFunction) mistake(line, "‹local› only works inside a function.", "/syntax/local-variables/");
      continue;
    }
    if (name === "return") {
      if (!c.inFunction && !script.includes("BASH_SOURCE")) mistake(line, "‹return› only works inside a function. To end the script, use ‹exit›.", "/syntax/exit-status/");
    }
    if (name === "return" || name === "exit") {
      const value = plain(words[0] ?? "");
      if (/^-\d+$/.test(value)) mistake(line, `The exit status goes from 0 to 255, so ${value} becomes ${((Number(value) % 256) + 256) % 256}.`, "/syntax/exit-status/");
      else if (value && !/^(\d+$|\$|`)/.test(value) && !isRedirection(value)) mistake(line, `‹${name}› takes a number from 0 to 255, the exit status. To give back a text, print it with ‹echo› and catch it with ‹$(…)›.`, "/syntax/functions/");
      else if (Number(value) > 255) mistake(line, `The exit status goes from 0 to 255, so ${value} becomes ${Number(value) % 256}.`, "/syntax/exit-status/");
      continue;
    }
    if (name === "test" || name === "[") continue;

    const text = name === "echo" || name === "printf";
    for (const [i, w] of c.words.entries()) {
      if (/^\d*<<</.test(w.text) || w.filled) continue;
      const redirection = isRedirection(w.text);
      withoutQuotes(w, redirection ? "redirection" : "argument", takesList([name, ...words].join(" ")));
      if (/\{-?\w+\.\.\$|\{\$\{?\w+\}?\.\./.test(bare(w.text))) mistake(w.line, "Braces such as ‹{1..$n}› are read before the variable, so they stay as they are. Count with ‹for ((i = 1; i <= n; i++))›.", "/syntax/brace-expansion/");
      if (/^(\d*[<>]+\s*)?["']~\//.test(w.text) && (redirection || TAKES_FILES.has(name))) mistake(w.line, `In quotes, ‹~› isn't your home folder. ${homePath(w.text)}`, "/syntax/quoting/");
      if ((text || TAKES_NAMES.has(name) || /^(mkdir|cd|curl)$/.test(name)) && /^'[^']*\$\{?[A-Za-z_]\w*[^']*'$/.test(w.text)) {
        const used = /\$\{?([A-Za-z_]\w*)/.exec(w.text)![1];
        if (values.has(used)) mistake(w.line, `In single quotes, ‹$${used}› is ${text ? "printed" : "taken"} as it is, not its value. Use double quotes.`, "/syntax/quoting/");
      }
      if (TAKES_NAMES.has(name) && /^(["'])(?:(?!\1)[^:])*\*(?:(?!\1)[^:])*\1$/.test(w.text.replace(/\$(\*|\{[^}]*\})/g, "")) && /\w/.test(w.text)) mistake(w.line, `In quotes, the star isn't replaced by file names: ‹${name}› looks for a file that is called ‹${plain(w.text)}›. Leave the star outside of the quotes.`, "/syntax/glob/");
      if (name === "find" && /^-i?(name|path)$/.test(words[i - 1] ?? "") && /[*?[]/.test(bare(w.text))) mistake(w.line, `Put the pattern in quotes: ‹${words[i - 1]} ${/[$`]/.test(w.text) ? `"${plain(w.text)}"` : `'${plain(w.text)}'`}›. Otherwise the shell may replace it by the names in this folder, before ‹find› sees it.`, "/commands/find/");
      if (name === "tr" && /^\[.*\]$/.test(bare(w.text))) mistake(w.line, `Put ‹${w.text}› in quotes: otherwise the shell may replace it by a file with a one-letter name.`, "/commands/tr/");
    }
    const format = name === "printf" ? (words[words[0] === "-v" ? 2 : 0] ?? "") : "";
    for (const m of /^"/.test(format) ? filledIn(format).matchAll(/(%[-+ 0#]*(?:\d*\.)?)?\$\{?([A-Za-z_]\w*|\d+)/g) : []) {
      const known = values.get(m[2]) ?? [];
      // Fine: a width such as %${width}s, a % that is meant as one, and colours.
      if (m[1] || known.some((v) => v.includes("%")) || (known.length > 0 && known.every((v) => !/[$`]/.test(v) || /^"?\$\(tput /.test(v) || /^\$'/.test(v)))) continue;
      tip(line, `The first text of ‹printf› is a pattern: a ‹%› in the variable would be taken for a placeholder. Write ‹%s› in its place, and ‹"$${m[2]}"› behind the text.`, "/commands/printf/");
    }
    if ((name === "read" || name === "unset") && c.words.some((w) => /^\$[A-Za-z_]/.test(w.text))) {
      const w = c.words.find((o) => /^\$[A-Za-z_]/.test(o.text))!;
      mistake(w.line, `‹${name}› takes the name of the variable, without the ‹$›: ‹${name} ${w.text.slice(1)}›.`, name === "read" ? "/commands/read/" : "/commands/unset/");
    }
    if (name === "read" && (c.before === "while" || (c.assignments.length > 0 && c.assignments[0].text.startsWith("IFS"))) && !words.some((w) => /^-[a-z]*r/.test(w))) tip(line, "Without ‹-r›, ‹read› takes a backslash in the text for a sign with a special meaning, and removes it. Write ‹read -r›.", "/syntax/read-lines/");
    if (name === "cd" && !stopsAtErrors && !["&&", "||", "|", ")"].includes(c.after) && !["if", "while", "until", "elif", "!", "&&"].includes(c.before) && plain(words[0] ?? "") !== "" && !/^(-|\.\.|\/)$/.test(plain(words[0]))) {
      tip(line, "If this folder doesn't exist, the script goes on in the wrong one. Write ‹cd … || exit 1›.", "/commands/cd/");
    }
    if (name === "read" && /^\|&?$/.test(c.before) && keepsLoops) {
      const behind = usedBehind(c.order, Infinity);
      const lost = filledBy(c).find((n) => sets.some((s) => s.name === n && s.order === c.order) && behind.has(n));
      if (lost) mistake(line, `After a ‹|›, ‹read› runs in a process of its own, so ‹${lost}› is lost right away. Write ‹read -r ${lost} < <(command)› or ‹${lost}=$(command)›.`, "/syntax/read-lines/");
    }
    if (name === "trap" && /^"/.test(words[0] ?? "") && /\$[\w({]/.test(filledIn(words[0]))) tip(line, "In double quotes, the variable is filled in now, not when the ‹trap› runs. Use single quotes around the command.", "/syntax/trap/");
    if (name === "xargs" && c.before === "|" && !words.some((w) => /^-\w*0|^--null|^-d|^--delimiter|^-[Ii]|^--replace/.test(w))) {
      const from = all.commands[all.commands.indexOf(c) - 1];
      if (from?.text === "find" && !from.words.some((w) => w.text === "-print0")) tip(line, "‹xargs› splits the names at spaces. Write ‹find … -print0 | xargs -0 …›, or ‹find … -exec … {} +›.", "/commands/xargs/");
    }
    if (name === "ssh" && !/^\|&?$/.test(c.before) && !words.some((w) => /^-\w*n/.test(w) || /^\d*</.test(w))) {
      const round = c.rounds.filter((r) => r.read).at(-1);
      const shared = round && (round.piped || round.redirections.some((r) => /^<(?!&)/.test(r))) && !round.read!.words.some((w) => /^-\w*u|^\d*<&/.test(w.text));
      if (shared) mistake(line, `‹ssh› reads the rest of the list that the loop in line ${round.line} goes through, so there is only one round. Write ‹ssh -n›.`, "/howto/run-on-several-servers/");
    }
    const defined = all.functions.get(name);
    // ls() { command ls -l "$@"; } puts something around a command that is there already.
    const around = defined !== undefined && (TAKES_FILES.has(name) || new RegExp(`\\b(command|builtin)\\s+${name.replace(/\W/g, "\\$&")}(\\s|$)`, "m").test(script));
    if (defined !== undefined && !around && !c.inFunction && !c.elsewhere && defined > line) mistake(line, `‹${name}› is only defined further down, in line ${defined}. A function must be defined before the line that calls it.`, "/syntax/functions/");
  }
  // cat list | while read …: what the loop sets is gone behind it.
  for (const r of all.rounds) {
    if (!r.piped || !r.read || !keepsLoops) continue;
    const behind = usedBehind(r.to, r.end);
    const lost = sets.find((s) => s.order > r.read!.order && s.order <= r.to && behind.has(s.name));
    if (lost) mistake(r.line, `After a ‹|›, the loop runs in a process of its own: what it does to ‹${lost.name}› is lost behind ‹done›. Write ‹done < <(command)› or ‹done < file› instead of the pipe.`, "/syntax/read-lines/");
  }
  // A here-document that goes on to the end of the script.
  for (const { text, line, order } of all.endless) {
    const almost = lines.findIndex((l, i) => i >= line && l.trim() === text && l !== text) + 1;
    if (order && almost > 0) mistake(almost, `Only a line with nothing but ‹${text}› ends the text that begins in line ${line}, without a space in front of it or behind it. Like this, the rest of the script belongs to the text.`, "/syntax/here-document/");
    else mistake(line, `The text that begins here has no end: there must be a line with nothing but ‹${text}›. Without it, the rest of the script belongs to the text.`, "/syntax/here-document/");
  }

  // ---- for loops
  for (const l of all.loops) {
    const only = l.values.length === 1 ? l.values[0].text : "";
    if (/^"[^"$]*[*?][^"$]*"$|^'[^']*[*?][^']*'$/.test(only)) mistake(l.line, `In quotes, the star isn't replaced by file names, so the loop has one round, with ‹${plain(only)}› itself. Leave out the quotes around the star.`, "/syntax/glob/");
    const quoted = /^"\$\{?([A-Za-z_]\w*)\}?"$/.exec(only)?.[1];
    if (quoted && !arrays.has(quoted)) mistake(l.line, `In quotes, ‹"$${quoted}"› is one single value, so the loop has only one round. For a list, use an array and ‹${elements(quoted)}›.`, "/howto/loop-over-a-list/");
    for (const v of l.values) {
      if (/^\$[@*]$/.test(v.text)) withoutQuotes(v, "argument");
      if (/^\$\{\w+\[[@*]\]\}$/.test(v.text)) withoutQuotes(v, "argument");
      if (/\{-?\w+\.\.\$|\{\$\{?\w+\}?\.\./.test(bare(v.text))) mistake(v.line, "Braces such as ‹{1..$n}› are read before the variable, so they stay as they are. Count with ‹for ((i = 1; i <= n; i++))›.", "/syntax/brace-expansion/");
    }
  }

  // ---- lists of which only the first element is taken
  for (const w of all.words) {
    if (/^\$?\(\(/.test(w.text)) continue;
    const text = filledIn(w.text);
    for (const m of text.matchAll(/\$(?:\{([A-Za-z_]\w*)\}|([A-Za-z_]\w*))(?!\[)/g)) {
      const name = m[1] ?? m[2];
      if (arrays.has(name) && !(values.get(name) ?? []).some((v) => !v.startsWith("(") && v !== "")) mistake(lineAt(w, m.index), `‹${name}› is a list, and ‹$${name}› is only its first element. All of them: ‹${elements(name)}›.`, "/syntax/arrays/");
    }
    for (const m of text.matchAll(/\$([A-Za-z_]\w*)(\[[^\]\s]+\])/g)) if (arrays.has(m[1])) mistake(lineAt(w, m.index), `Without braces, ‹$${m[1]}${m[2]}› is the first element with the text ‹${m[2]}› behind it. Write ‹\${${m[1]}${m[2]}}›.`, "/syntax/arrays/");
  }

  // ---- tests
  const COMPARES = /^(-eq|-ne|-lt|-le|-gt|-ge|-nt|-ot|-ef|==?|!=|=~|<|>|\\<|\\>|&&|\|\||-a|-o)$/;
  for (const t of all.tests) {
    const words = t.words.map((w) => w.text);
    const first = words[0] ?? "";
    // [ "$1"=5 ] and [ -z"$1" ] are one single text.
    const only = words.filter((w) => w !== "!");
    const glued = t.closed && only.length === 1 ? (/[!=]?=~?/.exec(withoutExpansions(bare(only[0])))?.[0] ?? /^-[a-z](?=["$])/.exec(only[0])?.[0]) : undefined;
    if (glued) mistake(t.line, `There must be ${glued.startsWith("-") ? `a space behind ‹${glued}›` : `spaces around the ‹${glued}›`}. Without ${glued.startsWith("-") ? "it" : "them"}, this is one single text, and the test is always true.`, "/syntax/test/");
    if (words.includes("===")) mistake(t.line, "Bash has no ‹===›. To compare two texts, write ‹=›.", "/syntax/compare-strings/");
    if (t.open === "[") {
      if (!t.closed && words.some((w) => /.\]$/.test(w) && !/\[/.test(w))) {
        const w = t.words.find((o) => /.\]$/.test(o.text) && !/\[/.test(o.text))!;
        mistake(w.line, "There must be a space in front of the ‹]›, because it is an argument of ‹[›.", "/errors/missing-bracket/");
        continue;
      }
      if (!t.closed && (words.includes("&&") || words.includes("||"))) mistake(t.line, `‹${words.includes("&&") ? "&&" : "||"}› doesn't work inside of ‹[ ]›. Write ‹[ … ] ${words.includes("&&") ? "&&" : "||"} [ … ]›, or use ‹[[ ]]›.`, "/syntax/test/");
      const redirect = t.words.find((w) => /^[<>]/.test(w.text) && !/^[<>]\(/.test(w.text));
      if (redirect) {
        const [sign, equal] = redirect.text;
        mistake(redirect.line, `In ‹[ ]›, ‹${sign}› is a redirection${sign === ">" ? `: this creates a file${equal === "=" ? " called ‹=›" : ""}` : ""}. For numbers, write ‹-${sign === ">" ? "g" : "l"}${equal === "=" ? "e" : "t"}›, or use ‹(( ))›.`, "/syntax/compare-numbers/");
      }
      for (const w of t.words) {
        if (glued) break;
        const single = words.length === 2 && /^-[nz]$/.test(first) && w === t.words[1] && first === "-n";
        if (single && unquoted(w.text).some((v) => !/^\$(\(\(|[?#$!-]|\{#)/.test(v.text))) mistake(w.line, `Without quotes, ‹[ -n ${w.text} ]› is always true, also when it is empty. Write ‹[ -n "${plain(w.text)}" ]›.`, "/howto/check-if-a-variable-is-set/");
        else withoutQuotes(w, "test");
        if (/[*?]/.test(bare(w.text).replace(/\$[?*]|\$\{[^}]*\}/g, "")) && /^-[a-zA-Z]$/.test(first) && w !== t.words[0]) mistake(w.line, `‹[ ]› takes one name. If ‹${plain(w.text)}› matches several files, the test ends with an error.`, "/syntax/file-tests/");
      }
    }
    if (/^(grep|command|which|diff|cmp|curl|ping|pgrep|id|type)$/.test(first) && words.length > 1 && !COMPARES.test(words[1])) mistake(t.line, `‹${t.open}› compares values, it doesn't run a command. Write ‹if ${first} … ; then›, without the brackets.`, "/syntax/if/");
    if (/^"?\$\?"? (-eq|-ne|-gt|=|==|!=) 0$/.test(words.join(" ")) && /\b(if|elif)\s+\[/.test(lines[t.line - 1])) tip(t.line, "You can put the command itself behind ‹if›: ‹if COMMAND; then›. It asks whether the command succeeded.", "/syntax/if/");
    for (const [i, w] of t.words.entries()) {
      const next = words[i + 1] ?? "";
      if (/^["']~\//.test(w.text)) mistake(w.line, `In quotes, ‹~› isn't your home folder. ${homePath(w.text)}`, "/syntax/quoting/");
      if (/^\\?[<>]$/.test(w.text) && (t.open === "[[" || w.text.startsWith("\\")) && /^-?\d+$/.test(plain(next))) mistake(w.line, `‹${w.text.replace("\\", "")}› compares texts here, so 10 comes before 9. For numbers, write ‹${w.text.endsWith(">") ? "-gt" : "-lt"}›, or use ‹(( ))›.`, "/syntax/compare-numbers/");
      if (t.open === "[[" && w.text === "=~" && /^(["']).*[\^$*+?|()[\].].*\1$/.test(next) && !next.includes("$(") && !/^"\$\{?\w+\}?"$/.test(next)) mistake(w.line, "In quotes, the regular expression is taken as plain text. Leave out the quotes, or put it in a variable: ‹pattern='…'; [[ $x =~ $pattern ]]›.", "/syntax/regex-match/");
      if (t.open === "[[" && /^(==?|!=)$/.test(w.text) && /^(["'])[^"'$]*[*?][^"'$]*\1$/.test(next) && /\w/.test(next)) mistake(w.line, `In quotes, ‹*› and ‹?› are ordinary characters, so only the text ‹${plain(next)}› itself fits. Leave the star outside of the quotes.`, "/syntax/compare-strings/");
      const left = words[i - 1] ?? "";
      if (/^-(eq|ne|lt|le|gt|ge)$/.test(w.text) && t.open === "[" && /^[A-Za-z_]\w*$/.test(left) && values.has(left)) mistake(w.line, `‹${left}› is only a text here, not the value of the variable. Write ‹"$${left}"›.`, "/syntax/compare-numbers/");
      if (/^(-eq|-ne|-lt|-le|-gt|-ge)$/.test(w.text) && /^(["']?)[A-Za-z][^$]*\1$/.test(next) && t.open === "[") mistake(w.line, `‹${w.text}› compares numbers, and ‹${next}› is a text. For texts, write ‹${w.text === "-ne" ? "!=" : "="}›.`, "/syntax/compare-strings/");
    }
  }
  // [ "$x" != a ] || [ "$x" != b ], in one or two pairs of brackets.
  const unequal: Array<{ line: number; left: string; right: string; joined: boolean }> = [];
  for (const t of all.tests) {
    const pieces: string[][] = [[]];
    for (const { text } of t.words) if (text === "||" && t.open === "[[") pieces.push([]);
    else pieces.at(-1)!.push(text);
    pieces.forEach((p, i) => {
      const fits = p.length === 3 && /^(!=|-ne)$/.test(p[1]) && /\$/.test(p[0]);
      // A variable or a pattern can be the same as something else.
      const fixed = fits && !/[$`]/.test(p[2]) && !(t.open === "[[" && /[*?[]/.test(bare(p[2])));
      unequal.push({ line: t.line, left: fixed ? plain(p[0]) : "", right: plain(p[2] ?? ""), joined: i > 0 || t.before === "||" });
    });
  }
  for (const [i, u] of unequal.entries()) {
    const other = unequal[i - 1];
    if (u.joined && u.left && other?.left === u.left && other.right !== u.right) mistake(other.line, `This is always true: ‹${u.left}› can't be both, so one of the two is always different. You probably mean ‹&&›.`, "/syntax/and-or/");
  }
  for (const line of all.elseIfs) tip(line, "‹else if› begins a new ‹if› that needs a ‹fi› of its own. ‹elif› doesn't.", "/syntax/if/");
  if (stopsAtErrors) {
    for (const c of all.calculations) {
      const m = /^\(\(\s*(\w+)(\+\+|--)\s*\)\)$/.exec(c.text);
      if (m && c.after !== "||" && c.after !== "&&" && !["if", "while", "until", "elif", "!"].includes(c.before)) mistake(c.line, `With ‹set -e›, the script ends here when ‹${m[1]}› is 0, because ‹(( ))› then counts as failed. Write ‹${m[1]}=$((${m[1]} ${m[2][0]} 1))›.`, "/guides/strict-mode/");
    }
  }

  // ---- names that are never set, but look like one that is
  const taken = new Set([...values.keys(), ...arrays]);
  if (!othersSet) {
    for (const w of all.words) {
      for (const { name, at } of namesUsed(w.text)) {
        if (taken.has(name) || /^[A-Z_][A-Z0-9_]*$/.test(name)) continue;
        const meant = [...taken].find((other) => looksLike(name, other));
        if (meant) mistake(lineAt(w, at), `‹$${name}› is never set. Do you mean ‹$${meant}›?`, "/syntax/variables/");
      }
    }
  }

  // ---- old spelling
  for (const w of all.words) {
    const at = filledIn(w.text).indexOf("`");
    if (at >= 0) tip(lineAt(w, at), "‹`…`› is the old way to write ‹$(…)›. The new one is easier to read, and can be put inside another one.", "/syntax/command-substitution/");
  }

  // ---- what the command explainer warns about, line by line
  const setBefore = (warning: string) => {
    const name = /^If the variable (\w+) is empty/.exec(warning)?.[1];
    return name !== undefined && (isHarmless(name) || stopsAtUnset);
  };
  let chunk: ExplainedPart[] = [];
  let start = 1;
  let line = 1;
  const flush = () => {
    const text = chunk.map((p) => (/^(The text itself|A comment)/.test(p.note ?? "") ? p.text.replace(/[^\n]/g, "") : p.text)).join("");
    const first = start + (/^\s*/.exec(text)![0].match(/\n/g)?.length ?? 0);
    // In a script, deleting is often what is meant. The other warnings are about how it's done.
    for (const { kind, text: warning } of commandWarnings(text, chunk)) if (!/^Deletes (folders|every file)/.test(warning) && !setBefore(warning)) (kind === "danger" ? danger : mistake)(first, warning, /^The names are split/.test(warning) ? "/howto/loop-over-a-list/" : /^If the variable/.test(warning) ? "/commands/rm/" : undefined);
    chunk = [];
  };
  for (const part of parts) {
    if (chunk.length === 0) start = line;
    chunk.push(part);
    line += part.text.split("\n").length - 1;
    if (!part.note && part.text.includes("\n")) flush();
  }
  flush();

  // Somebody who knows ShellCheck has said that a line is meant as it is.
  const meant = new Set(lines.flatMap((l, i) => (/#\s*shellcheck disable/.test(l) ? [i + 1, i + 2] : [])));
  for (const h of hints.values()) h.lines = h.lines.filter((l) => !meant.has(l));
  return [...hints.values()].filter((h) => h.lines.length > 0).sort((a, b) => a.lines[0] - b.lines[0]);
}
