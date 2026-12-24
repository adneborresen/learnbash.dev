// Vite plugin: `import questions from "virtual:quiz"`, and the questions of
// "Where should I start?" as "virtual:placement" (see scripts/lib/quiz.ts).
import type { Plugin } from "vite";
import { compileQuestion, loadPlacement, loadQuiz } from "./lib/quiz.ts";

const QUIZ = "virtual:quiz";
const PLACEMENT = "virtual:placement";

export function quizPlugin(): Plugin {
  return {
    name: "learnbash-quiz",
    resolveId: (id) => (id === QUIZ || id === PLACEMENT ? "\0" + id : undefined),
    load(id) {
      if (id === "\0" + PLACEMENT) return `export default ${JSON.stringify(loadPlacement().map(compileQuestion))};`;
      if (id !== "\0" + QUIZ) return undefined;
      const { questions, errors } = loadQuiz();
      if (errors.length > 0) this.error(`Invalid quiz:\n  - ${errors.join("\n  - ")}`);
      return `export default ${JSON.stringify(questions.map(compileQuestion))};`;
    },
  };
}
