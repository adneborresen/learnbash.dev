// A real Linux terminal that opens at the bottom of the page: for the examples
// of the documents and for the prompt builder. Its HTML is <!--drawer-->.
import "./drawer.css";
import { showLoadError } from "./load-error.ts";
import type { Machine } from "./machine.ts";
import { stillRunning } from "./still-running.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

export class Drawer {
  readonly element = $("drawer");
  private readonly note = $("drawer-note");
  private readonly setup: string | undefined;
  private machine?: Promise<Machine | undefined>;
  /** Lines are typed one after the other, also when asked for while Linux is loading. */
  private queue: Promise<void> = Promise.resolve();

  /**
   * setup: a script that prepares the machine. openers: the first of them
   * that can be used gets the keyboard focus back when the terminal is closed.
   */
  constructor(setup: string | undefined, ...openers: HTMLElement[]) {
    this.setup = setup;
    $("drawer-close").addEventListener("click", () => {
      this.element.hidden = true;
      document.body.classList.remove("drawer-open");
      // A button that is hidden or off doesn't take it.
      openers.find((o) => (o.focus(), document.activeElement === o));
    });
  }

  /** Undefined if Linux couldn't be loaded; the page says so. */
  open(): Promise<Machine | undefined> {
    this.element.hidden = false;
    document.body.classList.add("drawer-open");
    this.machine ??= this.load().catch((e) => {
      console.error(e);
      showLoadError();
      return undefined;
    });
    return this.machine;
  }

  /** Types this command. The button is off until then; prepare runs just before. */
  type(command: string, button: HTMLButtonElement, prepare?: (machine: Machine) => Promise<unknown>): void {
    const focused = document.activeElement === button;
    button.disabled = true;
    void this.open();
    this.queue = this.queue.then(() => this.run(command, button, focused, prepare));
  }

  private say(text: string) {
    this.note.textContent = text;
  }

  private async load(): Promise<Machine | undefined> {
    const { Machine } = await import("./machine.ts");
    const m = new Machine();
    if (!(await m.load())) return undefined;
    const reset = $<HTMLButtonElement>("drawer-reset");
    const start = async () => {
      reset.disabled = true;
      this.say("");
      try {
        await m.start(this.setup);
        this.say(""); // what was running then has failed now, and said so
      } catch (e) {
        console.error(e);
        this.say("Linux didn't start properly. Press Start over to try again.");
      }
      reset.disabled = false;
    };
    reset.addEventListener("click", () => void start());
    await start();
    return m;
  }

  private async run(command: string, button: HTMLButtonElement, focused: boolean, prepare?: (machine: Machine) => Promise<unknown>) {
    try {
      // Not open(): it may have been closed since.
      const m = await this.machine;
      if (!m?.session) return;
      const busy = await m.session.runningCommand();
      if (busy) {
        this.say(stillRunning(busy));
        m.view.focus();
        return;
      }
      this.say("");
      await prepare?.(m);
      void m.session.typeLines(command);
      m.view.term.scrollToBottom();
    } catch (e) {
      console.error(e);
      this.say("That didn't work. Press Start over to try again.");
    } finally {
      button.disabled = false;
      // Disabling it took the keyboard focus away.
      if (focused && document.activeElement === document.body) button.focus({ preventScroll: true });
    }
  }
}
