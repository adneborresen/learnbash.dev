// The landing page: marks the learner's progress in the list of the course,
// and offers to continue where they left off.
import "../site/common.ts";
import "./home.css";
import challenges from "virtual:challenge-index";
import { keepShowing, markSolved } from "../site/exercise-list.ts";
import { ProgressStore } from "../site/progress.ts";
import { challengeUrl } from "../site/routes.ts";

const progress = new ProgressStore();
const parts = [...document.querySelectorAll<HTMLDetailsElement>("details.part")];
const nextOne = () => challenges.find((c) => !progress.isSolved(c.id));

const summary = document.getElementById("summary")!;

keepShowing(progress, () => {
  markSolved(progress);
  for (const part of parts) {
    const inPart = challenges.filter((c) => c.module === part.dataset.part).map((c) => c.id);
    const solved = progress.solvedCount(inPart);
    if (solved > 0) part.querySelector(".count")!.textContent = `${solved} of ${inPart.length} solved`;
    part.classList.toggle("complete", solved === inPart.length);
  }
  const done = progress.solvedCount(challenges.map((c) => c.id));
  if (done === 0) {
    // Deleted in another tab. A fresh page has the texts for someone who starts.
    if (summary.dataset.solved) location.reload();
    return;
  }
  summary.dataset.solved = String(done);
  summary.textContent = `You've solved ${done} of ${challenges.length}.`;
  const start = document.getElementById("start") as HTMLAnchorElement;
  const next = nextOne();
  if (next) {
    start.href = challengeUrl(next.id);
    start.textContent = `Continue: ${next.title} →`;
  } else {
    start.href = "/practice/";
    start.textContent = "Course complete! Go on to the practice exercises →";
  }
});

// Only the part to work on is open, or the one a link points to.
function openLinkedPart(): boolean {
  const part = parts.find((p) => `#${p.id}` === location.hash);
  if (!part) return false;
  part.open = true;
  part.scrollIntoView();
  return true;
}
addEventListener("hashchange", openLinkedPart);
if (!openLinkedPart()) {
  const current = parts.find((p) => p.dataset.part === nextOne()?.module);
  if (current) current.open = true;
}
