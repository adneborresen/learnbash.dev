/** A quiz question as the page gets it (compiled by scripts/lib/quiz.ts). */
export interface QuizQuestion {
  id: string;
  topic: string;
  questionHtml: string;
  codeHtml: string;
  /** The right one first. */
  options: string[];
  explainHtml: string;
  more?: string;
}
