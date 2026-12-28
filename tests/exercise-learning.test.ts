import { expect, test } from "vitest";
import { loadAllExercises } from "../scripts/lib/challenges.ts";
import { loadDocs } from "../scripts/lib/docs.ts";
import { exerciseLearning, learningErrors } from "../scripts/lib/exercise-learning.ts";

const { challenges, practice } = loadAllExercises();
const { docs } = loadDocs();
const all = [...challenges, ...practice];
const exercise = (id: string) => all.find((e) => e.meta.id === id)!;

test("every course and practice exercise has valid learning resources before it is solved", () => {
  expect(learningErrors(challenges, practice, docs)).toEqual([]);
  const pages = new Set(docs.map((d) => d.url));
  for (const e of all) {
    const { learn, review } = exerciseLearning(e, docs);
    const resources = [...learn, ...review];
    expect(resources.length, e.meta.id).toBeGreaterThan(0);
    expect(new Set(resources.map((r) => r.url)).size, `${e.meta.id}: duplicate resources`).toBe(resources.length);
    for (const resource of resources) {
      expect(pages.has(resource.url), `${e.meta.id}: ${resource.url}`).toBe(true);
      expect(resource.title.trim(), e.meta.id).not.toBe("");
      expect(resource.description.trim(), e.meta.id).not.toBe("");
    }
  }
});

test("new commands are taught first, and previously introduced commands remain available for review", () => {
  const first = exerciseLearning(exercise("look-around"), docs);
  expect(first.learn.map((r) => r.url)).toEqual(expect.arrayContaining(["/commands/pwd/", "/commands/ls/"]));

  const next = exerciseLearning(exercise("find-your-desk"), docs);
  expect(next.learn.map((r) => r.url)).toContain("/commands/cd/");
  expect(next.review.map((r) => r.url)).toEqual(expect.arrayContaining(["/commands/pwd/", "/commands/ls/"]));
  expect(next.review.map((r) => r.url)).not.toContain("/commands/cd/");
});

test("projects without new concepts and standalone practice still link to the tools they need", () => {
  const project = exerciseLearning(exercise("log-report"), docs);
  const projectPages = [...project.learn, ...project.review].map((r) => r.url);
  expect(projectPages).toContain("/commands/awk/");
  expect(projectPages.some((url) => url === "/commands/getopts/" || url === "/syntax/getopts/")).toBe(true);
  const drill = exerciseLearning(exercise("sum-a-column"), docs);
  expect(drill.learn.map((r) => r.url)).toContain("/commands/awk/");
});

test("removing a teaching page or introducing an unmapped concept fails content validation", () => {
  expect(learningErrors(challenges, practice, docs.filter((d) => d.url !== "/commands/ls/")).join("\n")).toContain("commands/ls");

  const first = challenges[0];
  const changed = { ...first, meta: { ...first.meta, introduces: [...first.meta.introduces, "unmapped teaching concept"] } };
  expect(learningErrors([changed, ...challenges.slice(1)], practice, docs).join("\n")).toContain("unmapped teaching concept");
});
