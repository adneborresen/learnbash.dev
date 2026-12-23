// The learner's progress, kept in the browser (localStorage). There are no
// accounts: progress lives on this device only. If storage is unavailable
// (private mode, blocked site data) everything still works for this visit.

export interface ProgressData {
  /** Challenge id → when it was first solved (ISO date). */
  solved: Record<string, string>;
  /** Challenge id → how many hints the learner has opened. */
  hints: Record<string, number>;
}

export const STORAGE_KEY = "learnbash:progress:v1";

type StorageLike = Pick<Storage, "getItem" | "setItem">;

function defaultStorage(): StorageLike | undefined {
  try {
    return window.localStorage;
  } catch {
    return undefined;
  }
}

function isRecordOf<T>(value: unknown, check: (v: unknown) => v is T): value is Record<string, T> {
  return typeof value === "object" && value !== null && !Array.isArray(value) && Object.values(value).every(check);
}

const isString = (v: unknown): v is string => typeof v === "string";
const isCount = (v: unknown): v is number => Number.isInteger(v) && (v as number) >= 0;

/** Reads saved progress; anything that doesn't look right is left out. */
export function parseProgress(raw: string | null): ProgressData {
  const empty: ProgressData = { solved: {}, hints: {} };
  if (!raw) return empty;
  try {
    const data = (JSON.parse(raw) ?? {}) as Partial<ProgressData>;
    return {
      solved: isRecordOf(data.solved, isString) ? data.solved : {},
      hints: isRecordOf(data.hints, isCount) ? data.hints : {},
    };
  } catch {
    return empty;
  }
}

export class ProgressStore {
  private storage?: StorageLike;
  private data: ProgressData = parseProgress(null);
  /** Something couldn't be saved: only this page has it. */
  private unsaved = false;

  constructor(storage: StorageLike | undefined = defaultStorage()) {
    this.storage = storage;
    this.reload();
  }

  /**
   * Reads what is saved now. Other tabs save progress too, and the browser can
   * bring a page back from memory hours later, so this comes before every
   * change: otherwise an old copy would overwrite what was solved since.
   */
  reload(): void {
    if (!this.storage || this.unsaved) return;
    try {
      this.data = parseProgress(this.storage.getItem(STORAGE_KEY));
    } catch {
      // Unreadable storage: go on with what this page knows.
    }
  }

  isSolved(id: string): boolean {
    return id in this.data.solved;
  }

  solvedCount(ids: string[]): number {
    return ids.filter((id) => this.isSolved(id)).length;
  }

  /** When the last of these was solved. */
  lastSolved(ids: string[]): Date {
    const dates = ids.map((id) => Date.parse(this.data.solved[id])).filter(Number.isFinite);
    return dates.length > 0 ? new Date(Math.max(...dates)) : new Date();
  }

  markSolved(id: string, when = new Date()): void {
    this.reload();
    if (this.isSolved(id)) return;
    this.data.solved[id] = when.toISOString();
    this.save();
  }

  hintsShown(id: string): number {
    return this.data.hints[id] ?? 0;
  }

  setHintsShown(id: string, count: number): void {
    this.reload();
    if (count <= this.hintsShown(id)) return;
    this.data.hints[id] = count;
    this.save();
  }

  private save(): void {
    try {
      this.storage?.setItem(STORAGE_KEY, JSON.stringify(this.data));
      this.unsaved = false;
    } catch {
      this.unsaved = true;
      // Full or blocked storage: keep progress in memory for this visit.
    }
  }
}
