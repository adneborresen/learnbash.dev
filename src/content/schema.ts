// The exercise format: front matter of challenges/NN-slug/challenge.md (the
// course) and practice/slug/challenge.md (exercises outside it), and the
// compiled form the website receives. See docs/authoring.md.
import { z } from "zod";
import { PARTS } from "./parts.ts";

const slug = z.string().regex(/^[a-z0-9]+(-[a-z0-9]+)*$/, "use lowercase letters, digits and dashes");

/** A file in the learner's home folder, e.g. "greet.sh" or "bin/backup.sh". */
const homeFile = z.string().regex(/^[A-Za-z0-9_][\w.-]*(\/[A-Za-z0-9_][\w.-]*)*$/, "use a path inside the home folder, e.g. bin/backup.sh");

const shared = {
  id: slug,
  title: z.string().min(3).max(60),
  /** "state": the checker inspects the VM. "answer": the learner types an answer. */
  check: z.enum(["state", "answer"]),
  /** Label of the answer box (answer exercises only). */
  answer_label: z.string().min(3).optional(),
  /** The correct answer, used by the tests (answer exercises only). */
  expected_answer: z.string().min(1).optional(),
  /** Files that can be edited in the page's own editor next to the terminal. */
  edit: z.array(homeFile).max(3).default([]),
  /** Show solution.sh once solved. Off when it isn't what the exercise teaches (e.g. cat instead of less). */
  show_solution: z.boolean().default(true),
};

function answerFieldsMatchCheck(meta: { check: string; answer_label?: string; expected_answer?: string }, ctx: z.RefinementCtx) {
  const isAnswer = meta.check === "answer";
  for (const key of ["answer_label", "expected_answer"] as const) {
    if (isAnswer && meta[key] === undefined) {
      ctx.addIssue({ code: "custom", path: [key], message: `required when check is "answer"` });
    }
    if (!isAnswer && meta[key] !== undefined) {
      ctx.addIssue({ code: "custom", path: [key], message: `only allowed when check is "answer"` });
    }
  }
}

export const challengeMetaSchema = z
  .object({
    ...shared,
    /** The part of the course (an id from parts.ts). */
    module: z.enum(PARTS.map((p) => p.id) as [string, ...string[]]),
    /** The single new idea this challenge teaches (shown to learners). */
    concept: z.string().min(3).max(80),
    /** Commands/syntax first introduced here. Later challenges may reuse them. */
    introduces: z.array(z.string().min(1)).max(6),
    /** Commands/syntax introduced by an earlier challenge that this one needs. */
    reuses: z.array(z.string().min(1)).default([]),
  })
  .strict()
  .superRefine(answerFieldsMatchCheck);

export type ChallengeMeta = z.infer<typeof challengeMetaSchema>;

/** The kinds of practice exercises, in the order the practice page shows them. */
export const PRACTICE_KINDS = [
  { id: "drill", title: "Quick drills", summary: "One small task, usually one command line. Good for building speed." },
  { id: "script", title: "Write a script", summary: "A specification to turn into a working script, tried with inputs you don't see." },
  { id: "fix", title: "Fix the machine", summary: "Something is broken. Find out what and repair it, like on a real server." },
] as const;
export type PracticeKind = (typeof PRACTICE_KINDS)[number]["id"];

export const LEVELS = ["Easy", "Medium", "Hard"] as const;

export const PRACTICE_TOPICS = [
  "files", "text", "search", "pipes", "variables", "conditions", "loops", "functions", "arrays", "robust scripts",
  "awk", "sed", "regex", "processes", "permissions", "archives", "disk", "network", "ssh", "json", "scheduling",
] as const;

export const practiceMetaSchema = z
  .object({
    ...shared,
    kind: z.enum(PRACTICE_KINDS.map((k) => k.id) as [PracticeKind, ...PracticeKind[]]),
    level: z.enum(LEVELS),
    topics: z.array(z.enum(PRACTICE_TOPICS)).min(1).max(4),
  })
  .strict()
  .superRefine(answerFieldsMatchCheck);

export type PracticeMeta = z.infer<typeof practiceMetaSchema>;

/** Body sections every course challenge.md must have, in this order. */
export const SECTIONS = ["Story", "Goal", "Hint 1", "Hint 2", "Hint 3", "Explanation"] as const;
/** The same for practice exercises: no story, fewer hints. */
export const PRACTICE_SECTIONS = ["Task", "Hint 1", "Hint 2", "Explanation"] as const;

/** A challenge in lists (the landing page). */
export interface ChallengeSummary {
  id: string;
  order: number;
  title: string;
  module: string;
  concept: string;
}

/** A practice exercise in lists. */
export interface PracticeSummary {
  id: string;
  title: string;
  kind: PracticeKind;
  level: (typeof LEVELS)[number];
  topics: string[];
}

/** What an exercise page gets (no test data). */
export interface CompiledExercise {
  id: string;
  title: string;
  /** Small text above the title: the concept, or the kind and level of practice. */
  eyebrow: string;
  check: "state" | "answer";
  answerLabel?: string;
  edit: string[];
  storyHtml: string;
  goalHtml: string;
  hintsHtml: string[];
  explanationHtml: string;
  /** One way to solve it, shown once solved. */
  solutionHtml?: string;
  setup: string;
  checkScript: string;
}
