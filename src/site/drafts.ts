// The scripts a learner wrote, kept in this browser. The machine starts fresh on
// every visit, which would lose them. Of each file the last few versions are
// kept, newest first, so that a new text (an example, a script from a link, a
// letter typed by accident) never takes the only copy of an earlier one.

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

/** The versions of both, without doubles. */
export const mergeVersions = (a: string[], b: string[]): string[] => [...new Set([...a, ...b])].slice(0, KEEP);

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
    this.save([text, ...earlier.filter((t) => t !== text)]);
    this.writing = text;
  }

  /** What is written from now on is another text. */
  close(): void {
    this.writing = undefined;
  }

  /** The learner goes on with this version. */
  resume(text: string): void {
    this.save([text, ...this.versions().filter((t) => t !== text)]);
    this.writing = text;
  }

  private save(versions: string[]): void {
    try {
      this.storage?.setItem(this.key, JSON.stringify(versions.slice(0, KEEP)));
    } catch {
      // Full or blocked storage: the text just isn't there next time.
    }
  }
}
