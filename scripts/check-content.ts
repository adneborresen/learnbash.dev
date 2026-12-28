// Validates the content (challenges, practice exercises, documents) and lists
// TODO-REVIEW markers for expert review.
//   node scripts/check-content.ts          validate (exit 1 on errors)
//   node scripts/check-content.ts 6        only report errors about part 6 (challenges/6NN-...)
//   node scripts/check-content.ts --todo   also list TODO-REVIEW markers
import { compileChallenge, compilePractice, findTodoReviews, loadAllExercises } from "./lib/challenges.ts";
import { CONTENT_DIR, docBodyHtml, loadDocs } from "./lib/docs.ts";
import { brokenLinks } from "./lib/links.ts";
import { learningErrors } from "./lib/exercise-learning.ts";
import { compileQuestion, loadPlacement, loadQuiz } from "./lib/quiz.ts";

const { challenges, practice, errors } = loadAllExercises();
// Render the Markdown exactly as the website build does.
const visible = (where: string, value: unknown) => {
  if (/TODO-REVIEW/.test(JSON.stringify(value))) errors.push(`${where}: a TODO-REVIEW note would be visible to learners (put it inside <!-- -->)`);
};
for (const c of challenges) visible(`challenges/${c.folder}`, compileChallenge(c));
for (const p of practice) visible(p.folder, compilePractice(p));
const { docs, errors: docErrors } = loadDocs(CONTENT_DIR, new Set([...challenges, ...practice].map((e) => e.meta.id)));
const quiz = loadQuiz();
const questions = quiz.questions.map(compileQuestion);
try {
  questions.push(...loadPlacement().map(compileQuestion));
} catch (e) {
  errors.push(`content/placement.yaml: ${(e as Error).message}`);
}
errors.push(...docErrors, ...quiz.errors, ...brokenLinks(challenges, practice, docs, questions), ...learningErrors(challenges, practice, docs));
for (const q of questions) visible(`quiz question ${q.id}`, q);
for (const d of docs) visible(`content/${d.kind}/${d.slug}.md`, docBodyHtml(d));

const part = process.argv.slice(2).find((a) => /^\d+$/.test(a));
// Parts 1 and 2 are numbered 01 to 15 and 16 to 30, later ones 301, 302, ...
const folder = part === "1" ? "(0\\d|1[0-5])" : part === "2" ? "(1[6-9]|2\\d|30)" : `${part}\\d\\d`;
const shown = part ? errors.filter((e) => new RegExp(`^challenges/${folder}-`).test(e)) : errors;
for (const e of shown) console.error(`✘ ${e}`);
console.log(`${challenges.length} valid challenge(s), ${practice.length} practice exercise(s), ${docs.length} document(s), ${shown.length} error(s)`);

if (process.argv.includes("--todo")) {
  const todos = findTodoReviews();
  console.log(`\n${todos.length} TODO-REVIEW marker(s):`);
  for (const t of todos) console.log(`  ${t.file}:${t.line}  ${t.text}`);
}
process.exit(shown.length > 0 ? 1 : 0);
