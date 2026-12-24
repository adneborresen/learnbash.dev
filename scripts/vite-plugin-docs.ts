// Vite plugin: the documents in content/ (command and syntax pages, error
// messages, guides, how-tos). Each becomes a static page at /<kind>/<slug>/ made from
// doc.html; the index pages list them. Works the same in the dev server.
import fs from "node:fs";
import path from "node:path";
import type { Connect, Plugin } from "vite";
import { DOC_KINDS, docFromPath, GUIDES_URL, HOWTO_URL, REFERENCE_URL, challengeUrl, practiceUrl, type DocKind } from "../src/site/routes.ts";
import type { CommandData } from "../src/site/explain.ts";
import { escapeHtml, highlightBash } from "../src/site/highlight.ts";
import { loadAllExercises } from "./lib/challenges.ts";
import { CATEGORIES, CONTENT_DIR, docBodyHtml, docHeadings, docSetup, loadDocs, type LoadedDoc } from "./lib/docs.ts";
import { withLayout } from "./lib/layout.ts";
import { fillIn } from "./vite-plugin-challenges.ts";
import { withHeadTags } from "./vite-plugin-seo.ts";

const PAGE = "doc.html";
const KIND_NAME: Record<DocKind, string> = { commands: "Command", syntax: "Bash syntax", errors: "Error message", guides: "Guide", howto: "Question" };

const code = (s: string) => `<code>${escapeHtml(s)}</code>`;
/** `backticks` in a title or description become code. */
const inline = (s: string) => escapeHtml(s).replace(/`([^`]+)`/g, "<code>$1</code>");
const plain = (s: string) => s.replace(/`/g, "");

function optionsTable(doc: LoadedDoc): string {
  if (doc.meta.options.length === 0) return "";
  const rows = doc.meta.options
    .map((o) => `<tr><td>${o.flags.map((f) => code(o.arg && f === o.flags[o.flags.length - 1] ? `${f}${f.startsWith("--") ? "=" : " "}${o.arg}` : f)).join(", ")}</td><td>${inline(o.text)}</td></tr>`)
    .join("\n");
  return `<h2 id="options">Options worth knowing</h2>\n<div class="table-wrap" tabindex="0"><table class="options"><thead><tr><th>Option</th><th>What it does</th></tr></thead><tbody>\n${rows}\n</tbody></table></div>\n`;
}

interface Site {
  docs: LoadedDoc[];
  exercises: Map<string, { title: string; url: string }>;
}

function loadSite(): { site: Site; errors: string[] } {
  const { challenges, practice } = loadAllExercises();
  const exercises = new Map([
    ...challenges.map((c): [string, { title: string; url: string }] => [c.meta.id, { title: c.meta.title, url: challengeUrl(c.meta.id) }]),
    ...practice.map((p): [string, { title: string; url: string }] => [p.meta.id, { title: p.meta.title, url: practiceUrl(p.meta.id) }]),
  ]);
  const { docs, errors } = loadDocs(CONTENT_DIR, new Set(exercises.keys()));
  return { site: { docs, exercises }, errors };
}

/** What the terminal of a page is good for. Some examples need another system, or are only to read. */
export function tryHere(doc: LoadedDoc): string {
  const blocks = [...doc.body.matchAll(/^```(\w+)[^\n]*\n[\s\S]*?\n?```$/gm)].map((m) => m[1]).filter((kind) => kind !== "output");
  if (!blocks.includes("run")) return "A real Linux machine in your browser, to try things out.";
  if (blocks.every((kind) => kind === "run")) return "Every example can be run here, in a real Linux machine in your browser.";
  return "Examples with a Run button run here, in a real Linux machine in your browser.";
}

/** Fills doc.html with one document. */
export function docPage(template: string, doc: LoadedDoc, site: Site): string {
  const { meta } = doc;
  const body = (meta.usage ? `<pre tabindex="0" class="usage"><code>${highlightBash(meta.usage)}</code></pre>\n` : "") + docBodyHtml(doc);
  // The options come after the page's introduction and examples.
  const content = body + optionsTable(doc);
  const related = meta.related.map((r) => site.docs.find((d) => `${d.kind}/${d.slug}` === r)!).filter(Boolean);
  const exercises = meta.exercises.map((id) => site.exercises.get(id)!).filter(Boolean);
  const links = (title: string, items: string[]) => (items.length ? `<section class="more"><h2>${title}</h2><ul>${items.join("")}</ul></section>` : "");
  const more =
    links("Practise it", exercises.map((e) => `<li><a href="${e.url}">${escapeHtml(e.title)}</a></li>`)) +
    links("Related", related.map((d) => `<li><a href="${d.url}">${inline(d.meta.title)}</a> <span class="muted">${inline(d.meta.description)}</span></li>`));
  const headings = docHeadings(content);
  const toc =
    headings.length > 2
      ? `<nav class="toc" aria-label="On this page"><p>On this page</p><ul>${headings.map((h) => `<li><a href="#${h.id}">${h.text}</a></li>`).join("")}</ul></nav>`
      : "";
  const [hubName, hubUrl] = doc.kind === "guides" ? ["Guides", GUIDES_URL] : doc.kind === "howto" ? ["How do I …?", HOWTO_URL] : ["Reference", REFERENCE_URL];
  const name = plain(meta.title);
  const title = doc.kind === "commands" ? `${name} command: examples and options` : doc.kind === "errors" ? `${name}: cause and fix` : name;
  return withHeadTags(
    fillIn(PAGE, withLayout(template, doc.url), [
      [/<title>[^<]*<\/title>/, `<title>${escapeHtml(title)} · learnbash.dev</title>`],
      [/<meta name="description" content="[^"]*">/, `<meta name="description" content="${escapeHtml(plain(meta.description))}">`],
      ["<!--crumbs-->", `<a href="${hubUrl}">${hubName}</a> <span aria-hidden="true">›</span> ${KIND_NAME[doc.kind]}`],
      ["<!--title-->", inline(meta.title)],
      ["<!--lead-->", inline(meta.description)],
      ["<!--try-->", tryHere(doc)],
      ["<!--body-->", content],
      ["<!--more-->", more],
      ["<!--toc-->", toc],
      ["<!--doc-->", `${doc.kind}/${doc.slug}`],
      ["<!--setup-->", escapeHtml(docSetup(doc) ?? "")],
    ]),
    doc.url,
    [{ name: hubName, url: hubUrl }, { name: plain(meta.title), url: doc.url }],
  );
}

/** The lists on /reference/, below a heading for each kind, and on /guides/ and /howto/. */
function docList(site: Site, kind: DocKind): string {
  const level = kind === "guides" || kind === "howto" ? "h2" : "h3";
  return CATEGORIES[kind]
    .map((category) => {
      const docs = site.docs.filter((d) => d.kind === kind && d.meta.category === category);
      if (docs.length === 0) return "";
      const items = docs.map((d) => `<li><a href="${d.url}"><span class="name">${inline(d.meta.title)}</span> <span class="what">${inline(d.meta.description)}</span></a></li>`);
      return `<${level} class="category">${category}</${level}>\n<ul class="doc-list ${kind}">\n${items.join("\n")}\n</ul>\n`;
    })
    .join("");
}

const rewriteUrls: Connect.NextHandleFunction = (req, _res, next) => {
  if (docFromPath((req.url ?? "").split("?")[0])) req.url = `/${PAGE}`;
  next();
};

/** Commands and their options, for the command explainer (src/site/explain.ts). */
export function commandData(docs: LoadedDoc[]): CommandData {
  return {
    commands: Object.fromEntries(
      docs
        .filter((d) => d.kind === "commands")
        .map((d) => [d.slug, { text: plain(d.meta.description), url: d.url, options: d.meta.options.map((o) => ({ ...o, text: plain(o.text) })) }]),
    ),
    pages: docs.filter((d) => d.kind === "syntax").map((d) => d.url),
  };
}

const COMMAND_DATA = "virtual:command-data";

export function docsPlugin(): Plugin {
  let outDir = "dist";
  return {
    name: "learnbash-docs",
    resolveId: (id) => (id === COMMAND_DATA ? "\0" + id : undefined),
    load: (id) => (id === "\0" + COMMAND_DATA ? `export default ${JSON.stringify(commandData(loadDocs().docs))};` : undefined),
    configResolved(config) {
      outDir = path.resolve(config.root, config.build.outDir);
    },
    configureServer(server) {
      server.middlewares.use(rewriteUrls);
      // (The challenges plugin watches the content folder too.)
    },
    buildStart() {
      const { errors } = loadSite();
      if (errors.length > 0) this.error(`Invalid documents:\n  - ${errors.join("\n  - ")}`);
    },
    transformIndexHtml: {
      order: "pre",
      handler(html, ctx) {
        // Only the dev server serves a document here; the build writes them below.
        const wanted = ctx.originalUrl ? docFromPath(ctx.originalUrl.split("?")[0]) : undefined;
        if (ctx.path === `/${PAGE}` && wanted) {
          const { site } = loadSite();
          const doc = site.docs.find((d) => d.kind === wanted.kind && d.slug === wanted.slug);
          return doc ? docPage(html, doc, site) : html;
        }
        const lists = new RegExp(`<!--list:(${DOC_KINDS.join("|")})-->`, "g");
        if (!lists.test(html)) return html;
        const { site } = loadSite();
        return html.replace(lists, (_, kind: string) => docList(site, kind as DocKind));
      },
    },
    writeBundle() {
      const template = path.join(outDir, PAGE);
      if (!fs.existsSync(template)) return;
      const html = fs.readFileSync(template, "utf8");
      const { site } = loadSite();
      for (const doc of site.docs) {
        const file = path.join(outDir, doc.url, "index.html");
        fs.mkdirSync(path.dirname(file), { recursive: true });
        fs.writeFileSync(file, docPage(html, doc, site));
      }
      fs.rmSync(template);
    },
  };
}
