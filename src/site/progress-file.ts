// Moving progress to another browser: a small JSON file with what's solved,
// opened hints, quiz answers and the scripts the learner wrote. Opening it
// combines both; nothing is lost.
import { DRAFTS, mergeVersions, parseVersions } from "./drafts.ts";
import { parseProgress, STORAGE_KEY, type ProgressData } from "./progress.ts";
import { mergeQuiz, parseQuiz, QUIZ_KEY, type QuizData } from "./quiz-schedule.ts";

type StorageLike = Pick<Storage, "getItem" | "setItem" | "key" | "length">;

const FORMAT = "learnbash-progress";

function scripts(storage: StorageLike): Record<string, string[]> {
  const names = Array.from({ length: storage.length }, (_, i) => storage.key(i) ?? "").filter((key) => key.startsWith(DRAFTS));
  return Object.fromEntries(names.sort().map((key) => [key.slice(DRAFTS.length), parseVersions(storage.getItem(key))]));
}

export function writeExport(storage: StorageLike): string {
  const data = {
    format: FORMAT,
    version: 1,
    saved: new Date().toISOString(),
    progress: parseProgress(storage.getItem(STORAGE_KEY)),
    quiz: parseQuiz(storage.getItem(QUIZ_KEY)),
    scripts: scripts(storage),
  };
  return JSON.stringify(data, null, 1);
}

/** The first time something was solved counts, and the most hints opened. */
export function mergeProgress(a: ProgressData, b: ProgressData): ProgressData {
  const solved = { ...a.solved };
  for (const [id, when] of Object.entries(b.solved)) if (!(id in solved) || when < solved[id]) solved[id] = when;
  const hints = { ...a.hints };
  for (const [id, n] of Object.entries(b.hints)) hints[id] = Math.max(hints[id] ?? 0, n);
  return { solved, hints };
}

/**
 * Combines the file with what this browser has. Throws a message for the learner.
 * `scriptsLeftOut`: files whose versions didn't fit into the browser's storage.
 */
export function readExport(storage: StorageLike, text: string): { solved: number; scriptsLeftOut: number } {
  let data: { format?: unknown; progress?: unknown; quiz?: unknown; scripts?: unknown };
  try {
    data = JSON.parse(text);
  } catch {
    throw new Error("That isn't a progress file from learnbash.dev.");
  }
  if (typeof data !== "object" || data === null || data.format !== FORMAT) throw new Error("That isn't a progress file from learnbash.dev.");
  const progress = parseProgress(JSON.stringify(data.progress ?? null));
  const quiz: QuizData = parseQuiz(JSON.stringify(data.quiz ?? null));
  try {
    storage.setItem(STORAGE_KEY, JSON.stringify(mergeProgress(parseProgress(storage.getItem(STORAGE_KEY)), progress)));
    storage.setItem(QUIZ_KEY, JSON.stringify(mergeQuiz(parseQuiz(storage.getItem(QUIZ_KEY)), quiz)));
  } catch {
    throw new Error("This browser doesn't let the page save anything, so the file can't be opened here.");
  }
  let scriptsLeftOut = 0;
  for (const [name, versions] of Object.entries(data.scripts ?? {})) {
    const theirs = parseVersions(JSON.stringify(versions));
    // "exercise:file", as src/site/file-editor.ts names them
    if (theirs.length === 0 || !/^[\w-]+:[\w./-]+$/.test(name)) continue;
    try {
      storage.setItem(DRAFTS + name, JSON.stringify(mergeVersions(parseVersions(storage.getItem(DRAFTS + name)), theirs)));
    } catch {
      scriptsLeftOut++; // full
    }
  }
  return { solved: Object.keys(progress.solved).length, scriptsLeftOut };
}
