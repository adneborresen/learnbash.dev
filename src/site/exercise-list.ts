// Marks what's solved in the lists of exercises in the page.
import "./exercise-list.css";
import { STORAGE_KEY, type ProgressStore } from "./progress.ts";

/**
 * Shows the learner's progress now and whenever it has changed elsewhere: in
 * another tab, or before the learner came back with the browser's Back button,
 * which can bring a page back from memory without running its script again.
 */
export function keepShowing(progress: ProgressStore, show: () => void): void {
  const again = () => {
    progress.reload();
    show();
  };
  show();
  addEventListener("pageshow", (e) => {
    if (e.persisted) again();
  });
  addEventListener("storage", (e) => {
    if (e.key === null || e.key === STORAGE_KEY) again();
  });
}

export function markSolved(progress: ProgressStore): void {
  for (const li of document.querySelectorAll<HTMLLIElement>(".challenge-list li[data-id]")) {
    const solved = progress.isSolved(li.dataset.id!);
    li.classList.toggle("solved", solved);
    const mark = li.querySelector(".mark")!;
    mark.textContent = solved ? "✔" : "";
    mark.setAttribute("role", "img");
    mark.setAttribute("aria-label", solved ? "solved" : "not solved yet");
  }
}
