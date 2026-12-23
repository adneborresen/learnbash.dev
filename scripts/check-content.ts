// Validates the content (challenges, practice exercises, documents) and lists
// TODO-REVIEW markers for expert review.
//   node scripts/check-content.ts          validate (exit 1 on errors)
//   node scripts/check-content.ts 6        only report errors about part 6 (challenges/6NN-...)
//   node scripts/check-content.ts --todo   also list TODO-REVIEW markers
import { compileChallenge, compilePractice, findTodoReviews, loadAllExercises } from "./lib/challenges.ts";
import { CONTENT_DIR, docBodyHtml, loadDocs } from "./lib/docs.ts";
import { brokenLinks } from "./lib/links.ts";

const { challenges, practice, errors } = loadAllExercises();
// Render the Markdown exactly as the website build does.
const visible = (where: string, value: unknown) => {
  if (/TODO-REVIEW/.test(JSON.stringify(value))) errors.push(`${where}: a TODO-REVIEW note would be visible to learners (put it inside <!-- -->)`);
};
for (const c of challenges) visible(`challenges/${c.folder}`, compileChallenge(c));
for (const p of practice) visible(p.folder, compilePractice(p));
const { docs, errors: docErrors } = loadDocs(CONTENT_DIR, new Set([...challenges, ...practice].map((e) => e.meta.id)));
errors.push(...docErrors, ...brokenLinks(challenges, practice, docs));
for (const d of docs) visible(`content/${d.kind}/${d.slug}.md`, docBodyHtml(d));

const part = process.argv.slice(2).find((a) => /^\d+$/.test(a));
const shown = part ? errors.filter((e) => new RegExp(`^challenges/${part}\\d\\d-`).test(e)) : errors;
for (const e of shown) console.error(`✘ ${e}`);
console.log(`${challenges.length} valid challenge(s), ${practice.length} practice exercise(s), ${docs.length} document(s), ${shown.length} error(s)`);

if (process.argv.includes("--todo")) {
  const todos = findTodoReviews();
  console.log(`\n${todos.length} TODO-REVIEW marker(s):`);
  for (const t of todos) console.log(`  ${t.file}:${t.line}  ${t.text}`);
}
process.exit(shown.length > 0 ? 1 : 0);
