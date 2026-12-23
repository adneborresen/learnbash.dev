/** Every exercise by id: loads just that one's text and scripts. */
declare module "virtual:exercises" {
  import type { CompiledExercise } from "./schema.ts";
  const load: Record<string, () => Promise<{ default: CompiledExercise }>>;
  export default load;
}

/** The course, for lists and navigation. */
declare module "virtual:challenge-index" {
  import type { ChallengeSummary } from "./schema.ts";
  const challenges: ChallengeSummary[];
  export default challenges;
}

/** The practice exercises, for lists and navigation. */
declare module "virtual:practice-index" {
  import type { PracticeSummary } from "./schema.ts";
  const exercises: PracticeSummary[];
  export default exercises;
}

declare module "virtual:licenses" {
  import type { LicensesData } from "./licenses.ts";
  const data: LicensesData;
  export default data;
}
