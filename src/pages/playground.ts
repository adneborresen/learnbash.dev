// The playground: a machine to try anything on, with a script editor.
import "../site/common.ts";
import "./playground.css";
import { PLAYGROUND_EXAMPLES, PLAYGROUND_FILE, PLAYGROUND_SETUP } from "../content/playground.ts";
import { FileEditor } from "../site/file-editor.ts";
import { confirmClick, Machine } from "../site/machine.ts";
import { fromFragment, toFragment } from "../site/share-link.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const buttons = ["run", "share", "reset", "example"].map((id) => $<HTMLButtonElement>(id));
const say = (text: string) => ($("playground-status").textContent = text);

const editor = new FileEditor($("editor"), [PLAYGROUND_FILE], { draftKey: "playground" });
const machine = new Machine();
$("term").addEventListener("focusin", () => void editor.flush());
machine.view.term.onKey(({ domEvent }) => {
  if (domEvent.key === "Enter") editor.refreshSoon();
});

const setBusy = (busy: boolean) => buttons.forEach((b) => (b.disabled = busy));

async function start() {
  setBusy(true);
  say("");
  try {
    await machine.start(PLAYGROUND_SETUP, false);
    await editor.reload();
  } catch (e) {
    console.error(e);
    say("The Linux machine didn't start properly. Press Reset to try again.");
  }
  setBusy(false);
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

  $("run").addEventListener("click", async () => {
    setBusy(true);
    try {
      await editor.flush();
      const busy = await session.runningCommand();
      if (busy) say(`“${busy}” is still running in the terminal. Stop it with Ctrl+C first.`);
      else {
        say("");
        session.typeLines(`bash ${PLAYGROUND_FILE}`);
        machine.view.term.scrollToBottom();
        machine.view.focus();
      }
    } catch (e) {
      console.error(e);
      say("That didn't work. Press Reset to start over.");
    }
    setBusy(false);
  });

  $("share").addEventListener("click", async () => {
    const fragment = await toFragment(editor.text);
    history.replaceState(null, "", fragment);
    try {
      await navigator.clipboard.writeText(location.href);
      say("Link copied. The whole script is in the link.");
    } catch {
      say("The link is in the address bar now: copy it from there.");
    }
  });

  // Reset keeps the script: it's the machine that starts over.
  confirmClick($<HTMLButtonElement>("reset"), () => {
    const script = editor.text;
    void start().then(() => editor.setText(script));
  });

  const example = $<HTMLSelectElement>("example");
  for (const { title } of PLAYGROUND_EXAMPLES) example.append(new Option(title, title));
  example.addEventListener("change", () => {
    const chosen = PLAYGROUND_EXAMPLES.find((e) => e.title === example.value);
    example.value = "";
    if (!chosen) return;
    editor.setText(chosen.script);
    $("shared").hidden = true;
  });
}
