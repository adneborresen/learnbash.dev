// Vite plugin: `import questions from "virtual:quiz"` (see scripts/lib/quiz.ts).
import type { Plugin } from "vite";
import { compileQuestion, loadQuiz } from "./lib/quiz.ts";

const ID = "virtual:quiz";

export function quizPlugin(): Plugin {
  return {
    name: "learnbash-quiz",
    resolveId: (id) => (id === ID ? "\0" + ID : undefined),
    load(id) {
      if (id !== "\0" + ID) return undefined;
      const { questions, errors } = loadQuiz();
      if (errors.length > 0) this.error(`Invalid quiz:\n  - ${errors.join("\n  - ")}`);
      return `export default ${JSON.stringify(questions.map(compileQuestion))};`;
    },
  };
}
