// The scripts a learner wrote, kept in this browser. The machine starts fresh on
// every visit, which would lose them. Of each file the last few versions are
// kept, newest first, so that a new text (an example, a script from a link, a
// letter typed by accident) never takes the only copy of an earlier one.
// Opening a progress file (src/site/progress-file.ts) adds all of its versions.

export const DRAFTS = "learnbash:draft:v1:";
const KEEP = 5;

type StorageLike = Pick<Storage, "getItem" | "setItem">;

export function parseVersions(raw: string | null): string[] {
  try {
    const list = JSON.parse(raw ?? "[]") as unknown;
    return Array.isArray(list) ? list.filter((t): t is string => typeof t === "string" && t.trim() !== "") : [];
  } catch {
    return [];
  }
}

/** All versions of both, without doubles. They have no dates: the newest of each come first, beginning with `a`. */
export function mergeVersions(a: string[], b: string[]): string[] {
  const inTurn = Array.from({ length: Math.max(a.length, b.length) }, (_, i) => [a[i], b[i]]).flat();
  return [...new Set(inTurn.filter((text) => text !== undefined))];
}

export class Drafts {
  private key: string;
  private storage?: StorageLike;
  /** The version that is being written now: a change replaces it. */
  private writing?: string;

  constructor(name: string, storage: StorageLike | undefined) {
    this.key = DRAFTS + name;
    this.storage = storage;
  }

  versions(): string[] {
    try {
      return parseVersions(this.storage?.getItem(this.key) ?? null);
    } catch {
      return []; // blocked storage
    }
  }

  /** Saves the text the learner is writing. */
  record(text: string): void {
    // Emptied to write something else: what was there stays a version of its own.
    if (text.trim() === "") return this.close();
    const all = this.versions();
    const earlier = this.writing !== undefined && all[0] === this.writing ? all.slice(1) : all;
    this.save([text, ...earlier.filter((t) => t !== text)], all.length);
    this.writing = text;
  }

  /** What is written from now on is another text. */
  close(): void {
    this.writing = undefined;
  }

  /** The learner goes on with this version. */
  resume(text: string): void {
    const all = this.versions();
    this.save([text, ...all.filter((t) => t !== text)], all.length);
    this.writing = text;
  }

  /** `before`: how many there were. More than usual came with a progress file, and don't go all at once. */
  private save(versions: string[], before: number): void {
    try {
      this.storage?.setItem(this.key, JSON.stringify(versions.slice(0, Math.max(KEEP, before))));
    } catch {
      // Full or blocked storage: the text just isn't there next time.
    }
  }
}
