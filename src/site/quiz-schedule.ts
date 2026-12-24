// Which quiz question comes next. Spaced repetition: a question answered
// right moves up a box and comes back later and later; a missed one comes
// back within a few questions and starts again.

export const QUIZ_KEY = "learnbash:quiz:v1";

export interface Card {
  /** 0 = missed last time; higher boxes come back later. */
  box: number;
  /** When it's due again (ISO date and time). */
  due: string;
}
export type QuizData = Record<string, Card>;

const DAY = 24 * 60 * 60 * 1000;
/** Days until a question in each box comes back. */
const INTERVALS = [0, 1, 3, 7, 16, 35, 90];

export function parseQuiz(raw: string | null): QuizData {
  try {
    const data = JSON.parse(raw ?? "null") as unknown;
    if (typeof data !== "object" || data === null || Array.isArray(data)) return {};
    return Object.fromEntries(
      Object.entries(data as Record<string, Partial<Card> | null>).filter(
        (e): e is [string, Card] => Number.isInteger(e[1]?.box) && e[1]!.box! >= 0 && Number.isFinite(Date.parse(e[1]!.due ?? "")),
      ),
    );
  } catch {
    return {};
  }
}

export function answered(data: QuizData, id: string, right: boolean, now = new Date()): QuizData {
  const box = right ? Math.min((data[id]?.box ?? 0) + 1, INTERVALS.length - 1) : 0;
  return { ...data, [id]: { box, due: new Date(now.getTime() + INTERVALS[box] * DAY).toISOString() } };
}

/** When a question was answered last: its box says how long ago that is, counted from the day it's due. */
const answeredAt = (card: Card): number => Date.parse(card.due) - INTERVALS[Math.min(card.box, INTERVALS.length - 1)] * DAY;

/** Of two browsers' answers, the more recent one counts. */
export function mergeQuiz(a: QuizData, b: QuizData): QuizData {
  const merged = { ...a };
  for (const [id, card] of Object.entries(b)) if (!merged[id] || answeredAt(card) > answeredAt(merged[id])) merged[id] = card;
  return merged;
}

/**
 * The next question: one that's due (longest overdue first), else a new one
 * in the given order. Nothing from `recent` (the last few asked), unless
 * there is nothing else. Undefined: everything is known for now.
 */
export function nextQuestion(ids: string[], data: QuizData, recent: string[], now = new Date()): string | undefined {
  const due = ids.filter((id) => data[id] && Date.parse(data[id].due) <= now.getTime()).sort((a, b) => data[a].due.localeCompare(data[b].due));
  const fresh = ids.filter((id) => !data[id]);
  const open = [...due, ...fresh];
  return open.find((id) => !recent.includes(id)) ?? open.find((id) => id !== recent[recent.length - 1]) ?? open[0];
}

export function known(ids: string[], data: QuizData): number {
  return ids.filter((id) => (data[id]?.box ?? 0) > 0).length;
}
