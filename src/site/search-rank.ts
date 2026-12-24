// Finds pages for what someone types. Works on a small list with every page
// of the site (scripts/vite-plugin-search.ts), so it needs no server.

import { EXPLAIN_URL, SYMBOLS_URL } from "./routes.ts";
import { syntaxOf } from "./search-syntax.ts";

const PACKAGES_URL = "/guides/package-managers/";

export type SearchKind = "Command" | "Bash syntax" | "Error message" | "Guide" | "How do I …?" | "Course" | "Practice" | "Word" | "Page" | "Explain" | "Other command";

export interface SearchEntry {
  title: string;
  url: string;
  kind: SearchKind;
  text: string;
  /** Other words people may search for. */
  words: string;
  /** Its headings, and the mistakes and messages that it explains. */
  inside?: string;
  /** The options of a command. */
  options?: string;
}

/** Reference pages answer a question directly; exercises come after them. */
const KIND_BONUS: Record<SearchKind, number> = {
  Command: 5, "Bash syntax": 5, "Error message": 4, Guide: 4, "How do I …?": 5, Page: 3, Word: 3, Explain: 0, Course: 1, Practice: 0, "Other command": 0,
};

/** Signs that make up longer ones, such as =~ and 2>&1. */
const isSign = (ch: string | undefined) => ch !== undefined && "|&<>=!~".includes(ch);
const isWordChar = (ch: string | undefined) => ch !== undefined && /[a-z0-9]/.test(ch);

/** How well one word fits a text: 0 (not at all) to 1 (a whole word at the start). */
function fit(text: string, word: string): number {
  if (!word) return 0;
  let best = 0;
  for (let i = text.indexOf(word); i >= 0; i = text.indexOf(word, i + 1)) {
    // A sign isn't part of a longer one either: | is not in ||, and ~ not in =~.
    const first = word[0];
    const last = word[word.length - 1];
    const starts = isWordChar(first) ? !isWordChar(text[i - 1]) : text[i - 1] !== first && !(isSign(first) && isSign(text[i - 1]));
    const ends = isWordChar(last) ? !isWordChar(text[i + word.length]) : text[i + word.length] !== last && !(isSign(last) && isSign(text[i + word.length]));
    best = Math.max(best, starts && ends ? (i === 0 ? 1 : 0.9) : starts ? 0.6 : word.length > 2 ? 0.25 : 0);
  }
  return best;
}

/** Common words that say nothing about the topic. */
const NOISE = new Set(["check", "get", "a", "mean", "means", "meaning", "an", "the", "to", "of", "in", "on", "how", "do", "does", "i", "is", "what", "whats", "bash", "linux", "command", "and", "with", "my", "me"]);

/** The page of the command in a pasted command line, such as "sudo ls -la /srv". */
function commandOf(entries: SearchEntry[], query: string): SearchEntry | undefined {
  const line = query.replace(/^\s*\$\s+/, "").trim(); // the prompt, copied along
  const name = /^(?:sudo\s+)?([a-z0-9_-]+)(?=\s.*(?:\s-|[|><$;&*~/="'.@])|\s+-)/.exec(line.replace(/(?<=[a-z])'(?=[a-z])/g, ""))?.[1]; // "script doesn't stop" is a question
  return name ? entries.find((e) => (e.kind === "Command" || e.kind === "Other command") && e.title === name) : undefined;
}

/** Commands whose names are words that people also use in questions: "find large files", "time a script". */
const EVERYDAY = new Set("alias at column command compare complete cut date declare file find fold free group groups head help history hostname id install job jobs join kill last less let link locate logger look make mount move open paste patch port print read rename script service set shift shutdown sleep sort source split state strings tail tee test time timeout top touch trap tree true type unset wait watch which who yes".split(" "));

/** Adds the page of the command to "ps aux", "sleep 5" or "awk sum", if the search for all the words has missed it. */
function withCommand(entries: SearchEntry[], query: string, found: SearchEntry[]): SearchEntry[] {
  const [, name, rest] = /^\s*(?:\$\s+)?(?:sudo\s+)?([a-z][a-z0-9-]*)\s+(\S.*)$/.exec(query) ?? [];
  const number = /^\d+[smhd]?$/.test(rest ?? "");
  const page = name && (number || !EVERYDAY.has(name)) && entries.find((e) => e.kind === "Command" && e.title === name);
  if (!page || found[0] === page) return found;
  const others = found.filter((e) => e !== page);
  // A command line has it first; with other words, such as "awk tutorial", there may be something better.
  const line = number || /[+/=:~*]/.test(rest) || (/^(git|cd|ps)$/.test(name) && /^\S+$/.test(rest));
  return line ? [page, ...others] : [...others.slice(0, 1), page, ...others.slice(1)];
}

/** Without the marks, and without what a name leaves behind: "env: 'python': No such file" becomes "env: no such file". */
const message = (text: string) => text.toLowerCase().replace(/[`‘’'"]/g, "").replace(/\s+/g, " ").replace(/ (?=[:.])/g, "").replace(/:(?:\s*:)+/g, ":").trim();

const withoutNames = (text: string) => text.replace(/`[^`']*'|‘[^’]*’|'[^']*'(?=\W|$)|"[^"]*"/g, " ");

/** Reasons that so many programs and mistakes have in common that the words before them say more. One word alone, such as "Killed", says little too. */
const COMMON = /^(no such file or directory|permission denied|operation not permitted|\S+)$/;

/**
 * The page about a pasted error message, such as "bash: gti: command not
 * found": the one whose title is in it, or else one of its keywords, which
 * have the words of other systems. Names in quotes differ every time.
 */
function errorOf(entries: SearchEntry[], query: string): SearchEntry | undefined {
  const lines = [message(query), message(withoutNames(query))];
  const place = (phrase: string) => Math.max(...lines.map((l) => l.indexOf(phrase)));
  const errors = entries.filter((e) => e.kind === "Error message");
  // Without the last ")": "Permission denied (publickey,password)" is meant as well.
  const titleOf = (e: SearchEntry) => message(e.title.replace(/^(\w+|\[): /, "")).replace(/\)$/, "");
  // Several words: "126" or "date" alone would be found everywhere.
  const keywords = (e: SearchEntry) => e.words.split(" · ").map(message).filter((k) => /\S \S/.test(k) && k.length >= 10);
  const longest = (phrases: (e: SearchEntry) => string[], pages = errors): { page: SearchEntry; phrase: string } | undefined => {
    let best: { page: SearchEntry; phrase: string } | undefined;
    for (const page of pages) for (const phrase of phrases(page)) if (phrase.length > (best?.phrase.length ?? 0) && place(phrase) >= 0) best = { page, phrase };
    return best;
  };
  const title = longest((e) => [titleOf(e)].filter((t) => !COMMON.test(t))) ?? longest((e) => [titleOf(e)]);
  const pasted = query.includes(": ");
  const said = title?.phrase ?? "";
  // A keyword of another page can say more than the title: if it contains it ("systemctl: command not found"), or if it
  // stands before a common reason, as "cannot change locale" does in a message that ends with "No such file or directory".
  const more = title
    ? longest((e) => keywords(e).filter((k) => k.length > said.length && k.includes(said) || (COMMON.test(said) && k.length >= 15 && place(k) < place(said))))
    : pasted ? longest(keywords) : undefined;
  // On equal terms, the page with the title.
  const own = title && longest(keywords, [title.page]);
  const best = more && more.phrase.length > (own?.phrase.length ?? 0) ? more : title;
  // Every other page can explain a message as well, among its mistakes: "tar: file changed as we read it".
  if (pasted) {
    const program = /^(?:\S*sh: (?:line )?(?:\d+: )?)?([\w-]+): /.exec(lines[0])?.[1];
    const parts = (text: string) => text.split(" · ").flatMap((k) => withoutNames(k).split("…")).map((k) => message(k).replace(/^[^a-z0-9]+|[^a-z0-9)]+$/g, "")).filter((k) => !COMMON.test(k) && !"no such file or directory".includes(k) && (/\S \S+ \S/.test(k) ? k.length >= 12 : /\S \S/.test(k) && k.length >= 16));
    const others = entries.filter((e) => !/^(Error message|Course|Practice|Other command)$/.test(e.kind));
    const length = Math.max(best?.phrase.length ?? 0, own?.phrase.length ?? 0);
    let elsewhere: { page: SearchEntry; points: number } | undefined;
    for (const page of others) {
      for (const [text, bonus] of [[page.words, 3], [page.inside ?? "", 0]] as const) {
        for (const phrase of parts(text)) {
          // The page of the program that complains knows best, and a page with an error as its title better than one that mentions it.
          const points = phrase.length + bonus + (page.kind === "Command" && page.title === program ? 8 : 0);
          if (place(phrase) >= 0 && points > (elsewhere?.points ?? 0) && (!best || (bonus > 0 && points > length + (COMMON.test(best.phrase) ? 3 : 12)))) elsewhere = { page, points };
        }
      }
    }
    if (elsewhere) return elsewhere.page;
  }
  if (!title || !best) return best?.page;
  // Words that aren't clearly a message have to be all about the page: "docker permission denied" isn't "permission denied".
  return pasted || best.phrase.length >= lines[0].length * 0.8 ? best.page : undefined;
}

/** People type "lets encrypt" as often as "let's encrypt". */
const small = (text: string) => text.toLowerCase().replace(/(?<=[a-z])['’](?=[a-z])/g, "");

/** Only the commas and question marks around a word. */
const bare = (w: string) => (/[a-z]/i.test(w) ? w.replace(/^[$?.,:;!"'`“”‘’()]+|[?.,:;!"'`“”‘’()]+$/g, "") : w.replace(/^(\$[({])[)}]$/, "$1"));

/** "folder?" is the word folder and "$PATH" is path, but $? and || stay what they are. */
const wordsOf = (text: string): string[] =>
  small(text)
    .split(/\s+/)
    .map(bare)
    .filter(Boolean);

/** Whether two words differ by one letter: missing, added, another one (but not the first: "sound" isn't "found"), or swapped with its neighbour. */
function almost(a: string, b: string): boolean {
  if (Math.abs(a.length - b.length) > 1) return false;
  let i = 0;
  while (i < a.length && a[i] === b[i]) i++;
  const rest = (x: string, n: number) => x.slice(i + n);
  return (i > 0 && rest(a, 1) === rest(b, 1)) || rest(a, 1) === rest(b, 0) || rest(a, 0) === rest(b, 1) || (a[i] === b[i + 1] && a[i + 1] === b[i] && rest(a, 2) === rest(b, 2));
}

/** All words of the site, with how much they count: more in titles. */
const vocabularies = new WeakMap<SearchEntry[], { text: string; words: Map<string, number>; pages: SearchEntry[]; others: Map<string, SearchEntry> }>();
function vocabulary(entries: SearchEntry[]) {
  let known = vocabularies.get(entries);
  if (!known) {
    const words = new Map<string, number>();
    const pages = entries.filter((e) => e.kind !== "Other command");
    const others = new Map(entries.filter((e) => e.kind === "Other command").map((e) => [e.title, e]));
    const add = (text: string, weight: number) => {
      for (const w of small(text).match(/[a-z]{4,}/g) ?? []) words.set(w, (words.get(w) ?? 0) + weight);
    };
    for (const e of pages) {
      add(e.title, 5);
      add(e.words, 2);
      add(e.text, 1);
      add(e.inside ?? "", 1);
    }
    known = { pages, others, text: small(pages.map((e) => `${e.title}\n${e.words}\n${e.text}\n${e.inside ?? ""}\n${e.options ?? ""}`).join("\n")), words };
    vocabularies.set(entries, known);
  }
  return known;
}

/** The query with its typing mistakes corrected ("chmd" is chmod), if there is a word that isn't on any page and nearly one that is. */
export function respell(entries: SearchEntry[], query: string): string | undefined {
  if (query.includes(": ")) return undefined; // a message
  const { text, words, others } = vocabulary(entries);
  let changed = false;
  const corrected = query.toLowerCase().split(/\s+/).map(bare).filter(Boolean).map((written) => {
    const word = small(written);
    if (!/^[a-z]{4,}$/.test(word) || text.includes(word) || others.has(word)) return written;
    // "directorys" is found as directory.
    if (word.endsWith("s") && text.includes(word.slice(0, -1))) return written;
    const near = [...words].filter(([w]) => almost(word, w)).sort((a, b) => b[1] - a[1])[0];
    if (!near) return written;
    changed = true;
    return near[0];
  });
  return changed ? corrected.join(" ") : undefined;
}

/** The words that searchPages() looks for in place of misspelled ones; undefined if it takes the query as it is. */
export const correctedQuery = (entries: SearchEntry[], query: string): string | undefined =>
  // A command line is meant as it stands.
  syntaxOf(query) || commandOf(entries, query) ? undefined : respell(entries, query);

export function searchPages(entries: SearchEntry[], query: string, limit = 12): SearchEntry[] {
  const syntax = syntaxOf(query);
  const about = syntax && entries.find((e) => e.url === syntax);
  if (about) return [about, ...rankPages(entries, query, limit).filter((e) => e !== about)].slice(0, limit);
  const command = commandOf(entries, query);
  const found = rankPages(entries, correctedQuery(entries, query) ?? query, limit);
  const error = errorOf(entries, query);
  if (error) return [error, ...found.filter((e) => e !== error)].slice(0, limit);
  const line = query.trim();
  // A sign alone, such as ~ or [, has several meanings: the page with all of them comes right after the one about it.
  const symbols = /^[^\p{L}\p{N}\s]{1,3}$/u.test(line) && entries.find((e) => e.url === SYMBOLS_URL);
  if (symbols) {
    const others = found.filter((e) => e !== symbols);
    const first = /^(Bash syntax|Command)$/.test(others[0]?.kind ?? "") ? 1 : 0;
    return [...others.slice(0, first), symbols, ...others.slice(first)].slice(0, limit);
  }
  if (!command) {
    // "install vim" doesn't ask for the command install, which copies files.
    const manager = /^(?:sudo\s+)?(\S+) install( [\w.+-]+)?$/.exec(line)?.[1];
    const known = manager && entries.find((e) => e.kind === "Command" && e.title === manager.replace("apt-get", "apt"));
    if (known) return [known, ...entries.filter((e) => e.url === PACKAGES_URL && e.kind === "Guide"), ...found.filter((e) => e !== known && e.url !== PACKAGES_URL)].slice(0, limit);
    const thing = /\binstall (?!command$)(\w+)$/i.exec(line)?.[1].toLowerCase();
    const best = found[0];
    const answers = best && !best.url.startsWith(`${EXPLAIN_URL}#`) && (best.kind === "Other command" || /^(Guide|How do I …\?)$/.test(best.kind) || (thing && thing !== "linux" && fit(small(best.words), thing) >= 0.9));
    if (thing && !answers) {
      const url = thing === "linux" ? "/guides/install-linux/" : PACKAGES_URL;
      return [...entries.filter((e) => e.url === url && e.kind === "Guide"), ...found.filter((e) => e.url !== url)].slice(0, limit);
    }
    return withCommand(entries, query, found).slice(0, limit);
  }
  const explain: SearchEntry = { title: line, url: `${EXPLAIN_URL}#${encodeURIComponent(line)}`, kind: "Explain", text: "See what each part of this command line does.", words: "" };
  return [command, explain, ...found.filter((e) => e !== command)].slice(0, limit);
}

function rankPages(entries: SearchEntry[], query: string, limit: number): SearchEntry[] {
  const all = wordsOf(query);
  const meaningful = all.filter((w) => !NOISE.has(w));
  const words = meaningful.length > 0 ? meaningful : all;
  if (words.length === 0) return [];
  // Every word must be found; in a longer question one may be missing. If
  // that finds nothing, the pages with at least half of the words are better than none.
  const { pages, others } = vocabulary(entries);
  const strict = rankBy(pages, all, words, words.length > 2 ? 1 : 0);
  const found = strict.length > 0 ? strict : rankBy(pages, all, words, Math.floor(words.length / 2));
  // No page about "bluetooth", but a command that is explained in one line.
  if (found.length === 0) found.push(...[...others.values()].filter((e) => words.every((w) => fit(small(`${e.title} ${e.text}`), w) >= 0.6)));
  // "lsusb", "install lsusb": a command without a page of its own, but with an explanation. If a page is about this word, it comes first.
  for (const word of words) {
    const other = words.length <= 3 && (words.length === 1 || !EVERYDAY.has(word)) && others.get(word);
    if (!other || (words.length > 1 && strict.length > 0)) continue;
    const about = found[0] && !/^(Course|Practice)$/.test(found[0].kind) && fit(`${small(found[0].title)} · ${small(found[0].words)}`, word) >= 0.9;
    if (!about) found.unshift(other);
    else if (found[0].url !== other.url) found.splice(1, 0, other);
  }
  // Several commands can lead to the same page. (Words of the glossary share an address, too, but each has its own meaning.)
  return found.filter((e, i) => e.kind === "Word" || found.findIndex((o) => o.url === e.url) === i).slice(0, limit);
}

/** The heading or mistake on this page that has the most words of the question, if they are more than half: scattered over a page, words say little. */
function bestHeading(entry: SearchEntry, words: string[]): string {
  if (!entry.inside || !words.some((w) => /[\p{L}\p{N}]/u.test(w))) return "";
  let best = "";
  let most = Math.max(1, Math.floor(words.length / 2));
  for (const heading of small(entry.inside).split(" · ")) {
    const has = words.filter((w) => fit(heading, w) >= 0.6).length;
    if (has > most || (words.length === 1 && has === 1 && !best && fit(heading, words[0]) >= 0.9)) [best, most] = [heading, has];
  }
  return best;
}

function rankBy(entries: SearchEntry[], all: string[], words: string[], mayMiss: number): SearchEntry[] {
  const phrase = all.join(" ");
  const core = words.join(" ");
  // "bash starts with" is the keyword "starts with", though "with" alone says nothing.
  const plain = all.filter((w) => w !== "bash" && w !== "linux").join(" ");
  // "how to check my linux version" is the keyword "linux version", and "how to check my ip" is "my ip".
  const asked = phrase.replace(/ check$/, "").replace(/^bash (?=check|get|how)/, "").replace(/^(?:(?:how|do|does|i|can|to|you|check|get|the|a|an|if|whether|what|is|are) )+/, "");
  const forms = [phrase, core, plain, asked, asked.replace(/^my /, "")];
  // Who writes more than the word itself, such as "check root" or "bash array", doesn't ask what it means.
  const wantsToDo = all.length > 1 && !/\b(what|whats|mean|means|meaning|definition)\b/.test(phrase);
  const found: Array<{ entry: SearchEntry; score: number }> = [];
  for (const entry of entries) {
    const title = small(entry.title);
    const extra = small(entry.words);
    const text = small(entry.text);
    const heading = bestHeading(entry, words);
    let score = 0;
    let missing = 0;
    const rate = (word: string) => Math.max(fit(title, word) * 40, fit(extra, word) * 22, fit(text, word) * 10, fit(heading, word) * 7, fit(entry.options ?? "", word) * 8);
    for (const word of words) {
      // "jobs" also finds "job".
      const s = rate(word) || (/^[a-z]{3,}[a-rt-z]s$/.test(word) ? rate(word.slice(0, -1)) * 0.8 : 0);
      if (s === 0) missing++;
      score += s;
    }
    if (missing > mayMiss) continue;
    score /= words.length;
    const name = wordsOf(title).join(" ");
    if (name === phrase || name === core) score += 60;
    // "delete a folder" also finds the keyword "delete folder", best as a keyword of its own.
    else if (all.length > 1 && extra.split(" · ").some((k) => forms.includes(k))) score += 55;
    else if (all.length === 1 && /[a-z]/.test(phrase) && extra.split(" · ").includes(phrase)) score += 20;
    else if (all.length > 1 && forms.some((p) => p.includes(" ") && (title.includes(p) || extra.includes(p)))) score += 30;
    // A heading that is the question.
    else if (all.length > 1 && forms.some((p) => p.includes(" ") && heading.includes(p))) score += 8;
    found.push({ entry, score: score + KIND_BONUS[entry.kind] - missing * 10 - (wantsToDo && entry.kind === "Word" ? 40 : 0) });
  }
  found.sort((a, b) => b.score - a.score || a.entry.title.localeCompare(b.entry.title, "en"));
  return found.map((f) => f.entry);
}
