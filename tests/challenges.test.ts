// Every exercise (the course in challenges/ and the ones in practice/) is
// proven against the real VM before it can be published:
//   1. the untouched starting state does NOT pass the checker,
//   2. the reference solution, typed into the learner's shell, passes,
//   3. alternative solutions in accepted/ pass and attempts in wrong/ fail,
//   4. setup is deterministic (same files every time).
// Run one challenge:  npx vitest run tests/challenges.test.ts -t 01-look-around
// Run a whole part:   npx vitest run tests/challenges.test.ts -t "^6\\d\\d-"
// Practice exercises: npx vitest run tests/challenges.test.ts -t practice/count-words
//
// One emulated machine needs hours for all of them, so CI runs this
// file in several jobs at once (.github/workflows/ci.yml), each with its own
// slice: CHALLENGE_SHARD=2/4 tests the 2nd of 4 slices. Without the variable,
// as in `npm test`, every challenge is tested.
import { afterAll, beforeAll, describe, expect, test } from "vitest";
import { challengeShard, loadAllExercises, type LoadedChallenge, type LoadedPractice } from "../scripts/lib/challenges.ts";
import { createSession, startChallenge, typeCommand, type NodeSession } from "../scripts/lib/node-vm.ts";

const { challenges, practice, errors } = loadAllExercises();
const exercises: Array<LoadedChallenge | LoadedPractice> = [...challenges, ...practice];

let node: NodeSession;
beforeAll(async () => {
  node = await createSession();
});
afterAll(async () => {
  await node?.destroy();
});

test("all challenges are valid", () => {
  expect(errors).toEqual([]);
});

async function start(c: LoadedChallenge | LoadedPractice) {
  await startChallenge(node, { setup: c.setup });
}

async function typeAll(commands: string[]): Promise<string> {
  let output = "";
  for (const line of commands) output += (await typeCommand(node, line)).output;
  return output;
}

// Fingerprint of the learner's files (names, types, permissions, contents).
const FINGERPRINT = `cd /home/learner && find . -printf '%y %m %u %p\\n' | LC_ALL=C sort | sha256sum
find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum | sha256sum`;

for (const c of challengeShard(exercises, process.env.CHALLENGE_SHARD)) {
  describe(c.folder, () => {
    // Started once like on the website; every attempt begins with that machine.
    let prepared: ArrayBuffer | undefined;
    beforeAll(async () => {
      await start(c);
      prepared = await node.save();
    });
    afterAll(() => {
      prepared = undefined; // about 75 MB each
    });
    const freshMachine = () => node.restore(prepared!);

    test("the starting state does not pass", async () => {
      const r = await node.session.check(c.check, "");
      expect(r.passed, `checker passed without the learner doing anything: ${r.output}`).toBe(false);
    });

    test("the reference solution passes", async () => {
      await freshMachine();
      const output = await typeAll(c.solution);
      const answer = c.meta.expected_answer ?? "";
      if (c.meta.check === "answer") {
        // The solution's commands must actually reveal the answer.
        expect(output, "the solution's output should show the expected answer").toContain(answer);
      }
      const r = await node.session.check(c.check, answer);
      expect(r.passed, `checker said: ${r.output}`).toBe(true);
      expect(r.message.trim(), "the checker should print a message for the learner").not.toBe("");
    });

    if (c.meta.check === "answer") {
      test("the expected answer passes with stray spaces around it", async () => {
        await freshMachine();
        const r = await node.session.check(c.check, `  ${c.meta.expected_answer}  \n`);
        expect(r.passed, `checker said: ${r.output}`).toBe(true);
      });
    }

    for (const [kind, attempts, expected] of [["accepted", c.accepted, true], ["wrong", c.wrong, false]] as const) {
      for (const attempt of attempts) {
        test(`${kind} attempt "${attempt.name}" ${expected ? "passes" : "fails"}`, async () => {
          await freshMachine();
          await typeAll(attempt.commands);
          const r = await node.session.check(c.check, attempt.answer ?? "");
          expect(r.passed, `checker misclassified ${kind} attempt: ${r.output}`).toBe(expected);
          expect(r.message.trim(), "the checker should give feedback").not.toBe("");
        });
      }
    }

    test("setup is deterministic", async () => {
      await freshMachine();
      const a = await node.session.agent.run(FINGERPRINT);
      await start(c);
      const b = await node.session.agent.run(FINGERPRINT);
      expect(a.code).toBe(0);
      expect(b.out).toBe(a.out);
    });
  });
}
