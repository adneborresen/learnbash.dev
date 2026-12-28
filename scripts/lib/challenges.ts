// Loads, validates and compiles the exercises: the course in challenges/ and
// the practice exercises in practice/. Used by the Vite build, the challenge
// tests and content checks.
import fs from "node:fs";
import path from "node:path";
import { parse as parseYaml } from "yaml";
import type { z } from "zod";
import { LEVELS, PRACTICE_KINDS } from "../../src/content/practice.ts";
import {
  challengeMetaSchema,
  PRACTICE_SECTIONS,
  practiceMetaSchema,
  SECTIONS,
  type ChallengeMeta,
  type CompiledExercise,
  type PracticeMeta,
} from "../../src/content/schema.ts";
import { PARTS } from "../../src/content/parts.ts";
import { codeBlock, HTML_COMMENT, renderMarkdown } from "./markdown.ts";
import { ROOT } from "./paths.ts";

export const CHALLENGES_DIR = path.join(ROOT, "challenges");
export const PRACTICE_DIR = path.join(ROOT, "practice");
const FOLDER = /^(\d{2,4})-([a-z0-9]+(?:-[a-z0-9]+)*)$/;

/** A learner attempt that the checker must accept or reject. */
export interface AttemptCase {
  name: string;
  /** Command lines typed into the learner's shell. */
  commands: string[];
  /** Answer typed into the answer box. */
  answer?: string;
}

interface LoadedExercise {
  dir: string;
  /** The folder's name, e.g. "06-read-the-memo" (course) or "practice/count-words". */
  folder: string;
  setup: string;
  check: string;
  /** Reference solution: commands typed into the learner's shell. */
  solution: string[];
  accepted: AttemptCase[];
  wrong: AttemptCase[];
}

export interface LoadedChallenge extends LoadedExercise {
  meta: ChallengeMeta;
  order: number;
  /** Markdown of each section (TODO-REVIEW comments included). */
  sections: Record<(typeof SECTIONS)[number], string>;
}

export interface LoadedPractice extends LoadedExercise {
  meta: PracticeMeta;
  sections: Record<(typeof PRACTICE_SECTIONS)[number], string>;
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

const HEREDOC = /(?<!<)<<-?(?!<)\s*(["']?)([A-Za-z_]\w*)\1/;

/**
 * The commands of a typed script: no blank lines or full-line comments. A
 * here-document, and a line that ends in a backslash, stay together with the
 * lines that belong to them, exactly as written.
 */
export function commandLines(script: string): string[] {
  const commands: string[] = [];
  const lines = script.split("\n");
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trimEnd();
    if (line.trim() === "" || line.trimStart().startsWith("#")) continue;
    const command = [line];
    while (command[command.length - 1].endsWith("\\") && i + 1 < lines.length) command.push(lines[++i].trimEnd());
    const end = HEREDOC.exec(command.join("\n"))?.[2];
    if (end) {
      do {
        if (i + 1 >= lines.length) throw new Error(`the here-document that starts at "${line}" has no closing ${end}`);
        command.push(lines[++i]);
      } while (lines[i] !== end);
    }
    commands.push(command.join("\n"));
  }
  return commands;
}

function splitFrontMatter(text: string): { yaml: string; body: string } | undefined {
  const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/.exec(text);
  return m ? { yaml: m[1], body: m[2] } : undefined;
}

function splitSections(body: string, expected: readonly string[], errors: string[], where: string): Record<string, string> | undefined {
  const found: Array<[string, string]> = [];
  const parts = body.split(/^## +(.+?)\s*$/m);
  if (parts[0].trim() !== "") errors.push(`${where}: text before the first "## " heading`);
  for (let i = 1; i < parts.length; i += 2) found.push([parts[i], parts[i + 1].trim()]);
  const names = found.map(([n]) => n);
  if (names.join("|") !== expected.join("|")) {
    errors.push(`${where}: sections must be exactly ${expected.map((s) => `"## ${s}"`).join(", ")} in this order; found ${names.map((n) => `"## ${n}"`).join(", ") || "none"}`);
    return undefined;
  }
  for (const [name, text] of found) {
    if (text.replace(HTML_COMMENT, "").trim() === "") errors.push(`${where}: section "## ${name}" is empty`);
  }
  return Object.fromEntries(found);
}

function readOptional(file: string): string | undefined {
  return fs.existsSync(file) ? fs.readFileSync(file, "utf8").replace(/\r\n/g, "\n") : undefined;
}

/** Commands of a typed file; what's wrong with it goes to `errors`. */
function typedCommands(script: string, where: string, errors: string[]): string[] {
  // Tab completes file names in an interactive shell, also inside a here-document.
  if (script.includes("\t")) errors.push(`${where}: contains a tab, which would complete a name when typed; use spaces`);
  try {
    return commandLines(script);
  } catch (e) {
    errors.push(`${where}: ${(e as Error).message}`);
    return [];
  }
}

function loadAttempts(dir: string, where: string, kind: "accepted" | "wrong", check: "state" | "answer" | undefined, errors: string[]): AttemptCase[] {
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
    const commands = typedCommands(sh ?? "", `${where}/${kind}/${name}.sh`, errors);
    if (check === "answer" && answer === undefined) errors.push(`${where}/${kind}/${name}: answer challenges need a ${name}.answer file`);
    if (check === "state" && answer !== undefined) errors.push(`${where}/${kind}/${name}.answer: only answer challenges take answers`);
    if (check === "state" && commands.length === 0) errors.push(`${where}/${kind}/${name}.sh: no commands`);
    attempts.push({ name, commands, answer });
  }
  return attempts;
}

interface AnyMeta {
  id: string;
  check: "state" | "answer";
  other_ways: Record<string, string>;
}

/** Loads and validates one exercise folder; undefined (and errors) if it isn't complete. */
function loadExercise<M extends AnyMeta, S extends string>(
  dir: string,
  folder: string,
  where: string,
  slug: string,
  schema: z.ZodType<M>,
  sectionNames: readonly S[],
  errors: string[],
): (LoadedExercise & { meta: M; sections: Record<S, string> }) | undefined {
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
  let meta: M | undefined;
  try {
    const parsed = schema.safeParse(parseYaml(fm.yaml));
    if (parsed.success) meta = parsed.data;
    else for (const issue of parsed.error.issues) errors.push(`${where}/challenge.md: ${issue.path.join(".") || "front matter"}: ${issue.message}`);
  } catch (e) {
    errors.push(`${where}/challenge.md: invalid YAML: ${(e as Error).message}`);
  }
  if (meta && meta.id !== slug) errors.push(`${where}: id "${meta.id}" must match the folder name "${slug}"`);
  const sections = splitSections(fm.body, sectionNames, errors, `${where}/challenge.md`);

  const files: Record<string, string | undefined> = {};
  for (const f of ["setup.sh", "check.sh", "solution.sh"]) {
    files[f] = readOptional(path.join(dir, f));
    if (files[f] === undefined) errors.push(`${where}: missing ${f}`);
  }
  const solution = typedCommands(files["solution.sh"] ?? "", `${where}/solution.sh`, errors);
  if (files["solution.sh"] !== undefined && solution.length === 0) errors.push(`${where}/solution.sh: no commands`);

  const accepted = loadAttempts(dir, where, "accepted", meta?.check, errors);
  const wrong = loadAttempts(dir, where, "wrong", meta?.check, errors);
  for (const name of Object.keys(meta?.other_ways ?? {})) if (!accepted.some((a) => a.name === name)) errors.push(`${where}/challenge.md: other_ways: there is no accepted/${name}.sh`);
  if (wrong.length === 0) errors.push(`${where}: add at least one common wrong attempt in wrong/ (it must fail the checker)`);

  if (errors.length > before || !meta || !sections) return undefined;
  return {
    dir,
    folder,
    meta,
    sections: sections as Record<S, string>,
    setup: files["setup.sh"]!,
    check: files["check.sh"]!,
    solution,
    accepted,
    wrong,
  };
}

const subfolders = (dir: string): string[] =>
  fs.existsSync(dir) ? fs.readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory()).map((d) => d.name).sort() : [];

export interface PracticeResult {
  exercises: LoadedPractice[];
  errors: string[];
}

/** The practice exercises, by kind, then from easy to hard, then by title. */
export function loadPractice(dir = PRACTICE_DIR): PracticeResult {
  const errors: string[] = [];
  const exercises: LoadedPractice[] = [];
  for (const folder of subfolders(dir)) {
    const where = `practice/${folder}`;
    const e = loadExercise(path.join(dir, folder), where, where, folder, practiceMetaSchema, PRACTICE_SECTIONS, errors);
    if (e) exercises.push(e);
  }
  const kind = (e: LoadedPractice) => PRACTICE_KINDS.findIndex((k) => k.id === e.meta.kind);
  exercises.sort(
    (a, b) =>
      kind(a) - kind(b) || LEVELS.indexOf(a.meta.level) - LEVELS.indexOf(b.meta.level) || a.meta.title.localeCompare(b.meta.title, "en"),
  );
  return { exercises, errors };
}

/** Everything a learner can solve: the course, then the practice exercises. */
export function loadAllExercises(): { challenges: LoadedChallenge[]; practice: LoadedPractice[]; errors: string[] } {
  const course = loadChallenges();
  const practice = loadPractice();
  const errors = [...course.errors, ...practice.errors];
  // One id per exercise: saved progress and usage counts only use the id.
  const ids = new Set(course.challenges.map((c) => c.meta.id));
  for (const e of practice.exercises) {
    if (ids.has(e.meta.id)) errors.push(`${e.folder}: id "${e.meta.id}" is also the id of a course challenge`);
  }
  return { challenges: course.challenges, practice: practice.exercises, errors };
}

/** Loads every challenge folder and validates each one and the course as a whole. */
export function loadChallenges(dir = CHALLENGES_DIR): LoadResult {
  const errors: string[] = [];
  const challenges: LoadedChallenge[] = [];
  const orders = new Map<number, string>();
  for (const folder of subfolders(dir)) {
    const m = FOLDER.exec(folder);
    if (!m) {
      errors.push(`challenges/${folder}: folder name must look like "01-some-name" or "301-some-name"`);
      continue;
    }
    const order = Number(m[1]);
    if (orders.has(order)) errors.push(`challenges/${folder}: number ${m[1]} is also used by ${orders.get(order)}`);
    orders.set(order, folder);
    const c = loadExercise(path.join(dir, folder), folder, `challenges/${folder}`, m[2], challengeMetaSchema, SECTIONS, errors);
    if (c) challenges.push({ ...c, order });
  }
  challenges.sort((a, b) => a.order - b.order);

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

/**
 * The reference solution as shown to learners: commands in one block, and the
 * text of a file written with `cat > FILE <<'EOF'` as that file.
 */
export function solutionHtml(commands: string[]): string {
  let html = "";
  let block: string[] = [];
  const flush = () => {
    if (block.length > 0) html += codeBlock(block.join("\n"), "sh");
    block = [];
  };
  for (const command of commands) {
    const file = /^cat > (\S+) <<'(\w+)'\n([\s\S]*)\n\2$/.exec(command);
    if (!file) {
      block.push(command);
      continue;
    }
    flush();
    html += codeBlock(file[3], "sh", file[1]);
  }
  flush();
  return html;
}

/** Other solutions that are worth comparing with. */
function otherWaysHtml(e: LoadedChallenge | LoadedPractice): string {
  return Object.entries(e.meta.other_ways)
    .map(([name, text]) => `<h3>Another way</h3>\n${renderMarkdown(text)}${solutionHtml(e.accepted.find((a) => a.name === name)!.commands)}`)
    .join("");
}

function compile(e: LoadedChallenge | LoadedPractice, text: Pick<CompiledExercise, "eyebrow" | "storyHtml" | "goalHtml" | "hintsHtml" | "explanationHtml">): CompiledExercise {
  return {
    id: e.meta.id,
    title: e.meta.title,
    ...text,
    check: e.meta.check,
    answerLabel: e.meta.answer_label,
    edit: e.meta.edit,
    solutionHtml: e.meta.show_solution ? solutionHtml(e.solution) + otherWaysHtml(e) : undefined,
    learning: { learn: [], review: [] }, // filled in by the build, which also has the documents
    lookUp: [], // filled in by the build, which also has the documents
    setup: e.setup,
    checkScript: e.check,
  };
}

/** The form shipped to the website. */
export function compileChallenge(c: LoadedChallenge): CompiledExercise {
  return compile(c, {
    eyebrow: c.meta.concept,
    storyHtml: renderMarkdown(c.sections.Story),
    goalHtml: renderMarkdown(c.sections.Goal),
    hintsHtml: [c.sections["Hint 1"], c.sections["Hint 2"], c.sections["Hint 3"]].map(renderMarkdown),
    explanationHtml: renderMarkdown(c.sections.Explanation),
  });
}

export function compilePractice(e: LoadedPractice): CompiledExercise {
  const kind = { drill: "Quick drill", script: "Write a script", fix: "Fix the machine" }[e.meta.kind];
  return compile(e, {
    eyebrow: `${kind} · ${e.meta.level}`,
    storyHtml: "",
    goalHtml: renderMarkdown(e.sections.Task),
    hintsHtml: [e.sections["Hint 1"], e.sections["Hint 2"]].map(renderMarkdown),
    explanationHtml: renderMarkdown(e.sections.Explanation),
  });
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
