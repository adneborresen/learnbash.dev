// Shared by the static build and the page script, so help is available even
// before JavaScript or the Linux download has finished.
import type { ExerciseLearning, LearningResource } from "../content/learning.ts";
import { escapeHtml } from "./highlight.ts";

function resourceList(resources: LearningResource[]): string {
  return `<ul class="learning-resources">${resources.map((resource) => `
    <li>
      <a href="${escapeHtml(resource.url)}" target="_blank" rel="noopener">${escapeHtml(resource.title)}<span class="visually-hidden"> (opens in a new tab)</span><span aria-hidden="true"> ↗</span></a>
      <p>${escapeHtml(resource.description)}</p>
    </li>`).join("")}</ul>`;
}

export function learningHtml(learning: ExerciseLearning): string {
  const { learn, review } = learning;
  if (learn.length + review.length === 0) return "";
  // Projects can draw on a whole chapter. Keep their goal within reach while
  // making the complete reading list available in the same place.
  const primary = learn.length > 0 ? learn : review;
  const more = [...primary.slice(4), ...(learn.length > 0 ? review : [])];
  return `<section class="learning" aria-labelledby="learning-title">
    <h2 id="learning-title">Before you try</h2>
    <p class="learning-intro">Learn the commands and see examples, then try the goal below. These pages open in a new tab so you can keep your work here.</p>
    ${resourceList(primary.slice(0, 4))}
    ${more.length > 0 ? `<details class="learning-review">
      <summary>${primary.length > 4 ? "More learning resources" : "Review and related help"} (${more.length})</summary>
      ${resourceList(more)}
    </details>` : ""}
  </section>`;
}
