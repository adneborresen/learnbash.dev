// The quiz: one question at a time, with an explanation after each answer.
import "../site/common.ts";
import "./hub.css";
import "./quiz.css";
import questions from "virtual:quiz";
import type { QuizQuestion } from "../content/quiz.ts";
import { answered, known, nextQuestion, parseQuiz, QUIZ_KEY, type QuizData } from "../site/quiz-schedule.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const card = $("quiz-card");
const topic = $<HTMLSelectElement>("quiz-topic");
for (const t of new Set(questions.map((q) => q.topic))) topic.append(new Option(t, t));

let data: QuizData = {};
try {
  data = parseQuiz(localStorage.getItem(QUIZ_KEY));
} catch {
  // No storage: the quiz works, but starts again next time.
}
/** The last few questions asked, so a missed one doesn't return at once. */
let recent: string[] = [];

const inTopic = () => questions.filter((q) => topic.value === "" || q.topic === topic.value);

function showProgress() {
  const ids = inTopic().map((q) => q.id);
  $("quiz-progress").textContent = `${known(ids, data)} of ${ids.length} known`;
}

function el<K extends keyof HTMLElementTagNameMap>(tag: K, className = "", html = ""): HTMLElementTagNameMap[K] {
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

function ask(focus: boolean) {
  showProgress();
  const id = nextQuestion(inTopic().map((q) => q.id), data, recent);
  const q = questions.find((x) => x.id === id);
  if (!q) return showDone();
  recent = [...recent.filter((x) => x !== q.id), q.id].slice(-4);
  const heading = el("h2", "quiz-question", q.questionHtml);
  heading.tabIndex = -1;
  const options = el("div", "quiz-options");
  for (const text of shuffled(q.options)) {
    const button = el("button");
    button.type = "button";
    const code = el("code");
    code.textContent = text;
    button.append(code);
    button.addEventListener("click", () => answer(q, text, options));
    options.append(button);
  }
  const code = el("pre", "lang-sh", `<code>${q.codeHtml}\n</code>`);
  code.tabIndex = 0;
  card.replaceChildren(el("p", "muted quiz-label", q.topic), heading, code, options);
  if (focus) heading.focus();
}

function answer(q: QuizQuestion, chosen: string, options: HTMLElement) {
  const right = chosen === q.options[0];
  data = answered(data, q.id, right);
  try {
    localStorage.setItem(QUIZ_KEY, JSON.stringify(data));
  } catch {
    // Kept for this visit only.
  }
  for (const button of options.querySelectorAll("button")) {
    button.disabled = true;
    const text = button.textContent;
    if (text === q.options[0]) button.classList.add("right");
    else if (text === chosen) button.classList.add("wrong");
  }
  const result = el("div", "quiz-result prose");
  const verdict = el("p", right ? "verdict right" : "verdict wrong");
  verdict.textContent = right ? "✔ Right" : "✘ Not quite. The right answer is marked above.";
  result.append(verdict, el("div", "", q.explainHtml));
  if (q.more) {
    const more = el("p");
    const a = el("a");
    a.href = q.more;
    a.textContent = "Read more about this";
    more.append(a);
    result.append(more);
  }
  const next = el("button", "primary");
  next.type = "button";
  next.textContent = "Next question →";
  next.addEventListener("click", () => ask(true));
  result.append(next);
  card.append(result);
  showProgress();
  next.focus({ preventScroll: true });
  result.scrollIntoView({ block: "nearest", behavior: "smooth" });
}

function showDone() {
  const soonest = inTopic().map((q) => data[q.id]?.due).filter(Boolean).sort()[0];
  const when = soonest ? new Date(soonest).toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" }) : "";
  const done = el("div");
  done.append(el("h2", "quiz-question", "That's all for now"));
  const p = el("p");
  p.textContent = `You know every question${topic.value ? " in this topic" : ""}.${when ? ` The first one comes back on ${when}.` : ""}`;
  done.append(p, el("p", "", `Put it to use: <a href="/practice/">practice exercises</a> or <a href="/#challenges">the course</a>.`));
  card.replaceChildren(done);
}

topic.addEventListener("change", () => ask(false));
ask(false);
