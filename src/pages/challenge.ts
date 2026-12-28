// An exercise page: /challenges/<id>/ (the course) or /practice/<id>/. Shows
// the text right away, loads the Linux VM in the background, then lets the
// learner work and Check.
import "../site/common.ts";
import "./challenge.css";
import challenges from "virtual:challenge-index";
import practice from "virtual:practice-index";
import exercises from "virtual:exercises";
import { PARTS } from "../content/parts.ts";
import { PRACTICE_KINDS } from "../content/practice.ts";
import type { CompiledExercise } from "../content/schema.ts";
import { setUpFeedback } from "./feedback-form.ts";
import { reportUsage } from "./usage-report.ts";
import { SetupError } from "../engine/vm-session.ts";
import { FileEditor } from "../site/file-editor.ts";
import { showLoadError } from "../site/load-error.ts";
import { confirmClick, disableWhile, Machine } from "../site/machine.ts";
import { ProgressStore } from "../site/progress.ts";
import { learningHtml } from "../site/exercise-learning.ts";
import { challengeIdFromPath, challengeUrl, HOME_URL, PRACTICE_URL, practiceIdFromPath, practiceUrl } from "../site/routes.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

const progress = new ProgressStore();

interface PageLink {
  title: string;
  url: string;
}

/** Where an exercise is in the course or the practice list. */
interface Place {
  id: string;
  position: string;
  above: string;
  prev?: PageLink;
  next?: PageLink;
  /** The button once it's solved. */
  after: { text: string; url: string };
}

function placeInCourse(id: string): Place | undefined {
  const index = challenges.findIndex((c) => c.id === id);
  if (index < 0) return undefined;
  const link = (i: number): PageLink | undefined => challenges[i] && { title: challenges[i].title, url: challengeUrl(challenges[i].id) };
  const { module } = challenges[index];
  const part = PARTS.findIndex((p) => p.id === module);
  const inPart = challenges.filter((c) => c.module === module);
  const next = link(index + 1);
  return {
    id,
    position: `Part ${part + 1} · ${inPart.findIndex((c) => c.id === id) + 1} of ${inPart.length}`,
    above: `${HOME_URL}#part-${part + 1}`,
    prev: link(index - 1),
    next,
    after: next ? { text: `Next: ${next.title} →`, url: next.url } : { text: "See all challenges →", url: HOME_URL },
  };
}

function placeInPractice(id: string): Place | undefined {
  const exercise = practice.find((e) => e.id === id);
  if (!exercise) return undefined;
  const same = practice.filter((e) => e.kind === exercise.kind);
  const index = same.indexOf(exercise);
  const link = (i: number): PageLink | undefined => same[i] && { title: same[i].title, url: practiceUrl(same[i].id) };
  // After solving: the next one of this kind that isn't solved yet.
  const open = [...same.slice(index + 1), ...same.slice(0, index)].find((e) => !progress.isSolved(e.id));
  return {
    id,
    position: `${PRACTICE_KINDS.find((k) => k.id === exercise.kind)!.title} · ${index + 1} of ${same.length}`,
    above: `${PRACTICE_URL}#${exercise.kind}`,
    prev: link(index - 1),
    next: link(index + 1),
    after: open ? { text: `Next: ${open.title} →`, url: practiceUrl(open.id) } : { text: "See all practice exercises →", url: PRACTICE_URL },
  };
}

const courseId = challengeIdFromPath(location.pathname);
const practiceId = practiceIdFromPath(location.pathname);
const place = courseId ? placeInCourse(courseId) : practiceId ? placeInPractice(practiceId) : undefined;

if (place) {
  void runExercise(place);
} else {
  $("main").hidden = $("page-bar").hidden = true;
  $("not-found").hidden = false;
  document.title = "Challenge not found · learnbash.dev";
}

async function runExercise(place: Place) {
  const { id } = place;
  reportUsage(id, "opened");
  renderPlace(place);
  const machine = new Machine();
  // Linux is a large download: it doesn't wait for the text, or the other way round.
  let downloaded = false;
  const loading = machine.load(() => {
    downloaded = true;
    reportUsage(id, "downloaded");
  });
  const loaded = await exercises[id]().catch((error) => void console.error(error));
  if (!loaded) {
    void loading.then(() => showLoadError("The exercise couldn't be loaded. Check your connection and try again."));
    return;
  }
  const e = loaded.default;
  renderText(e);
  setUpHints(e);
  let lastCheck = "";
  setUpFeedback(id, () => ({ hints: progress.hintsShown(id), lastCheck }));

  const check = $<HTMLButtonElement>("check");
  const reset = $<HTMLButtonElement>("reset");
  const answer = $<HTMLInputElement>("answer");
  let editor: FileEditor | undefined;
  if (e.edit.length > 0) {
    $("workspace").classList.add("with-editor");
    $("editor").hidden = false;
    editor = new FileEditor($("editor"), e.edit, { draftKey: id });
    // What's typed in the editor is on the machine before a command can use it.
    $("term").addEventListener("focusin", () => machine.view.holdInput(editor!.flush()));
    machine.view.term.onKey(({ domEvent }) => {
      if (domEvent.key === "Enter") editor!.refreshSoon();
    });
  }

  // Reset stays available during a check: it's the way out when the machine hangs.
  const checking = disableWhile([check]);
  const starting = disableWhile([check, reset]);
  starting(true);
  let attempt = 0;

  const feedback = (text: string, kind: "" | "pass" | "fail" = "") => {
    const el = $("feedback");
    el.textContent = text;
    el.className = `feedback ${kind}`.trim();
    if (kind) lastCheck = text;
  };

  function showSolved(justNow: boolean) {
    const box = $("solved");
    box.hidden = false;
    $<HTMLDetailsElement>("explanation-box").open = justNow;
    if (justNow) box.scrollIntoView({ block: "nearest", behavior: "smooth" });
  }
  if (progress.isSolved(id)) showSolved(false);
  addEventListener("pageshow", (event) => {
    if (event.persisted) progress.reload(); // back from the browser's memory, perhaps hours later
  });

  // Counted once per visit, in order: opened, downloaded, started. A visit that
  // stops in between without an error (the tab was closed, or the phone ran out
  // of memory) shows up as the difference between two of these counts.
  let started = false;
  async function start() {
    starting(true);
    attempt++;
    try {
      await machine.start(e.setup, !editor);
      if (!started) reportUsage(id, "started");
      started = true;
      await editor?.reload();
    } catch (err) {
      console.error(err);
      if (!started) reportUsage(id, "start-failed");
      feedback(
        err instanceof SetupError
          ? "This challenge couldn't be prepared. Press Reset to try again."
          : "The Linux machine didn't start properly. Press Reset to try again.",
        "fail",
      );
    } finally {
      starting(false);
    }
  }

  const session = await loading;
  if (!session) {
    reportUsage(id, downloaded ? "start-failed" : "load-failed");
    return;
  }
  editor?.attach(session);
  await start();

  $("check-form").addEventListener("submit", async (event) => {
    event.preventDefault();
    if (check.disabled) return;
    checking(true);
    const checked = attempt;
    feedback("Checking…");
    reportUsage(id, "checked");
    try {
      const failed = await editor?.flush();
      if (checked !== attempt) return;
      if (failed !== undefined) return feedback(`${failed}. Nothing was checked: the machine doesn't have this text yet.`, "fail");
      const r = await session.check(e.checkScript, answer.value.trim());
      if (checked !== attempt) return;
      if (r.passed) {
        feedback(r.message || "Correct!", "pass");
        if (!progress.isSolved(id)) reportUsage(id, "solved");
        progress.markSolved(id);
        showSolved(true);
      } else {
        feedback(r.message || "Not yet. Have another look.", "fail");
      }
    } catch (err) {
      if (checked !== attempt) return; // Reset was pressed in the meantime
      console.error(err);
      feedback("The check didn't finish. If the terminal seems stuck, press Reset.", "fail");
    } finally {
      if (checked === attempt) {
        checking(false);
        editor?.refreshSoon(0);
      }
    }
  });

  // Reset throws away the learner's work, so it asks for a second click.
  confirmClick(reset, () => {
    feedback("");
    reportUsage(id, "reset");
    void start();
  });
}

function renderPlace(place: Place) {
  const position = $<HTMLAnchorElement>("position");
  position.textContent = place.position;
  position.href = place.above;
  for (const [linkId, target] of [["prev", place.prev], ["next", place.next]] as const) {
    if (!target) continue;
    const a = $<HTMLAnchorElement>(linkId);
    a.href = target.url;
    a.title = target.title;
    a.hidden = false;
  }
  const after = $<HTMLAnchorElement>("solved-next");
  after.href = place.after.url;
  after.textContent = place.after.text;
}

function renderText(e: CompiledExercise) {
  document.title = `${e.title} · learnbash.dev`;
  $("concept").textContent = e.eyebrow;
  $("title").textContent = e.title;
  // Trusted HTML: compiled from the repo's Markdown at build time.
  $("story").innerHTML = e.storyHtml;
  const learning = learningHtml(e.learning);
  // Keep an already-open review section when the static page is hydrated.
  const reviewOpen = $("learning").querySelector("details")?.open;
  if ($("learning").innerHTML !== learning) {
    $("learning").innerHTML = learning;
    const review = $("learning").querySelector("details");
    if (review && reviewOpen) review.open = true;
  }
  $("goal").innerHTML = e.goalHtml;
  $("explanation").innerHTML = e.explanationHtml;
  if (e.solutionHtml) {
    $("solution-box").hidden = false;
    $("solution").innerHTML = e.solutionHtml;
  }
  if (e.lookUp.length > 0) {
    const links = e.lookUp.flatMap(({ title, url }, i) => {
      const a = Object.assign(document.createElement("a"), { href: url, textContent: title });
      return i > 0 ? [", ", a] : [a];
    });
    $("look-up").hidden = false;
    $("look-up").replaceChildren("Look it up: ", ...links);
  }
  if (e.check === "answer") {
    $("answer-row").hidden = false;
    $("answer-label").textContent = e.answerLabel ?? "Answer";
  }
}

/** Hints open one at a time; how many were opened is remembered. */
function setUpHints(e: CompiledExercise) {
  const list = $("hint-list");
  const button = $<HTMLButtonElement>("hint-button");
  const total = e.hintsHtml.length;
  const update = () => {
    const shown = progress.hintsShown(e.id);
    while (list.children.length < Math.min(shown, total)) {
      const li = document.createElement("li");
      li.className = "prose";
      li.innerHTML = e.hintsHtml[list.children.length];
      list.append(li);
    }
    button.hidden = shown >= total;
    button.textContent = shown === 0 ? `Show a hint (1 of ${total})` : `Show hint ${shown + 1} of ${total}`;
  };
  button.addEventListener("click", () => {
    const shown = Math.min(total, progress.hintsShown(e.id) + 1);
    if (shown > progress.hintsShown(e.id) && shown <= 3) reportUsage(e.id, `hint-${shown as 1 | 2 | 3}`);
    progress.setHintsShown(e.id, shown);
    update();
    (list.lastElementChild as HTMLElement | null)?.scrollIntoView({ block: "nearest" });
  });
  update();
}
