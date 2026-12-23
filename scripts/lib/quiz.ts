// Loads the quiz in content/quiz/*.yaml. The first option is the right one
// (the page shuffles them), and it isn't taken on trust: tests/docs.test.ts
// runs each question's code in the real VM and compares what it prints.
import fs from "node:fs";
import path from "node:path";
import { parse as parseYaml } from "yaml";
import { z } from "zod";
import { PARTS } from "../../src/content/parts.ts";
import type { QuizQuestion } from "../../src/content/quiz.ts";
import { highlightBash } from "../../src/site/highlight.ts";
import { CONTENT_DIR } from "./docs.ts";
import { renderMarkdown } from "./markdown.ts";

export const QUIZ_DIR = path.join(CONTENT_DIR, "quiz");

/** The files in the order in which a beginner meets their questions. */
const ORDER = [
  "variables", "quoting", "files-and-permissions", "file-names", "input-and-output", "text-tools", "did-it-work", "decisions", "loops",
  "numbers", "functions", "parameter-expansion", "finding-files", "processes", "archives-and-copies", "users-and-ssh", "regular-expressions",
  "sed-and-awk", "arrays", "dates-and-times", "json-and-csv", "safe-scripts",
];

const questionSchema = z
  .object({
    /** Never changes: saved answers use it. */
    id: z.string().regex(/^[a-z0-9]+(-[a-z0-9]+)*$/),
    question: z.string().min(5).max(200).default("What does this print?"),
    code: z.string().min(1).max(700),
    /** The right one first, then the usual mistakes. */
    options: z.array(z.string().min(1).max(300)).min(2).max(5),
    explain: z.string().min(20).max(1200),
    /** A page to read more, e.g. /guides/quoting/. */
    more: z.string().regex(/^\/[a-z]+\/[a-z0-9-]+\/$/).optional(),
    /** When running `code` doesn't print the right option itself: code that does. */
    prove: z.string().optional(),
  })
  .strict();

const fileSchema = z.object({ topic: z.string().min(3).max(40), questions: z.array(questionSchema).min(1) }).strict();

export interface LoadedQuestion extends z.infer<typeof questionSchema> {
  topic: string;
}

export function loadQuiz(dir = QUIZ_DIR): { questions: LoadedQuestion[]; errors: string[] } {
  const errors: string[] = [];
  const questions: LoadedQuestion[] = [];
  const ids = new Set<string>();
  const place = (file: string) => ORDER.indexOf(file.replace(/\.yaml$/, ""));
  for (const name of fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => f.endsWith(".yaml")).sort((a, b) => place(a) - place(b)) : []) {
    const where = `content/quiz/${name}`;
    if (place(name) < 0) errors.push(`${where}: add it to ORDER in scripts/lib/quiz.ts`);
    let parsed;
    try {
      parsed = fileSchema.safeParse(parseYaml(fs.readFileSync(path.join(dir, name), "utf8")));
    } catch (e) {
      errors.push(`${where}: invalid YAML: ${(e as Error).message}`);
      continue;
    }
    if (!parsed.success) {
      for (const issue of parsed.error.issues) errors.push(`${where}: ${issue.path.join(".")}: ${issue.message}`);
      continue;
    }
    for (const q of parsed.data.questions) {
      if (ids.has(q.id)) errors.push(`${where}: the id "${q.id}" is used twice`);
      ids.add(q.id);
      if (new Set(q.options.map((o) => o.trim())).size !== q.options.length) errors.push(`${where}: ${q.id}: two options are the same`);
      questions.push({ ...q, topic: parsed.data.topic });
    }
  }
  return { questions, errors };
}

const placementSchema = z
  .object({ questions: z.array(questionSchema.extend({ part: z.enum(PARTS.map((p) => p.id)) }).strict()).min(1) })
  .strict();

export interface PlacementQuestion extends z.infer<typeof questionSchema> {
  /** The part of the course that teaches it. */
  part: string;
}

/** The questions of /start/: one for each part, in the order of the course. */
export function loadPlacement(file = path.join(CONTENT_DIR, "placement.yaml")): PlacementQuestion[] {
  const { questions } = placementSchema.parse(parseYaml(fs.readFileSync(file, "utf8")));
  const order = PARTS.map((p) => p.id as string);
  const parts = questions.map((q) => order.indexOf(q.part));
  if (parts.some((n, i) => i > 0 && n <= parts[i - 1])) throw new Error(`${file}: one question for each part, in the order of the course`);
  return questions;
}

export function compileQuestion(q: LoadedQuestion | PlacementQuestion): QuizQuestion {
  return {
    id: q.id,
    topic: "topic" in q ? q.topic : q.part,
    questionHtml: renderMarkdown(q.question).trim().replace(/^<p>|<\/p>$/g, ""),
    codeHtml: highlightBash(q.code.replace(/\n+$/, "")),
    options: q.options.map((o) => o.replace(/\n+$/, "")),
    explainHtml: renderMarkdown(q.explain),
    more: q.more,
  };
}
