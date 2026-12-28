// Vite plugin: the course and the practice exercises.
//   import list from "virtual:challenge-index"   the course, for lists
//   import list from "virtual:practice-index"    practice exercises, for lists
//   import load from "virtual:exercises"         id → () => that exercise's
//                                                text and scripts (own file)
// Invalid content fails the build with a clear list. Every exercise gets its
// own page, /challenges/<id>/ or /practice/<id>/: rewritten to challenge.html
// by the dev server, and written as real files by the build (any static host
// can serve them, and each has its own title and text for search engines).
import fs from "node:fs";
import path from "node:path";
import type { Connect, Plugin } from "vite";
import type { ChallengeSummary, CompiledExercise, PracticeSummary } from "../src/content/schema.ts";
import { PARTS } from "../src/content/parts.ts";
import { escapeHtml } from "../src/site/highlight.ts";
import { learningHtml } from "../src/site/exercise-learning.ts";
import { challengeIdFromPath, challengeUrl, HOME_URL, PRACTICE_URL, practiceIdFromPath, practiceUrl } from "../src/site/routes.ts";
import { CHALLENGES_DIR, compileChallenge, compilePractice, loadAllExercises, PRACTICE_DIR, type LoadedChallenge, type LoadedPractice } from "./lib/challenges.ts";
import { CONTENT_DIR, loadDocs } from "./lib/docs.ts";
import { exerciseLearning, learningErrors } from "./lib/exercise-learning.ts";
import { withLayout } from "./lib/layout.ts";
import { courseListHtml, practiceListHtml } from "./lib/lists.ts";
import { withHeadTags } from "./vite-plugin-seo.ts";

const CHALLENGE_INDEX = "virtual:challenge-index";
const PRACTICE_INDEX = "virtual:practice-index";
const EXERCISES = "virtual:exercises";
const ONE = "virtual:exercise/";
const PAGE = "challenge.html";

/** Replaces each pattern once; fails if the page no longer contains one. */
export function fillIn(page: string, html: string, replacements: Array<[string | RegExp, string]>): string {
  for (const [pattern, value] of replacements) {
    const matched = typeof pattern === "string" ? html.includes(pattern) : pattern.test(html);
    if (!matched) throw new Error(`${page}: can't find ${String(pattern)}`);
    html = html.replace(pattern, () => value); // a function: `$` in the value is literal
  }
  return html;
}

/** What search results show: the goal's first sentence says more than a slogan. */
function description(e: CompiledExercise): string {
  const text = e.goalHtml.replace(/<\/t[dh]>/g, " ").replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim();
  const decoded = text.replace(/&(amp|lt|gt|quot|#39);/g, (_, n: string) => ({ amp: "&", lt: "<", gt: ">", quot: '"', "#39": "'" })[n]!);
  const intro = `${e.eyebrow}. Solve it in a real Linux terminal in your browser: `;
  const room = 158 - intro.length;
  return intro + (decoded.length <= room ? decoded : `${decoded.slice(0, room).replace(/\s+\S*$/, "")}…`);
}

const rewriteUrls: Connect.NextHandleFunction = (req, _res, next) => {
  const pathname = (req.url ?? "").split("?")[0];
  if (challengeIdFromPath(pathname) || practiceIdFromPath(pathname)) req.url = `/${PAGE}`;
  next();
};

export function challengesPlugin(): Plugin {
  let outDir = "dist";
  let cache: ReturnType<typeof loadAllExercises> | undefined;
  let docs: ReturnType<typeof loadDocs>["docs"] | undefined;
  const load = () => (cache ??= loadAllExercises());
  const documents = () => {
    if (docs) return docs;
    const loaded = loadDocs();
    const { challenges, practice } = load();
    const errors = [...loaded.errors, ...learningErrors(challenges, practice, loaded.docs)];
    if (errors.length > 0) throw new Error(`Invalid learning resources:\n  - ${errors.join("\n  - ")}`);
    return (docs = loaded.docs);
  };
  const compileExercise = (e: LoadedChallenge | LoadedPractice): CompiledExercise => ({
    ...("order" in e ? compileChallenge(e) : compilePractice(e)),
    learning: exerciseLearning(e, documents()),
    lookUp: documents().filter((d) => d.meta.exercises.includes(e.meta.id))
      .map((d) => ({ title: d.meta.title.replaceAll("`", ""), url: d.url })),
  });
  const virtual = (id: string) => [CHALLENGE_INDEX, PRACTICE_INDEX, EXERCISES].includes(id) || id.startsWith(ONE);

  return {
    name: "learnbash-challenges",
    configResolved(config) {
      outDir = path.resolve(config.root, config.build.outDir);
    },
    resolveId: (id) => (virtual(id) ? "\0" + id : undefined),
    load(resolved) {
      const id = resolved.slice(1);
      if (resolved[0] !== "\0" || !virtual(id)) return undefined;
      // No this.addWatchFile(CHALLENGES_DIR): the dev server would treat the
      // folder as an import and fail. configureServer below handles reloads.
      const { challenges, practice, errors } = load();
      if (errors.length > 0) this.error(`Invalid challenges:\n  - ${errors.join("\n  - ")}`);
      if (id === CHALLENGE_INDEX) {
        const list: ChallengeSummary[] = challenges.map(({ order, meta: { id, title, module, concept } }) => ({ id, order, title, module, concept }));
        return `export default ${JSON.stringify(list)};`;
      }
      if (id === PRACTICE_INDEX) {
        const list: PracticeSummary[] = practice.map(({ meta: { id, title, kind, level, topics } }) => ({ id, title, kind, level, topics }));
        return `export default ${JSON.stringify(list)};`;
      }
      if (id === EXERCISES) {
        const ids = [...challenges, ...practice].map((e) => e.meta.id);
        return `export default {\n${ids.map((i) => `  ${JSON.stringify(i)}: () => import(${JSON.stringify(ONE + i)}),`).join("\n")}\n};`;
      }
      const wanted = id.slice(ONE.length);
      const c = challenges.find((e) => e.meta.id === wanted);
      const p = practice.find((e) => e.meta.id === wanted);
      if (!c && !p) this.error(`no exercise ${wanted}`);
      return `export default ${JSON.stringify(compileExercise(c ?? p!))};`;
    },
    configureServer(server) {
      server.middlewares.use(rewriteUrls);
      // Editing an exercise or a document reloads the page with fresh content, everything made
      // from it included (the docs plugin's search index and quiz too).
      const dirs = [CHALLENGES_DIR, PRACTICE_DIR, CONTENT_DIR].filter((dir) => fs.existsSync(dir));
      server.watcher.add(dirs);
      server.watcher.on("all", (_event, file) => {
        if (!dirs.some((dir) => file.startsWith(dir))) return;
        cache = docs = undefined;
        for (const mod of server.moduleGraph.idToModuleMap.values()) {
          if (mod.id?.startsWith("\0virtual:")) server.moduleGraph.invalidateModule(mod);
        }
        server.ws.send({ type: "full-reload" });
      });
    },
    transformIndexHtml: {
      order: "pre",
      handler: (html) =>
        html
          .replace("<!--list:course-->", () => courseListHtml(load().challenges))
          .replace("<!--list:practice-->", () => practiceListHtml(load().practice))
          .replaceAll("<!--count:course-->", () => String(load().challenges.length))
          .replaceAll("<!--count:practice-->", () => String(load().practice.length)),
    },
    writeBundle() {
      const template = path.join(outDir, PAGE);
      if (!fs.existsSync(template)) return;
      const html = fs.readFileSync(template, "utf8");
      const { challenges, practice } = load();
      const pages = [
        ...challenges.map((c) => {
          const part = PARTS.findIndex((p) => p.id === c.meta.module);
          return { e: compileExercise(c), url: challengeUrl(c.meta.id), above: { name: `Part ${part + 1}: ${PARTS[part].title}`, url: `${HOME_URL}#part-${part + 1}` } };
        }),
        ...practice.map((p) => ({ e: compileExercise(p), url: practiceUrl(p.meta.id), above: { name: "Practice", url: PRACTICE_URL } })),
      ];
      for (const { e, url, above } of pages) {
        // The story, learning resources and goal are in the HTML itself (the page script renders
        // the same again), so search engines and link previews see them.
        // The explanation stays out: it's only shown once solved.
        const page = withHeadTags(
          fillIn(PAGE, withLayout(html, url), [
            [/<title>[^<]*<\/title>/, `<title>${escapeHtml(e.title)} · learnbash.dev</title>`],
            [/<meta name="description" content="[^"]*">/, `<meta name="description" content="${escapeHtml(description(e))}">`],
            [`<p class="concept" id="concept"></p>`, `<p class="concept" id="concept">${escapeHtml(e.eyebrow)}</p>`],
            [`<h1 id="title">Loading…</h1>`, `<h1 id="title">${escapeHtml(e.title)}</h1>`],
            [`<div class="prose" id="story"></div>`, `<div class="prose" id="story">${e.storyHtml}</div>`],
            [`<div id="learning"></div>`, `<div id="learning">${learningHtml(e.learning)}</div>`],
            [`<div class="prose" id="goal"></div>`, `<div class="prose" id="goal">${e.goalHtml}</div>`],
          ]),
          url,
          [above, { name: e.title, url }],
        );
        const file = path.join(outDir, url, "index.html");
        fs.mkdirSync(path.dirname(file), { recursive: true });
        fs.writeFileSync(file, page);
      }
      fs.rmSync(template); // only reachable through the per-exercise pages
    },
  };
}
