// Marks what's solved in the lists of exercises in the page.
import "./exercise-list.css";
import type { ProgressStore } from "./progress.ts";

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
