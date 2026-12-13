// Loads, validates and compiles the challenges in challenges/. Used by the
// Vite build (virtual:challenges), the challenge tests and content checks.
import fs from "node:fs";
import path from "node:path";
import { marked } from "marked";
import { parse as parseYaml } from "yaml";
import {
  challengeMetaSchema,
  SECTIONS,
  type ChallengeMeta,
  type CompiledChallenge,
} from "../../src/content/schema.ts";
import { PARTS } from "../../src/content/parts.ts";
import { ROOT } from "./paths.ts";

export const CHALLENGES_DIR = path.join(ROOT, "challenges");
const FOLDER = /^(\d{2})-([a-z0-9]+(?:-[a-z0-9]+)*)$/;
const HTML_COMMENT = /<!--[\s\S]*?-->/g;

/** A learner attempt that the checker must accept or reject. */
export interface AttemptCase {
  name: string;
  /** Command lines typed into the learner's shell. */
  commands: string[];
  /** Answer typed into the answer box. */
  answer?: string;
}

export interface LoadedChallenge {
  dir: string;
  folder: string;
  meta: ChallengeMeta;
  order: number;
  /** Markdown of each section (TODO-REVIEW comments included). */
  sections: Record<(typeof SECTIONS)[number], string>;
  setup: string;
  check: string;
  /** Reference solution: command lines typed into the learner's shell. */
  solution: string[];
  accepted: AttemptCase[];
  wrong: AttemptCase[];
}

export interface TodoReview {
  file: string;
  line: number;
  text: string;
}

export interface LoadResult {
  challenges: LoadedChallenge[];
  errors: string[];
}

/** Command lines of a typed script: no blank lines or full-line comments. */
export function commandLines(script: string): string[] {
  return script
    .split("\n")
    .map((l) => l.trimEnd())
    .filter((l) => l.trim() !== "" && !l.trimStart().startsWith("#"));
}

function splitFrontMatter(text: string): { yaml: string; body: string } | undefined {
  const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/.exec(text);
  return m ? { yaml: m[1], body: m[2] } : undefined;
}

function splitSections(body: string, errors: string[], where: string): LoadedChallenge["sections"] | undefined {
  const found: Array<[string, string]> = [];
  const parts = body.split(/^## +(.+?)\s*$/m);
  if (parts[0].trim() !== "") errors.push(`${where}: text before the first "## " heading`);
  for (let i = 1; i < parts.length; i += 2) found.push([parts[i], parts[i + 1].trim()]);
  const names = found.map(([n]) => n);
  if (names.join("|") !== SECTIONS.join("|")) {
    errors.push(`${where}: sections must be exactly ${SECTIONS.map((s) => `"## ${s}"`).join(", ")} in this order; found ${names.map((n) => `"## ${n}"`).join(", ") || "none"}`);
    return undefined;
  }
  for (const [name, text] of found) {
    if (text.replace(HTML_COMMENT, "").trim() === "") errors.push(`${where}: section "## ${name}" is empty`);
  }
  return Object.fromEntries(found) as LoadedChallenge["sections"];
}

function readOptional(file: string): string | undefined {
  return fs.existsSync(file) ? fs.readFileSync(file, "utf8").replace(/\r\n/g, "\n") : undefined;
}

function loadAttempts(dir: string, where: string, kind: "accepted" | "wrong", check: ChallengeMeta["check"] | undefined, errors: string[]): AttemptCase[] {
  const attempts: AttemptCase[] = [];
  const caseDir = path.join(dir, kind);
  const names = fs.existsSync(caseDir)
    ? [...new Set(fs.readdirSync(caseDir).map((f) => f.replace(/\.(sh|answer)$/, "")))].sort()
    : [];
  for (const name of names) {
    const sh = readOptional(path.join(caseDir, `${name}.sh`));
    const answer = readOptional(path.join(caseDir, `${name}.answer`))?.trim();
    if (sh === undefined && answer === undefined) {
      errors.push(`${where}/${kind}/${name}: only .sh and .answer files are allowed`);
      continue;
    }
    if (check === "answer" && answer === undefined) errors.push(`${where}/${kind}/${name}: answer challenges need a ${name}.answer file`);
    if (check === "state" && answer !== undefined) errors.push(`${where}/${kind}/${name}.answer: only answer challenges take answers`);
    if (check === "state" && commandLines(sh ?? "").length === 0) errors.push(`${where}/${kind}/${name}.sh: no commands`);
    attempts.push({ name, commands: commandLines(sh ?? ""), answer });
  }
  return attempts;
}

function loadOne(dir: string, folder: string, order: number, errors: string[]): LoadedChallenge | undefined {
  const where = `challenges/${folder}`;
  const before = errors.length;
  const md = readOptional(path.join(dir, "challenge.md"));
  if (md === undefined) {
    errors.push(`${where}: missing challenge.md`);
    return undefined;
  }
  const fm = splitFrontMatter(md);
  if (!fm) {
    errors.push(`${where}/challenge.md: must start with front matter between "---" lines`);
    return undefined;
  }
  let meta: ChallengeMeta | undefined;
  try {
    const parsed = challengeMetaSchema.safeParse(parseYaml(fm.yaml));
    if (parsed.success) meta = parsed.data;
    else for (const issue of parsed.error.issues) errors.push(`${where}/challenge.md: ${issue.path.join(".") || "front matter"}: ${issue.message}`);
  } catch (e) {
    errors.push(`${where}/challenge.md: invalid YAML: ${(e as Error).message}`);
  }
  const slug = FOLDER.exec(folder)![2];
  if (meta && meta.id !== slug) errors.push(`${where}: id "${meta.id}" must match the folder name "${slug}"`);
  const sections = splitSections(fm.body, errors, `${where}/challenge.md`);

  const files: Record<string, string | undefined> = {};
  for (const f of ["setup.sh", "check.sh", "solution.sh"]) {
    files[f] = readOptional(path.join(dir, f));
    if (files[f] === undefined) errors.push(`${where}: missing ${f}`);
  }
  const solution = commandLines(files["solution.sh"] ?? "");
  if (files["solution.sh"] !== undefined && solution.length === 0) errors.push(`${where}/solution.sh: no commands`);

  const accepted = loadAttempts(dir, where, "accepted", meta?.check, errors);
  const wrong = loadAttempts(dir, where, "wrong", meta?.check, errors);
  if (wrong.length === 0) errors.push(`${where}: add at least one common wrong attempt in wrong/ (it must fail the checker)`);

  if (errors.length > before || !meta || !sections) return undefined;
  return {
    dir,
    folder,
    meta,
    order,
    sections,
    setup: files["setup.sh"]!,
    check: files["check.sh"]!,
    solution,
    accepted,
    wrong,
  };
}

/** Loads every challenge folder and validates each one and the course as a whole. */
export function loadChallenges(dir = CHALLENGES_DIR): LoadResult {
  const errors: string[] = [];
  const challenges: LoadedChallenge[] = [];
  const folders = fs.existsSync(dir)
    ? fs.readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name).sort()
    : [];
  const orders = new Map<number, string>();
  for (const folder of folders) {
    const m = FOLDER.exec(folder);
    if (!m) {
      errors.push(`challenges/${folder}: folder name must look like "01-some-name"`);
      continue;
    }
    const order = Number(m[1]);
    if (orders.has(order)) errors.push(`challenges/${folder}: number ${m[1]} is also used by ${orders.get(order)}`);
    orders.set(order, folder);
    const c = loadOne(path.join(dir, folder), folder, order, errors);
    if (c) challenges.push(c);
  }

  // A part's challenges are numbered together, and parts follow each other
  // in the order of parts.ts.
  const partOrder = PARTS.map((p) => p.id as string);
  for (const [i, c] of challenges.entries()) {
    const prev = challenges[i - 1];
    if (!prev || prev.meta.module === c.meta.module) continue;
    if (challenges.slice(0, i).some((p) => p.meta.module === c.meta.module)) {
      errors.push(`challenges/${c.folder}: part "${c.meta.module}" continues after challenges of another part; number a part's challenges together`);
    } else if (partOrder.indexOf(c.meta.module) < partOrder.indexOf(prev.meta.module)) {
      errors.push(`challenges/${c.folder}: part "${c.meta.module}" comes before "${prev.meta.module}" in src/content/parts.ts, so its challenges must be numbered first`);
    }
  }

  // Course-level checks: ids are unique, and a challenge only reuses
  // things an earlier challenge introduced (smooth difficulty curve).
  const ids = new Set<string>();
  const introducedBy = new Map<string, string>();
  for (const c of challenges) {
    if (ids.has(c.meta.id)) errors.push(`challenges/${c.folder}: duplicate id "${c.meta.id}"`);
    ids.add(c.meta.id);
    for (const item of c.meta.reuses) {
      if (!introducedBy.has(item)) errors.push(`challenges/${c.folder}: reuses "${item}", which no earlier challenge introduces`);
    }
    for (const item of c.meta.introduces) {
      if (introducedBy.has(item)) errors.push(`challenges/${c.folder}: introduces "${item}", already introduced by ${introducedBy.get(item)}`);
      else introducedBy.set(item, c.folder);
    }
  }
  return { challenges, errors };
}

/**
 * One slice of the challenges, for test runs that are split over parallel
 * jobs: "2/4" is the 2nd of 4 slices, i.e. the 2nd, 6th, 10th ... challenge.
 * Counting off by position puts every challenge in exactly one slice and
 * keeps the slices the same size as the course grows. Without a slice
 * (undefined or empty) it's every challenge.
 */
export function challengeShard<T>(challenges: T[], shard: string | undefined): T[] {
  if (!shard) return challenges;
  const m = /^([1-9]\d*)\/([1-9]\d*)$/.exec(shard);
  const [index, count] = m ? [Number(m[1]), Number(m[2])] : [0, 0];
  // A value we can't read is an error: guessing could quietly test nothing.
  if (index < 1 || index > count) {
    throw new Error(`CHALLENGE_SHARD must look like 2/4 (the 2nd of 4 slices), not ${JSON.stringify(shard)}`);
  }
  return challenges.filter((_, i) => i % count === index - 1);
}

function renderMarkdown(markdown: string): string {
  return marked.parse(markdown.replace(HTML_COMMENT, ""), { async: false });
}

/** The form shipped to the website. */
export function compileChallenge(c: LoadedChallenge): CompiledChallenge {
  return {
    id: c.meta.id,
    order: c.order,
    title: c.meta.title,
    module: c.meta.module,
    concept: c.meta.concept,
    introduces: c.meta.introduces,
    reuses: c.meta.reuses,
    check: c.meta.check,
    answerLabel: c.meta.answer_label,
    storyHtml: renderMarkdown(c.sections.Story),
    goalHtml: renderMarkdown(c.sections.Goal),
    hintsHtml: [c.sections["Hint 1"], c.sections["Hint 2"], c.sections["Hint 3"]].map(renderMarkdown),
    explanationHtml: renderMarkdown(c.sections.Explanation),
    setup: c.setup,
    checkScript: c.check,
  };
}

/** Folders that aren't ours to review: dependencies, build output, test results. */
const NOT_REVIEWED = new Set(["node_modules", "dist", "build", ".git", "playwright-report", "test-results", "public/vm"]);
/** Text files that can hold a marker. */
const REVIEWED_FILE = /(\.(md|sh|answer|ts|js|json|html|css|yml|yaml|txt)|^Dockerfile|^_headers)$/;
/** A marker is the first word of a comment (after <!--, #, // or /*). Mentions elsewhere don't count. */
const MARKER = /(<!--|#|\/\/|\/\*)\s*TODO-REVIEW\b/;

/** Every TODO-REVIEW marker in the project (content, docs, code, config), for expert review. */
export function findTodoReviews(root = ROOT): TodoReview[] {
  const out: TodoReview[] = [];
  const walk = (d: string) => {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name);
      const rel = path.relative(root, p).replace(/\\/g, "/");
      if (e.isDirectory()) {
        if (!NOT_REVIEWED.has(rel) && !NOT_REVIEWED.has(e.name)) walk(p);
      } else if (REVIEWED_FILE.test(e.name)) {
        // In Markdown, skip fenced code blocks (examples, not real markers).
        let inFence = false;
        fs.readFileSync(p, "utf8").split("\n").forEach((text, i) => {
          if (e.name.endsWith(".md") && text.trimStart().startsWith("```")) inFence = !inFence;
          if (!inFence && MARKER.test(text)) out.push({ file: rel, line: i + 1, text: text.trim() });
        });
      }
    }
  };
  walk(root);
  return out;
}
