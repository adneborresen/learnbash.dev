// The documents and the quiz are proven against the real VM, so the site
// can't be wrong about what a command prints:
//   - every example (```run block) of every document is typed into the
//     learner's shell and its output compared with the ```output block,
//   - every quiz question's code is run and must print its right answer.
// Run one document:  npx vitest run tests/docs.test.ts -t commands/grep
// Run one quiz file's topic or question:  ... -t "quiz: Quoting"
// DOCS_SHARD=2/4 tests the 2nd of 4 slices, like CHALLENGE_SHARD.
import { afterAll, beforeAll, describe, expect, test } from "vitest";
import { challengeShard, loadAllExercises } from "../scripts/lib/challenges.ts";
import { CONTENT_DIR, docExamples, docSetup, loadDocs, outputMatches } from "../scripts/lib/docs.ts";
import { createSession, runExample, startChallenge, type NodeSession } from "../scripts/lib/node-vm.ts";
import { loadPlacement, loadQuiz } from "../scripts/lib/quiz.ts";

const { challenges, practice } = loadAllExercises();
const { docs, errors } = loadDocs(CONTENT_DIR, new Set([...challenges, ...practice].map((e) => e.meta.id)));
const quiz = loadQuiz();

let node: NodeSession;
beforeAll(async () => {
  node = await createSession();
});
afterAll(async () => {
  await node?.destroy();
});

test("all documents and quiz questions are valid", () => {
  expect([...errors, ...quiz.errors]).toEqual([]);
});

const withExamples = docs.filter((d) => docExamples(d.body).length > 0);
for (const doc of challengeShard(withExamples, process.env.DOCS_SHARD)) {
  test(`examples of ${doc.kind}/${doc.slug}`, async () => {
    await startChallenge(node, { setup: docSetup(doc) });
    for (const { command, output } of docExamples(doc.body)) {
      const actual = await runExample(node, command);
      if (output === undefined || outputMatches(output, actual)) continue;
      expect(actual.trimEnd(), `what this prints:\n${command}`).toBe(output);
      throw new Error(`only the spaces at the ends of lines differ in the output of:\n${command}`);
    }
  });
}

/** Runs the code as the learner in an empty folder; prints what it prints. */
const asLearner = (code: string) => `rm -rf /tmp/quiz && install -d -o learner /tmp/quiz && cd /tmp/quiz || exit 9
base64 -d > /tmp/quiz.sh <<'B64'
${Buffer.from(code).toString("base64")}
B64
su -s /bin/bash learner -c 'cd /tmp/quiz && bash /tmp/quiz.sh' 2>&1; true`;

const allQuestions = [...quiz.questions, ...loadPlacement().map((q) => ({ ...q, topic: "Where should I start?" }))];
const topics = [...new Set(allQuestions.map((q) => q.topic))];
for (const topic of challengeShard(topics, process.env.DOCS_SHARD)) {
  describe(`quiz: ${topic}`, () => {
    beforeAll(async () => {
      await startChallenge(node);
    });
    for (const q of allQuestions.filter((x) => x.topic === topic)) {
      test(q.id, async () => {
        const r = await node.session.agent.run(asLearner(q.prove ?? q.code));
        expect(r.out.trimEnd()).toBe(q.options[0].trimEnd());
      });
    }
  });
}
