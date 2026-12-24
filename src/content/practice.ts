// How the practice exercises are grouped. Apart from schema.ts because the
// pages use it too, and they shouldn't load the validation library.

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
