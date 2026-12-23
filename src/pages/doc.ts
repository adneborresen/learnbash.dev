// A document: a command, a piece of syntax, an error message or a guide. The
// page itself is static; the Run buttons type an example into a real Linux
// terminal that opens at the bottom of the page.
import "../site/common.ts";
import "./doc.css";
import type { Machine } from "../site/machine.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

const drawer = $("drawer");
const note = $("drawer-note");
const setup = $("main").dataset.setup || undefined;
let machine: Promise<Machine | undefined> | undefined;

const say = (text: string) => (note.textContent = text);

function openTerminal(): Promise<Machine | undefined> {
  drawer.hidden = false;
  document.body.classList.add("drawer-open");
  machine ??= startMachine();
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
  button.disabled = true;
  try {
    const m = await openTerminal();
    if (!m?.session) return;
    const busy = await m.session.runningCommand();
    if (busy) {
      say(`“${busy}” is still running. Stop it first with ${["less", "man", "more"].includes(busy) ? "q" : "Ctrl+C"}.`);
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

$("open-terminal").addEventListener("click", () => void openTerminal().then((m) => m?.view.focus()));
$("drawer-close").addEventListener("click", () => {
  drawer.hidden = true;
  document.body.classList.remove("drawer-open");
  $("open-terminal").focus();
});
