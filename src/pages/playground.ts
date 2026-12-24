// The playground: a machine to try anything on, with a script editor.
import "../site/common.ts";
import "./playground.css";
import { PLAYGROUND_EXAMPLES, PLAYGROUND_FILE, PLAYGROUND_RUN, PLAYGROUND_SETUP } from "../content/playground.ts";
import { FileEditor } from "../site/file-editor.ts";
import type { ScriptHint } from "../site/script-hints.ts";
import { stillRunning } from "../site/still-running.ts";
import { confirmClick, disableWhile, Machine } from "../site/machine.ts";
import { fromFragment, toFragment } from "../site/share-link.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const example = $<HTMLSelectElement>("example");
const run = $<HTMLButtonElement>("run");
const say = (text: string) => ($("playground-status").textContent = text);

const editor = new FileEditor($("editor"), [PLAYGROUND_FILE], {
  draftKey: "playground",
  onEdit() {
    // The text isn't the one from the list or the link any more. With the link still
    // in the address bar, a reload would show that one instead of the learner's.
    example.value = "";
    hideHints();
    if (location.hash.startsWith("#script=")) history.replaceState(null, "", location.pathname);
  },
});
const machine = new Machine();
$("term").addEventListener("focusin", () => machine.view.holdInput(editor.flush()));
machine.view.term.onKey(({ domEvent }) => {
  if (domEvent.key === "Enter") editor.refreshSoon();
});

const starting = disableWhile([run, $<HTMLButtonElement>("look"), $<HTMLButtonElement>("share"), $<HTMLButtonElement>("reset"), example]);
// Reset stays available while the script is saved: it's the way out when the machine hangs.
const running = disableWhile([run]);
starting(true);
let attempt = 0;

async function start() {
  attempt++;
  starting(true);
  say("");
  try {
    await machine.start(PLAYGROUND_SETUP, false);
    say("");
    await editor.reload();
  } catch (e) {
    console.error(e);
    say("The Linux machine didn't start properly. Press Reset to try again.");
  }
  starting(false);
}

const LABELS: Record<ScriptHint["kind"], string> = { danger: "Careful:", mistake: "Probably a mistake:", tip: "Better:" };

/** The hints belong to the text as it was: they go away when it changes. */
function hideHints() {
  $("hints").hidden = true;
}

/** It knows hundreds of commands: loaded after the machine has started, not before. */
const loadHints = () => import("../site/script-hints.ts");

async function showHints() {
  let hints: ScriptHint[];
  try {
    hints = (await loadHints()).scriptHints(editor.text);
  } catch (e) {
    console.error(e);
    return say("This part of the page couldn't be loaded. Check your connection, and try again.");
  }
  const { length } = hints;
  $("hints-title").textContent = editor.text.trim() === "" ? "The script is empty." : length === 0 ? "No common mistakes found." : length === 1 ? "One thing to look at" : `${length} things to look at`;
  $("hints-list").replaceChildren(...hints.map(({ lines, kind, text, url }) => {
    const item = document.createElement("li");
    item.className = kind;
    const where = document.createElement("span");
    where.className = "lines";
    where.append(lines.length > 1 ? "Lines " : "Line ");
    lines.forEach((line, i) => {
      const button = Object.assign(document.createElement("button"), { type: "button", textContent: String(line) });
      button.setAttribute("aria-label", `Go to line ${line}`);
      button.addEventListener("click", () => editor.goToLine(line));
      where.append(...(i > 0 ? [", ", button] : [button]));
    });
    const p = document.createElement("p");
    p.append(Object.assign(document.createElement("strong"), { textContent: LABELS[kind] }), " ");
    // Code stands between ‹ and ›.
    text.split(/[‹›]/).forEach((piece, i) => p.append(i % 2 ? Object.assign(document.createElement("code"), { textContent: piece }) : piece));
    if (url) p.append(" ", Object.assign(document.createElement("a"), { href: url, textContent: "More about it" }));
    item.append(where, p);
    return item;
  }));
  $("hints").hidden = false;
  $("hints-title").focus();
}

async function openShared() {
  if (!location.hash) return;
  const script = await fromFragment(location.hash);
  if (script === undefined) {
    if (location.hash.startsWith("#script=")) say("The script in this link is damaged: the link may have been cut off.");
    return;
  }
  editor.setText(script);
  hideHints();
  $("shared").hidden = false;
}

const session = await machine.load();
if (session) {
  editor.attach(session);
  await start();
  loadHints().catch(() => undefined); // tried again when it's needed
  await openShared();
  addEventListener("hashchange", () => void openShared());

  run.addEventListener("click", async () => {
    running(true);
    const started = attempt;
    try {
      const failed = await editor.sync();
      const busy = failed === undefined ? await session.runningCommand() : undefined;
      if (started !== attempt) return; // Reset was pressed in the meantime
      if (failed !== undefined) say(`${failed}. It wasn't run: the machine still has the text from before.`);
      else if (busy) say(stillRunning(busy));
      else {
        say("");
        session.typeLines(PLAYGROUND_RUN);
        editor.refreshSoon(); // the script, or a command in the background, may change the file
        machine.view.term.scrollToBottom();
        machine.view.focus();
      }
    } catch (e) {
      if (started !== attempt) return; // Reset was pressed in the meantime
      console.error(e);
      say("That didn't work. Press Reset to start over.");
    }
    if (started === attempt) running(false);
  });

  $("look").addEventListener("click", () => {
    void showHints();
    void editor.flush(); // Bash's own opinion about it appears below the text
  });

  $("share").addEventListener("click", async () => {
    const fragment = await toFragment(editor.text);
    if (fragment === undefined) return say("This script is too long for a link. Links work for scripts of up to 50 KB.");
    const link = new URL(fragment, location.href).href;
    try {
      await navigator.clipboard.writeText(link);
      say("Link copied. The whole script is in the link.");
    } catch {
      history.replaceState(null, "", link);
      say("The link is in the address bar now: copy it from there.");
    }
  });

  // Reset keeps the script: it's the machine that starts over.
  confirmClick($<HTMLButtonElement>("reset"), () => {
    const script = editor.text;
    void start().then(() => editor.setText(script));
  });

  for (const { title } of PLAYGROUND_EXAMPLES) example.append(new Option(title, title));
  example.addEventListener("change", () => {
    const chosen = PLAYGROUND_EXAMPLES.find((e) => e.title === example.value);
    if (!chosen) return;
    editor.setText(chosen.script);
    hideHints();
    $("shared").hidden = true;
  });
}
