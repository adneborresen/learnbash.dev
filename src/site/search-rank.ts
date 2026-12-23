// Finds pages for what someone types. Works on a small list with every page
// of the site (scripts/vite-plugin-search.ts), so it needs no server.

import { EXPLAIN_URL } from "./routes.ts";

export type SearchKind = "Command" | "Bash syntax" | "Error message" | "Guide" | "How do I …?" | "Course" | "Practice" | "Word" | "Page" | "Explain";

export interface SearchEntry {
  title: string;
  url: string;
  kind: SearchKind;
  text: string;
  /** Other words people may search for. */
  words: string;
  /** The options of a command. */
  options?: string;
}

/** Reference pages answer a question directly; exercises come after them. */
const KIND_BONUS: Record<SearchKind, number> = {
  Command: 5, "Bash syntax": 5, "Error message": 4, Guide: 4, "How do I …?": 5, Page: 3, Word: 3, Explain: 0, Course: 1, Practice: 0,
};

const isWordChar = (ch: string | undefined) => ch !== undefined && /[a-z0-9]/.test(ch);

/** How well one word fits a text: 0 (not at all) to 1 (a whole word at the start). */
function fit(text: string, word: string): number {
  let best = 0;
  for (let i = text.indexOf(word); i >= 0; i = text.indexOf(word, i + 1)) {
    // A sign isn't part of a longer one either: | is not in ||.
    const first = word[0];
    const last = word[word.length - 1];
    const starts = isWordChar(first) ? !isWordChar(text[i - 1]) : text[i - 1] !== first;
    const ends = isWordChar(last) ? !isWordChar(text[i + word.length]) : text[i + word.length] !== last;
    best = Math.max(best, starts && ends ? (i === 0 ? 1 : 0.9) : starts ? 0.6 : word.length > 2 ? 0.25 : 0);
  }
  return best;
}

/** Common words that say nothing about the topic. */
const NOISE = new Set(["a", "mean", "means", "meaning", "an", "the", "to", "of", "in", "on", "how", "do", "does", "i", "is", "what", "what's", "whats", "bash", "linux", "command", "and", "with", "my", "me"]);

/** The page of the command in a pasted command line, such as "sudo ls -la /srv". */
function commandOf(entries: SearchEntry[], query: string): SearchEntry | undefined {
  const line = query.replace(/^\s*\$\s+/, "").trim(); // the prompt, copied along
  const name = /^(?:sudo\s+)?([a-z0-9_-]+)(?=\s.*(?:\s-|[|><$;&*~/="'.@])|\s+-)/.exec(line)?.[1];
  return name ? entries.find((e) => e.kind === "Command" && e.title === name) : undefined;
}

/** Without the marks, and without the space that a name leaves behind. */
const message = (text: string) => text.toLowerCase().replace(/[`‘’'"]/g, "").replace(/\s+/g, " ").replace(/ (?=[:.])/g, "").trim();

/**
 * The page about a pasted error message, such as "bash: gti: command not
 * found": the one whose title is in it, or else one of its keywords, which
 * have the words of other systems. Names in quotes differ every time.
 */
function errorOf(entries: SearchEntry[], query: string): SearchEntry | undefined {
  if (!query.includes(": ")) return undefined;
  const lines = [message(query), message(query.replace(/`[^`']*'|‘[^’]*’|'[^']*'(?=\W|$)|"[^"]*"/g, " "))];
  const longest = (phrases: (e: SearchEntry) => string[], length = 0) => {
    let best: SearchEntry | undefined;
    for (const e of entries) {
      if (e.kind !== "Error message") continue;
      for (const phrase of phrases(e)) if (phrase.length > length && lines.some((l) => l.includes(phrase))) [best, length] = [e, phrase.length];
    }
    return best;
  };
  const title = longest((e) => [message(e.title.replace(/^\w+: /, ""))]);
  // A keyword of another page can say more: "cannot change locale" in a message that ends with "No such file or
  // directory", the reason that many programs add. Anywhere else, only if it's clearly longer than the title.
  // Several words: "126" or "date" alone would be found everywhere.
  const words = (e: SearchEntry) => e.words.split(" · ").map(message).filter((k) => /\S \S/.test(k) && k.length >= 10);
  const said = title ? message(title.title.replace(/^\w+: /, "")) : "";
  const reason = /^(no such file or directory|permission denied|operation not permitted)$/.test(said);
  return longest(words, reason ? 15 : said.length + 2) ?? title;
}

/** "folder?" is the word folder and "$PATH" is path, but $? and || stay what they are. */
const wordsOf = (text: string): string[] =>
  text
    .toLowerCase()
    .split(/\s+/)
    .map((w) => (/[a-z]/.test(w) ? w.replace(/^[$?.,:;!"'`“”‘’()]+|[?.,:;!"'`“”‘’()]+$/g, "") : w.replace(/^(\$[({])[)}]$/, "$1")))
    .filter(Boolean);

export function searchPages(entries: SearchEntry[], query: string, limit = 12): SearchEntry[] {
  const command = commandOf(entries, query);
  const found = rankPages(entries, query, limit);
  const error = errorOf(entries, query);
  if (error) return [error, ...found.filter((e) => e !== error)].slice(0, limit);
  if (!command) return found;
  const line = query.trim();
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
  const strict = rankBy(entries, all, words, words.length > 2 ? 1 : 0);
  const found = strict.length > 0 ? strict : rankBy(entries, all, words, Math.floor(words.length / 2));
  return found.slice(0, limit);
}

function rankBy(entries: SearchEntry[], all: string[], words: string[], mayMiss: number): SearchEntry[] {
  const phrase = all.join(" ");
  const core = words.join(" ");
  const found: Array<{ entry: SearchEntry; score: number }> = [];
  for (const entry of entries) {
    const title = entry.title.toLowerCase();
    const extra = entry.words.toLowerCase();
    const text = entry.text.toLowerCase();
    let score = 0;
    let missing = 0;
    const rate = (word: string) => Math.max(fit(title, word) * 40, fit(extra, word) * 22, fit(text, word) * 10, fit(entry.options ?? "", word) * 8);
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
    else if (all.length > 1 && extra.split(" · ").some((k) => k === phrase || k === core)) score += 55;
    else if (all.length > 1 && [phrase, core].some((p) => p.includes(" ") && (title.includes(p) || extra.includes(p)))) score += 30;
    found.push({ entry, score: score + KIND_BONUS[entry.kind] - missing * 10 });
  }
  found.sort((a, b) => b.score - a.score || a.entry.title.localeCompare(b.entry.title, "en"));
  return found.map((f) => f.entry);
}
