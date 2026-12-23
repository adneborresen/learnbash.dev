// Checks that links inside the content lead to a page of the site and, with
// "#…", to a heading on it.
import * as routes from "../../src/site/routes.ts";
import { compileChallenge, compilePractice, type LoadedChallenge, type LoadedPractice } from "./challenges.ts";
import { docBodyHtml, type LoadedDoc } from "./docs.ts";
import type { QuizQuestion } from "../../src/content/quiz.ts";

const PAGES = Object.entries(routes).flatMap(([name, value]) => (name.endsWith("_URL") && typeof value === "string" ? [value] : []));

const linksIn = (html: string) => [...html.matchAll(/<a href="([^"]*)"/g)].map((m) => m[1]);

export function brokenLinks(challenges: LoadedChallenge[], practice: LoadedPractice[], docs: LoadedDoc[], questions: QuizQuestion[] = []): string[] {
  const texts: Array<{ where: string; url: string; html: string }> = [
    ...challenges.map((c) => ({ where: `challenges/${c.folder}/challenge.md`, url: routes.challengeUrl(c.meta.id), compiled: compileChallenge(c) })),
    ...practice.map((p) => ({ where: `${p.folder}/challenge.md`, url: routes.practiceUrl(p.meta.id), compiled: compilePractice(p) })),
  ].map(({ where, url, compiled: e }) => ({ where, url, html: [e.storyHtml, e.goalHtml, ...e.hintsHtml, e.explanationHtml, e.solutionHtml ?? ""].join("\n") }));
  const pages = new Map<string, Set<string> | undefined>([...PAGES, ...texts.map((t) => t.url)].map((url) => [url, undefined]));
  for (const d of docs) {
    const html = docBodyHtml(d);
    pages.set(d.url, new Set([...html.matchAll(/ id="([^"]+)"/g)].map((m) => m[1]).concat(d.meta.options.length > 0 ? "options" : [])));
    texts.push({ where: `content/${d.kind}/${d.slug}.md`, url: d.url, html });
  }
  for (const q of questions) texts.push({ where: `quiz question ${q.id}`, url: routes.QUIZ_URL, html: q.questionHtml + q.explainHtml + (q.more ? `<a href="${q.more}">` : "") });
  const errors: string[] = [];
  for (const { where, url, html } of texts) {
    for (const link of linksIn(html)) {
      // Markdown makes a link of a bare address, but http://localhost:8080/ would be the learner's own computer.
      if (link.startsWith("http://")) errors.push(`${where}: ${link} became a link: put an address inside the machine in backticks, and link other sites with https://`);
      if (/^https?:\/\//.test(link)) continue;
      const [page, section] = link.split("#");
      const target = page || url;
      if (!pages.has(target)) errors.push(`${where}: link to ${link}, which doesn't exist`);
      else if (section && pages.get(target) && !pages.get(target)!.has(section)) errors.push(`${where}: link to ${link}: there is no such heading`);
    }
  }
  return errors;
}
