// The lists of exercises on the home page (<!--list:course-->) and the
// practice page (<!--list:practice-->). They are in the HTML itself, so they
// show without JavaScript; the page scripts add the learner's progress.
import { PARTS } from "../../src/content/parts.ts";
import { PRACTICE_KINDS } from "../../src/content/practice.ts";
import { escapeHtml } from "../../src/site/highlight.ts";
import { challengeUrl, practiceUrl } from "../../src/site/routes.ts";
import type { LoadedChallenge, LoadedPractice } from "./challenges.ts";
import { headingId } from "./markdown.ts";

const item = (id: string, url: string, title: string, text: string, data = "") =>
  `<li data-id="${id}"${data}><a href="${url}"><span class="title">${escapeHtml(title)}</span><span class="concept">${escapeHtml(text)}</span></a><span class="mark"></span></li>`;

export function courseListHtml(challenges: LoadedChallenge[]): string {
  const levels = [...new Set(PARTS.map((p) => p.level))];
  return levels
    .map((level) => {
      const parts = PARTS.flatMap((part, n) => {
        const inPart = challenges.filter((c) => c.meta.module === part.id);
        if (part.level !== level || inPart.length === 0) return [];
        return `<details class="part" id="part-${n + 1}" data-part="${part.id}">
<summary><h4>Part ${n + 1}: ${escapeHtml(part.title)}</h4><p>${escapeHtml(part.summary)}</p><span class="count">${inPart.length} challenges</span></summary>
<ol class="challenge-list">
${inPart.map((c) => item(c.meta.id, challengeUrl(c.meta.id), c.meta.title, c.meta.concept)).join("\n")}
</ol>
</details>`;
      });
      return parts.length === 0 ? "" : `<section class="level" aria-labelledby="level-${headingId(level)}">\n<h3 id="level-${headingId(level)}">${escapeHtml(level)}</h3>\n${parts.join("\n")}\n</section>`;
    })
    .join("\n");
}

export function practiceListHtml(exercises: LoadedPractice[]): string {
  return PRACTICE_KINDS.map((kind) => {
    const inKind = exercises.filter((e) => e.meta.kind === kind.id);
    if (inKind.length === 0) return "";
    const items = inKind.map((e) =>
      item(e.meta.id, practiceUrl(e.meta.id), e.meta.title, `${e.meta.level} · ${e.meta.topics.join(", ")}`, ` data-level="${e.meta.level}" data-topics="${e.meta.topics.join(",")}"`),
    );
    return `<section class="kind" id="${kind.id}" aria-labelledby="${kind.id}-title">
<h2 id="${kind.id}-title">${escapeHtml(kind.title)}</h2>
<p class="muted">${escapeHtml(kind.summary)} <span class="count">${inKind.length} exercises</span></p>
<ul class="challenge-list">
${items.join("\n")}
</ul>
</section>`;
  }).join("\n");
}
