// "Where should I start?": one question for each part of the course, then
// the part to begin with.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import challenges from "virtual:challenge-index";
import questions from "virtual:placement";
import { PARTS } from "../content/parts.ts";
import { advise, isOver, type Answer } from "../site/placement.ts";
import { el, showQuestion } from "../site/quiz-card.ts";
import { challengeUrl } from "../site/routes.ts";

const card = document.getElementById("start-card")!;
let answers: Answer[] = [];

const partName = (id: string) => {
  const n = PARTS.findIndex((p) => p.id === id);
  return `Part ${n + 1}: ${PARTS[n].title}`;
};
const partLink = (id: string) => `<a href="/#part-${PARTS.findIndex((p) => p.id === id) + 1}">${partName(id)}</a>`;

function ask(focus: boolean) {
  const q = questions[answers.length];
  showQuestion(card, q, {
    label: `Question ${answers.length + 1} of up to ${questions.length}`,
    unsure: true,
    focus,
    onAnswer(right) {
      answers.push({ part: q.topic, right });
      const over = isOver(answers, questions.length);
      const next = el("button", "primary");
      next.type = "button";
      next.textContent = over ? "See where to start →" : "Next question →";
      next.addEventListener("click", () => (over ? showAdvice() : ask(true)));
      return [next];
    },
  });
}

const list = (parts: string[]) => `<ul>${parts.map((p) => `<li>${partLink(p)}</li>`).join("")}</ul>`;

function showAdvice() {
  const { start, known, later } = advise(answers);
  const result = el("div", "prose");
  const first = challenges.find((c) => c.module === (start ?? "projects"));
  const heading = el("h2", "quiz-question", start ? `Start with ${partName(start)}` : "You know what the course teaches");
  heading.tabIndex = -1;
  result.append(heading);
  if (start) result.append(el("p", "", PARTS.find((p) => p.id === start)!.summary));
  else result.append(el("p", "", "Every answer was right. Build something: the last part has projects, and the practice area has broken machines to repair."));
  const go = el("p", "cta");
  if (first) go.append(Object.assign(el("a", "button primary"), { href: challengeUrl(first.id), textContent: `${first.title} →` }));
  go.append(" ", Object.assign(el("a", "button"), { href: "/practice/", textContent: "Practice exercises" }));
  result.append(go);
  if (start && known.length > 0) result.append(el("p", "", "You can skip these. The last challenge of each is a review, if you want to be sure:"), el("div", "", list(known)));
  if (later.length > 0) result.append(el("p", "", "You knew the answer for these too, so they may go quickly:"), el("div", "", list(later)));
  const again = el("button");
  again.type = "button";
  again.textContent = "Start again";
  again.addEventListener("click", () => {
    answers = [];
    ask(true);
  });
  result.append(again);
  card.replaceChildren(result);
  heading.focus();
}

ask(false);
pageDrawn();
