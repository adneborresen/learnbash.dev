// Loads the quiz in content/quiz/*.yaml. The first option is the right one
// (the page shuffles them), and it isn't taken on trust: tests/docs.test.ts
// runs each question's code in the real VM and compares what it prints.
import fs from "node:fs";
import path from "node:path";
import { parse as parseYaml } from "yaml";
import { z } from "zod";
import type { QuizQuestion } from "../../src/content/quiz.ts";
import { highlightBash } from "../../src/site/highlight.ts";
import { CONTENT_DIR } from "./docs.ts";
import { renderMarkdown } from "./markdown.ts";

export const QUIZ_DIR = path.join(CONTENT_DIR, "quiz");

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
  for (const name of fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => f.endsWith(".yaml")).sort() : []) {
    const where = `content/quiz/${name}`;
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

export function compileQuestion(q: LoadedQuestion): QuizQuestion {
  return {
    id: q.id,
    topic: q.topic,
    questionHtml: renderMarkdown(q.question).trim().replace(/^<p>|<\/p>$/g, ""),
    codeHtml: highlightBash(q.code.replace(/\n+$/, "")),
    options: q.options.map((o) => o.replace(/\n+$/, "")),
    explainHtml: renderMarkdown(q.explain),
    more: q.more,
  };
}
