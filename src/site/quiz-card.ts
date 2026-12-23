// One question of the quiz or of "Where should I start?": the code, the
// options in random order, and what the answer was.
import type { QuizQuestion } from "../content/quiz.ts";
import "./quiz-card.css";

export function el<K extends keyof HTMLElementTagNameMap>(tag: K, className = "", html = ""): HTMLElementTagNameMap[K] {
  const e = document.createElement(tag);
  e.className = className;
  e.innerHTML = html;
  return e;
}

function shuffled<T>(items: T[]): T[] {
  const out = [...items];
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

export interface CardOptions {
  /** The small line above the question. */
  label: string;
  /** Adds "I don't know". */
  unsure?: boolean;
  focus: boolean;
  /** Called once; what it returns goes below the explanation. */
  onAnswer: (right: boolean) => Node[];
}

/** Puts a question into `card` and shows the result after the answer. */
export function showQuestion(card: HTMLElement, q: QuizQuestion, { label, unsure, focus, onAnswer }: CardOptions) {
  const heading = el("h2", "quiz-question", q.questionHtml);
  heading.tabIndex = -1;
  const options = el("div", "quiz-options");
  const add = (text: string | undefined) => {
    const button = el("button");
    button.type = "button";
    if (text === undefined) button.textContent = "I don't know";
    else {
      const code = el("code");
      code.textContent = text;
      button.append(code);
    }
    button.addEventListener("click", () => answer(text, button));
    options.append(button);
  };
  shuffled(q.options).forEach(add);
  if (unsure) add(undefined);
  const code = el("pre", "lang-sh", `<code>${q.codeHtml}\n</code>`);
  code.tabIndex = 0;
  card.replaceChildren(el("p", "muted quiz-label", label), heading, code, options);
  if (focus) heading.focus();

  function answer(chosen: string | undefined, pressed: HTMLButtonElement) {
    const right = chosen === q.options[0];
    for (const button of options.querySelectorAll("button")) {
      button.disabled = true;
      if (button.textContent === q.options[0]) button.classList.add("right");
      else if (button === pressed && chosen !== undefined) button.classList.add("wrong");
    }
    const result = el("div", "quiz-result prose");
    const verdict = el("p", right ? "verdict right" : "verdict wrong");
    verdict.textContent = right ? "✔ Right" : chosen === undefined ? "The right answer is marked above." : "✘ Not quite. The right answer is marked above.";
    result.append(verdict, el("div", "", q.explainHtml));
    if (q.more) result.append(el("p", "", `<a href="${q.more}">Read more about this</a>`));
    result.append(...onAnswer(right));
    card.append(result);
    result.querySelector<HTMLElement>("button")?.focus({ preventScroll: true });
    result.scrollIntoView({ block: "nearest", behavior: "smooth" });
  }
}
