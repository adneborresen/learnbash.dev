// The modules made by the Vite plugins in scripts/. The types are written as
// import(...) because an `import` statement with a relative path isn't
// allowed inside `declare module` (it would silently become `any`).

/** Every exercise by id: loads just that one's text and scripts. */
declare module "virtual:exercises" {
  const load: Record<string, () => Promise<{ default: import("./schema.ts").CompiledExercise }>>;
  export default load;
}

/** The course, for lists and navigation. */
declare module "virtual:challenge-index" {
  const challenges: import("./schema.ts").ChallengeSummary[];
  export default challenges;
}

/** The practice exercises, for lists and navigation. */
declare module "virtual:practice-index" {
  const exercises: import("./schema.ts").PracticeSummary[];
  export default exercises;
}

/** The quiz questions. */
declare module "virtual:quiz" {
  const questions: import("./quiz.ts").QuizQuestion[];
  export default questions;
}

/** One question for each part of the course; `topic` is the part's id. */
declare module "virtual:placement" {
  const questions: import("./quiz.ts").QuizQuestion[];
  export default questions;
}

/** Commands and their options, for the command explainer. */
declare module "virtual:command-data" {
  const commands: import("../site/explain.ts").CommandData;
  export default commands;
}

/** Every page of the site, for the search. */
declare module "virtual:search-index" {
  const entries: import("../site/search-rank.ts").SearchEntry[];
  export default entries;
}

declare module "virtual:licenses" {
  const data: import("./licenses.ts").LicensesData;
  export default data;
}
