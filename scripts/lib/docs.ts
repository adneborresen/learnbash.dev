// Loads and compiles the documents in content/: command pages, syntax pages,
// error messages, guides and "How do I …?" (see docs/authoring.md). Every ```run block in
// them is run in the real VM by tests/docs.test.ts and its output compared
// with the ```output block that follows, so the pages can't be wrong about
// what a command prints.
import fs from "node:fs";
import path from "node:path";
import { parse as parseYaml } from "yaml";
import { z } from "zod";
import { DOC_KINDS, docUrl, type DocKind } from "../../src/site/routes.ts";
import { escapeHtml, highlightBash } from "../../src/site/highlight.ts";
import { withLayout } from "./layout.ts";
import { HTML_COMMENT, headingId, renderMarkdown } from "./markdown.ts";
import { ROOT } from "./paths.ts";

export const CONTENT_DIR = path.join(ROOT, "content");

/** How the index pages group the documents, in this order. */
export const CATEGORIES: Record<DocKind, readonly string[]> = {
  commands: [
    "Files and folders", "Reading files", "Searching", "Working with text", "Shell built-ins", "Processes",
    "Permissions and users", "Archives and copies", "Disk and system", "Network", "Data and calculation",
  ],
  syntax: ["Basics", "Variables and expansion", "Tests and decisions", "Loops and functions", "Input and output", "Script options"],
  errors: ["Running commands", "Files and permissions", "Syntax errors", "Scripts"],
  guides: ["Start here", "Understand the shell", "Write better scripts", "Work on servers"],
  howto: ["Text and variables", "Files and folders", "Inside a script", "Numbers and dates", "Programs and the machine", "Network"],
};

const optionSchema = z
  .object({
    /** The spellings, e.g. ["-n", "--lines"]. */
    flags: z.array(z.string().regex(/^[-+]/)).min(1).max(4),
    /** What the option takes, e.g. NUM or FILE. */
    arg: z.string().max(20).optional(),
    text: z.string().min(5).max(160),
  })
  .strict();

const metaSchema = z
  .object({
    title: z.string().min(1).max(80),
    /** One sentence: search results, link previews and the index pages. */
    description: z.string().min(30).max(170),
    category: z.string(),
    /** Other words people search for. */
    keywords: z.array(z.string()).max(12).default([]),
    /** Command pages: how to call it, e.g. "grep [OPTION]... PATTERN [FILE]...". */
    usage: z.string().optional(),
    /** Command pages: the options worth knowing. Also used by the command explainer. */
    options: z.array(optionSchema).default([]),
    /** Other documents, e.g. ["commands/sed", "guides/quoting"]. */
    related: z.array(z.string().regex(/^[a-z]+\/[a-z0-9-]+$/)).max(8).default([]),
    /** Exercises (course or practice) that use this, by id. */
    exercises: z.array(z.string()).max(12).default([]),
    /** Bash code that creates the example files, see docSetup. */
    setup: z.string().optional(),
  })
  .strict();

export type DocMeta = z.infer<typeof metaSchema>;

export interface LoadedDoc {
  kind: DocKind;
  slug: string;
  file: string;
  url: string;
  meta: DocMeta;
  body: string;
}

/** One example: a command (or several lines) and what it must print, if stated. */
export interface DocExample {
  command: string;
  output?: string;
}

/**
 * The script that prepares the machine for a document's examples: its
 * `setup`, in the learner's home folder, with the helpers of setup-lib.sh.
 * Afterwards everything in the home folder belongs to the learner.
 */
export function docSetup(doc: LoadedDoc): string | undefined {
  return doc.meta.setup && `. /usr/local/lib/learnbash/setup-lib.sh\ncd "$LEARNER_HOME" || exit 1\n${doc.meta.setup.trimEnd()}\nfix_owner\n`;
}

const FENCE = /^```(\S*)[^\n]*\n([\s\S]*?)^```[ \t]*$/gm;

/** The ```run blocks of a document in order, with their expected output. */
export function docExamples(body: string): DocExample[] {
  const examples: DocExample[] = [];
  let runEnd = -1;
  for (const m of body.matchAll(FENCE)) {
    const [whole, language, text] = m;
    if (language === "run") {
      examples.push({ command: text.replace(/\n$/, "") });
      runEnd = m.index + whole.length;
    } else if (language === "output" && examples.length > 0 && body.slice(runEnd, m.index).trim() === "") {
      examples[examples.length - 1].output = text.replace(/\n$/, "");
      runEnd = -1;
    }
  }
  return examples;
}

/**
 * Whether printed text matches a document's ```output block. A line that is
 * only "..." stands for any lines; "…" inside a line for any text (dates,
 * process ids). Trailing spaces don't count.
 */
export function outputMatches(expected: string, actual: string): boolean {
  const pattern = expected
    .split("\n")
    .map((line) =>
      line.trim() === "..."
        ? "(?:[^\\n]*\\n)*?"
        : line.trimEnd().split("…").map((p) => p.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("[^\\n]*?") + "[ \\t]*\\n",
    )
    .join("");
  return new RegExp(`^${pattern}$`).test(actual.replace(/\r/g, "").replace(/\n*$/, "\n"));
}

export interface DocsResult {
  docs: LoadedDoc[];
  errors: string[];
}

export function loadDocs(dir = CONTENT_DIR, exerciseIds?: Set<string>): DocsResult {
  const errors: string[] = [];
  const docs: LoadedDoc[] = [];
  for (const kind of DOC_KINDS) {
    const folder = path.join(dir, kind);
    if (!fs.existsSync(folder)) continue;
    for (const name of fs.readdirSync(folder).sort()) {
      const file = path.join(folder, name);
      const where = `content/${kind}/${name}`;
      const slug = /^([a-z0-9]+(?:-[a-z0-9]+)*)\.md$/.exec(name)?.[1];
      if (!slug) {
        errors.push(`${where}: file name must look like "some-name.md"`);
        continue;
      }
      const m = /^---\n([\s\S]*?)\n---\n([\s\S]*)$/.exec(fs.readFileSync(file, "utf8"));
      if (!m) {
        errors.push(`${where}: must start with front matter between "---" lines`);
        continue;
      }
      let parsed: ReturnType<typeof metaSchema.safeParse>;
      try {
        parsed = metaSchema.safeParse(parseYaml(m[1]));
      } catch (e) {
        errors.push(`${where}: invalid YAML: ${(e as Error).message}`);
        continue;
      }
      if (!parsed.success) {
        for (const issue of parsed.error.issues) errors.push(`${where}: ${issue.path.join(".") || "front matter"}: ${issue.message}`);
        continue;
      }
      const meta = parsed.data;
      if (!CATEGORIES[kind].includes(meta.category)) errors.push(`${where}: category must be one of ${CATEGORIES[kind].join(", ")}`);
      if (kind === "commands" && !meta.usage) errors.push(`${where}: command pages need usage`);
      if (/^# /m.test(m[2].replace(FENCE, ""))) errors.push(`${where}: use "##" headings; the title is the page's "#"`);
      if (/^[ \t]+```(run|output)/m.test(m[2])) errors.push(`${where}: a run or output block inside a list gets no Run button and isn't tested: take it out of the list`);
      for (const example of docExamples(m[2])) {
        if (example.command.includes("\t")) errors.push(`${where}: a run block contains a tab, which would complete a name when typed`);
      }
      docs.push({ kind, slug, file, url: docUrl(kind, slug), meta, body: m[2].trim() });
    }
  }
  const known = new Set(docs.map((d) => `${d.kind}/${d.slug}`));
  for (const d of docs) {
    const where = `content/${d.kind}/${d.slug}.md`;
    for (const r of d.meta.related) if (!known.has(r)) errors.push(`${where}: related "${r}" doesn't exist`);
    if (exerciseIds) for (const id of d.meta.exercises) if (!exerciseIds.has(id)) errors.push(`${where}: exercise "${id}" doesn't exist`);
  }
  return { docs, errors };
}

/** The ids that doc.html itself uses, the terminal's included: no heading may have the same. */
const pageIds = [...withLayout(fs.readFileSync(path.join(ROOT, "doc.html"), "utf8"), "/").matchAll(/ id="([^"]+)"/g)].map((m) => m[1]).concat("options");

/** The document's HTML: headings get ids, examples a button that runs them. */
export function docBodyHtml(doc: LoadedDoc): string {
  let html = "";
  let last = 0;
  const body = doc.body.replace(HTML_COMMENT, "");
  const markdown = (text: string) => {
    if (text.trim()) html += renderMarkdown(text);
  };
  for (const m of body.matchAll(FENCE)) {
    if (m[1] !== "run" && m[1] !== "output") continue;
    markdown(body.slice(last, m.index));
    last = m.index + m[0].length;
    const text = m[2].replace(/\n$/, "");
    // An empty output is for the tests: the example has to print nothing. The page says so in words.
    if (m[1] === "output" && !text) continue;
    html +=
      m[1] === "run"
        ? `<div class="example"><pre tabindex="0" class="lang-sh"><code>${highlightBash(text)}\n</code></pre><button type="button" class="run" data-run="${escapeHtml(text)}">Run</button></div>\n`
        : `<pre tabindex="0" class="output" role="group" aria-label="Output"><code>${escapeHtml(text)}\n</code></pre>\n`;
  }
  markdown(body.slice(last));
  const used = new Set(pageIds);
  return html.replace(/<h([23])>([\s\S]*?)<\/h\1>/g, (_, level: string, text: string) => {
    let id = headingId(text) || "section";
    while (used.has(id)) id += "-2";
    used.add(id);
    return `<h${level} id="${id}">${text}</h${level}>`;
  });
}

/** The page's sections, for the table of contents. */
export function docHeadings(html: string): Array<{ id: string; text: string }> {
  return [...html.matchAll(/<h2 id="([^"]+)">([\s\S]*?)<\/h2>/g)].map(([, id, text]) => ({ id, text: text.replace(/<[^>]*>/g, "") }));
}
