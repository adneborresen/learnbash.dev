// The quiz: one question at a time, with an explanation after each answer.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import questions from "virtual:quiz";
import { answered, known, nextQuestion, parseQuiz, QUIZ_KEY, type QuizData } from "../site/quiz-schedule.ts";
import { el, showQuestion } from "../site/quiz-card.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const card = $("quiz-card");
const topic = $<HTMLSelectElement>("quiz-topic");
for (const t of new Set(questions.map((q) => q.topic))) topic.append(new Option(t, t));

let data: QuizData = {};
/** The last answer couldn't be saved: what is in memory is newer than what's stored. */
let unsaved = false;
/** Reads the answers again before each change: another tab may have added some. */
function reload() {
  if (unsaved) return;
  try {
    data = parseQuiz(localStorage.getItem(QUIZ_KEY));
  } catch {
    // No storage: the quiz works, but starts again next time.
  }
}
reload();
/** The last few questions asked, so a missed one doesn't return at once. */
let recent: string[] = [];

const inTopic = () => questions.filter((q) => topic.value === "" || q.topic === topic.value);

function showProgress() {
  const ids = inTopic().map((q) => q.id);
  $("quiz-progress").textContent = `${known(ids, data)} of ${ids.length} known`;
}

/** The topic of the question that's shown. */
let asked: string | undefined;

function ask(focus: boolean) {
  asked = topic.value;
  showProgress();
  const id = nextQuestion(inTopic().map((q) => q.id), data, recent);
  const q = questions.find((x) => x.id === id);
  if (!q) return showDone();
  recent = [...recent.filter((x) => x !== q.id), q.id].slice(-4);
  showQuestion(card, q, {
    label: q.topic,
    focus,
    onAnswer(right) {
      reload();
      data = answered(data, q.id, right);
      try {
        localStorage.setItem(QUIZ_KEY, JSON.stringify(data));
        unsaved = false;
      } catch {
        unsaved = true; // kept for this visit only
      }
      showProgress();
      const next = el("button", "primary");
      next.type = "button";
      next.textContent = "Next question →";
      next.addEventListener("click", () => ask(true));
      return [next];
    },
  });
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
pageDrawn();
// After Back, the browser fills in the box again only now.
addEventListener("pageshow", () => topic.value !== asked && ask(false));
