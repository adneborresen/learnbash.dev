// The Linux machine on a page: the terminal with its loading screen and extra
// keys (the <!--terminal--> block of scripts/lib/layout.ts), and starting it.
// Used by the exercise pages, the documents and the playground.
import { TerminalView } from "../engine/terminal-view.ts";
import type { VmSession } from "../engine/vm-session.ts";
import { showLoadError } from "./load-error.ts";
import "./machine.css";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

/** Only on computers: focusing the terminal on a phone would pop up the keyboard. */
export const hasFinePointer = matchMedia("(hover: hover) and (pointer: fine)").matches;

export class Machine {
  readonly view: TerminalView;
  session?: VmSession;

  constructor() {
    this.view = new TerminalView($("term"));
    this.view.renderKeyBar($("keys"));
    this.setUpScreenReader($<HTMLButtonElement>("screen-reader"));
    this.guardCtrlW();
  }

  /**
   * Downloads Linux and prepares the emulator, showing the progress. Resolves
   * to undefined when that failed; the loading screen then says so.
   */
  async load(onDownloaded: () => void = () => {}): Promise<VmSession | undefined> {
    const bar = $<HTMLProgressElement>("loading-progress");
    const text = $("loading-text");
    try {
      const { loadBrowserSession } = await import("../engine/browser-vm.ts");
      const session = await loadBrowserSession({
        onProgress: (loaded, total) => {
          bar.value = loaded / total;
          text.textContent = `Downloading Linux… ${Math.floor((100 * loaded) / total)}%`;
        },
        onDownloaded: () => {
          bar.removeAttribute("value"); // indeterminate while starting
          text.textContent = "Starting Linux…";
          onDownloaded();
        },
      });
      this.view.attach(session);
      if (import.meta.env.DEV) (window as unknown as { lbSession: VmSession }).lbSession = session;
      this.session = session;
      return session;
    } catch (e) {
      console.error(e);
      showLoadError("Linux couldn't be loaded. Check your connection and try again. (It needs a recent browser with WebAssembly and about 200 MB of free memory.)");
      return undefined;
    }
  }

  /**
   * Ctrl+W deletes a word in Bash and closes the tab in a browser, which
   * doesn't let a page take it over. Leaving while Ctrl is held down in the
   * terminal is therefore probably a mistake: the browser asks first.
   */
  private guardCtrlW() {
    let ctrl = false;
    const input = this.view.term.textarea!;
    for (const type of ["keydown", "keyup"] as const) input.addEventListener(type, (e) => (ctrl = e.ctrlKey));
    input.addEventListener("blur", () => (ctrl = false));
    addEventListener("beforeunload", (e) => {
      if (ctrl) e.preventDefault();
    });
  }

  /** xterm.js reads its output to screen readers only when asked: it costs speed. Remembered. */
  private setUpScreenReader(button: HTMLButtonElement) {
    const KEY = "learnbash:screen-reader";
    const set = (on: boolean) => {
      this.view.term.options.screenReaderMode = on;
      button.setAttribute("aria-pressed", String(on));
    };
    let on = false;
    try {
      on = localStorage.getItem(KEY) === "on";
    } catch {
      // Storage is switched off: ask again on the next page.
    }
    set(on);
    button.addEventListener("click", () => {
      on = !on;
      set(on);
      try {
        localStorage.setItem(KEY, on ? "on" : "off");
      } catch {
        // As above.
      }
    });
    this.view.term.textarea?.setAttribute("aria-describedby", "term-help");
  }

  /** Puts the machine back to a fresh state and runs `setup` in it. Throws if that fails. */
  async start(setup: string | undefined, focus = true): Promise<void> {
    await this.session!.start({ setup, rows: this.view.rows, cols: this.view.cols });
    $("loading").hidden = true;
    // Not away from something else the learner has gone to in the meantime.
    if (focus && hasFinePointer && nothingFocused()) this.view.focus();
  }
}

/** A button that throws away work asks for a second click within a few seconds. */
export function confirmClick(button: HTMLButtonElement, action: () => void): void {
  let disarm: ReturnType<typeof setTimeout> | undefined;
  const label = button.textContent!;
  button.addEventListener("click", () => {
    if (!disarm) {
      button.textContent = "Click again to start over";
      disarm = setTimeout(() => {
        button.textContent = label;
        disarm = undefined;
      }, 4000);
      return;
    }
    clearTimeout(disarm);
    disarm = undefined;
    button.textContent = label;
    action();
  });
}

/** The learner isn't in the middle of something: no field or button has the keyboard. */
export const nothingFocused = (): boolean =>
  !document.activeElement || document.activeElement === document.body || document.activeElement.matches(":disabled");

/**
 * Buttons that can't be used for a moment. A button loses the keyboard focus
 * when it's disabled; whoever used it with the keyboard gets it back.
 */
export function disableWhile(buttons: Array<HTMLButtonElement | HTMLSelectElement>): (busy: boolean) => void {
  let focused: HTMLElement | undefined;
  return (busy) => {
    if (busy) focused = buttons.find((b) => b === document.activeElement) ?? focused;
    for (const b of buttons) b.disabled = busy;
    if (busy) return;
    if (nothingFocused()) focused?.focus({ preventScroll: true });
    focused = undefined;
  };
}
