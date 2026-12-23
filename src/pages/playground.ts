// The playground: a machine to try anything on, with a script editor.
import "../site/common.ts";
import "./playground.css";
import { PLAYGROUND_EXAMPLES, PLAYGROUND_FILE, PLAYGROUND_SETUP } from "../content/playground.ts";
import { FileEditor } from "../site/file-editor.ts";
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
    if (location.hash.startsWith("#script=")) history.replaceState(null, "", location.pathname);
  },
});
const machine = new Machine();
$("term").addEventListener("focusin", () => machine.view.holdInput(editor.flush()));
machine.view.term.onKey(({ domEvent }) => {
  if (domEvent.key === "Enter") editor.refreshSoon();
});

const starting = disableWhile([run, $<HTMLButtonElement>("share"), $<HTMLButtonElement>("reset"), example]);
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

async function openShared() {
  if (!location.hash) return;
  const script = await fromFragment(location.hash);
  if (script === undefined) {
    if (location.hash.startsWith("#script=")) say("The script in this link is damaged: the link may have been cut off.");
    return;
  }
  editor.setText(script);
  $("shared").hidden = false;
}

const session = await machine.load();
if (session) {
  editor.attach(session);
  await start();
  await openShared();
  addEventListener("hashchange", () => void openShared());

  run.addEventListener("click", async () => {
    running(true);
    const started = attempt;
    try {
      await editor.flush();
      const busy = await session.runningCommand();
      if (busy) say(stillRunning(busy));
      else {
        say("");
        session.typeLines(`bash ${PLAYGROUND_FILE}`);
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

  $("share").addEventListener("click", async () => {
    const link = new URL(await toFragment(editor.text), location.href).href;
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
    $("shared").hidden = true;
  });
}
