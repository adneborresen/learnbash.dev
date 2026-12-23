// "Where should I start?": which question comes next, and what the answers say.
export interface Answer {
  /** The part of the course the question belongs to. */
  part: string;
  right: boolean;
}

/**
 * The questions follow the course, one for each part. Two misses in a row
 * end it: what comes after builds on what is missing.
 */
export function isOver(answers: Answer[], questions: number): boolean {
  const last = answers.slice(-2);
  return answers.length >= questions || (last.length === 2 && last.every((a) => !a.right));
}

export interface Advice {
  /** The part to start with; undefined: everything was right. */
  start?: string;
  /** Parts before it: known. */
  known: string[];
  /** Parts after it whose question was answered. */
  later: string[];
}

export function advise(answers: Answer[]): Advice {
  const first = answers.findIndex((a) => !a.right);
  if (first < 0) return { known: answers.map((a) => a.part), later: [] };
  return {
    start: answers[first].part,
    known: answers.slice(0, first).map((a) => a.part),
    later: answers.slice(first).filter((a) => a.right).map((a) => a.part),
  };
}
