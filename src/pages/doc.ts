// A document: a command, a piece of syntax, an error message or a guide. The
// page itself is static; the Run buttons type an example into a real Linux
// terminal that opens at the bottom of the page.
import "../site/common.ts";
import "./doc.css";
import { showLoadError } from "../site/load-error.ts";
import { stillRunning } from "../site/still-running.ts";
import type { Machine } from "../site/machine.ts";
import { setUpReport } from "./feedback-form.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

const drawer = $("drawer");
const note = $("drawer-note");
const setup = $("main").dataset.setup || undefined;
setUpReport($("main").dataset.doc!);
let machine: Promise<Machine | undefined> | undefined;

const say = (text: string) => (note.textContent = text);

function openTerminal(): Promise<Machine | undefined> {
  drawer.hidden = false;
  document.body.classList.add("drawer-open");
  machine ??= startMachine().catch((e) => {
    console.error(e);
    showLoadError();
    return undefined;
  });
  return machine;
}

async function startMachine(): Promise<Machine | undefined> {
  const { Machine } = await import("../site/machine.ts");
  const m = new Machine();
  if (!(await m.load())) return undefined;
  const reset = $<HTMLButtonElement>("drawer-reset");
  const start = async () => {
    reset.disabled = true;
    say("");
    try {
      await m.start(setup);
      say(""); // what was running then has failed now, and said so
    } catch (e) {
      console.error(e);
      say("Linux didn't start properly. Press Start over to try again.");
    }
    reset.disabled = false;
  };
  reset.addEventListener("click", () => void start());
  await start();
  return m;
}

/** Runs are typed one after the other, also when clicked while Linux is loading. */
let queue: Promise<void> = Promise.resolve();

async function run(command: string, button: HTMLButtonElement) {
  const focused = document.activeElement === button;
  button.disabled = true;
  try {
    const m = await openTerminal();
    if (!m?.session) return;
    const busy = await m.session.runningCommand();
    if (busy) {
      say(stillRunning(busy));
      m.view.focus();
      return;
    }
    say("");
    m.session.typeLines(command);
    m.view.term.scrollToBottom();
  } catch (e) {
    console.error(e);
    say("That didn't work. Press Start over to try again.");
  } finally {
    button.disabled = false;
    // Disabling it took the keyboard focus away.
    if (focused && document.activeElement === document.body) button.focus({ preventScroll: true });
  }
}

for (const button of document.querySelectorAll<HTMLButtonElement>("button.run")) {
  button.addEventListener("click", () => {
    queue = queue.then(() => run(button.dataset.run!, button));
    // Keep the example in view above the terminal.
    requestAnimationFrame(() => {
      const example = button.closest(".example")!;
      if (example.getBoundingClientRect().bottom > drawer.getBoundingClientRect().top) {
        example.scrollIntoView({ block: "center", behavior: "smooth" });
      }
    });
  });
}

// Copy buttons: on every example, and on blocks that can't be run here.
const status = document.createElement("p");
status.className = "visually-hidden";
status.setAttribute("role", "status");
$("main").append(status);
for (const pre of navigator.clipboard ? document.querySelectorAll<HTMLElement>(".doc pre:not(.output, .usage)") : []) {
  let box = pre.closest<HTMLElement>(".example");
  if (!box) {
    box = document.createElement("div");
    box.className = "example";
    pre.replaceWith(box);
    box.append(pre);
  }
  const button = document.createElement("button");
  button.type = "button";
  button.className = "copy";
  button.textContent = "Copy";
  button.addEventListener("click", async () => {
    const done = await navigator.clipboard.writeText(pre.textContent!.trimEnd()).then(() => true, () => false);
    button.textContent = done ? "Copied" : "Failed";
    status.textContent = done ? "Copied" : "The browser didn't allow copying.";
    setTimeout(() => {
      button.textContent = "Copy";
      status.textContent = "";
    }, 1500);
  });
  box.append(button);
}

$("open-terminal").addEventListener("click", (event) => {
  void openTerminal().then((m) => {
    // Loading takes a while: not away from what the learner has gone to since then.
    if ([event.currentTarget, document.body, null].includes(document.activeElement)) m?.view.focus();
  });
});
$("drawer-close").addEventListener("click", () => {
  drawer.hidden = true;
  document.body.classList.remove("drawer-open");
  $("open-terminal").focus();
});
