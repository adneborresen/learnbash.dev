// xterm.js terminal wired to a VmSession, plus an on-screen key bar for
// phones (whose keyboards lack Tab, Ctrl, Esc and arrow keys).
import "@xterm/xterm/css/xterm.css";
import { Terminal, type ITheme } from "@xterm/xterm";
import { FitAddon } from "@xterm/addon-fit";
import type { VmSession } from "./vm-session.ts";

const ESC = String.fromCharCode(27);
const ctrl = (letter: string) => String.fromCharCode(letter.toUpperCase().charCodeAt(0) - 64);

/** Keys shown in the key bar: [label, bytes sent, accessible name, which has to contain the label for people who speak to the page]. */
export const KEY_BAR: Array<[string, string, string]> = [
  ["Tab", "\t", "Tab (complete)"],
  ["Ctrl‑C", ctrl("c"), "Ctrl‑C (stop command)"],
  ["Ctrl‑O", ctrl("o"), "Ctrl‑O (save in nano)"],
  ["Ctrl‑X", ctrl("x"), "Ctrl‑X (exit nano)"],
  ["Esc", ESC, "Esc (leave a mode)"],
  ["↑", `${ESC}[A`, "Up arrow (previous command)"],
  ["↓", `${ESC}[B`, "Down arrow"],
  ["←", `${ESC}[D`, "Left arrow"],
  ["→", `${ESC}[C`, "Right arrow"],
  ["|", "|", "Pipe"],
  ["~", "~", "Tilde"],
  ["/", "/", "Slash"],
  ["-", "-", "Dash"],
  ["*", "*", "Star"],
  [">", ">", "Greater than"],
  ["Ctrl‑D", ctrl("d"), "Ctrl‑D (end of input)"],
  ["Ctrl‑R", ctrl("r"), "Ctrl‑R (search earlier commands)"],
  ["Ctrl‑Z", ctrl("z"), "Ctrl‑Z (pause a command)"],
];

export interface TerminalViewOptions {
  fontSize?: number;
  theme?: ITheme;
}

export class TerminalView {
  readonly term: Terminal;
  private fit = new FitAddon();
  private pending: number[] = [];
  private flushScheduled = false;
  private session?: VmSession;
  /** What was typed while something has to happen first; see holdInput. */
  private held?: string;
  private holds = 0;
  private resizeTimer?: ReturnType<typeof setTimeout>;
  private observer: ResizeObserver;

  constructor(container: HTMLElement, options: TerminalViewOptions = {}) {
    this.term = new Terminal({
      fontFamily: 'ui-monospace, "Cascadia Mono", "SF Mono", Menlo, Consolas, "Liberation Mono", monospace',
      fontSize: options.fontSize ?? 15,
      cursorBlink: true,
      scrollback: 2000,
      theme: options.theme ?? { background: "#0b0d10", foreground: "#e6e6e6", cursor: "#e6e6e6" },
    });
    this.term.loadAddon(this.fit);
    this.term.open(container);
    this.fit.fit();
    this.observer = new ResizeObserver(() => this.refit());
    this.observer.observe(container);
    this.enableTouchScrolling(container);
    // Tab belongs to the shell, so Shift+Tab is the way out with the keyboard.
    this.term.attachCustomKeyEventHandler((e) => {
      if (e.key === "Tab" && e.shiftKey) return false;
      // xterm.js doesn't know this one; nano shows it for "Go To Line".
      if (e.ctrlKey && e.key === "/") {
        if (e.type === "keydown") this.input(String.fromCharCode(31));
        e.preventDefault();
        return false;
      }
      return true;
    });
  }

  /**
   * xterm.js doesn't scroll on touch: a swipe over the terminal does nothing.
   * Swiping scrolls back through earlier output; in full-screen programs
   * (less, nano) it sends arrow keys instead, like a mouse wheel does. At the
   * end of the output the swipe scrolls the page as usual.
   */
  private enableTouchScrolling(container: HTMLElement): void {
    let lastY: number | undefined;
    let leftover = 0;
    container.addEventListener("touchstart", (e) => {
      lastY = e.touches.length === 1 ? e.touches[0].clientY : undefined;
      leftover = 0;
    }, { passive: true, capture: true });
    container.addEventListener("touchmove", (e) => {
      if (lastY === undefined || e.touches.length !== 1) return;
      const y = e.touches[0].clientY;
      const lineHeight = container.clientHeight / this.term.rows;
      leftover += (lastY - y) / lineHeight;
      lastY = y;
      const lines = Math.trunc(leftover);
      if (lines === 0) {
        e.preventDefault();
        return;
      }
      leftover -= lines;
      const buffer = this.term.buffer.active;
      if (buffer.type === "alternate") {
        this.input(this.cursorKey(`${ESC}[${lines < 0 ? "A" : "B"}`).repeat(Math.abs(lines)));
      } else {
        const atTop = buffer.viewportY === 0;
        const atBottom = buffer.viewportY >= buffer.baseY;
        if ((lines < 0 && atTop) || (lines > 0 && atBottom)) return; // let the page scroll
        this.term.scrollLines(lines);
      }
      e.preventDefault();
    }, { passive: false, capture: true });
  }

  get rows(): number {
    return this.term.rows;
  }

  get cols(): number {
    return this.term.cols;
  }

  attach(session: VmSession): void {
    this.session = session;
    session.onOutput((byte) => this.queue(byte));
    session.onReset(() => {
      this.pending = []; // drop output that belongs to the previous attempt
      this.term.reset();
    });
    this.term.onData((data) => this.input(data));
    this.term.onResize(({ rows, cols }) => {
      clearTimeout(this.resizeTimer);
      this.resizeTimer = setTimeout(() => void session.resize(rows, cols).catch(console.error), 150);
    });
  }

  focus(): void {
    this.term.focus();
  }

  /** Some programs, such as less and man, ask the terminal for other codes for the arrow keys, and only know those. */
  private cursorKey(bytes: string): string {
    return this.term.modes.applicationCursorKeysMode && /^.\[[A-D]$/.test(bytes) ? bytes.replace("[", "O") : bytes;
  }

  /** Every key goes this way. */
  private input(data: string): void {
    if (this.held !== undefined) this.held += data;
    else this.session?.sendInput(data);
  }

  /**
   * Keeps what is typed until `ready` settles, but not longer than 5 seconds:
   * the editor's text must be on the machine before a command can use it.
   */
  holdInput(ready: Promise<unknown>): void {
    this.held ??= "";
    this.holds++;
    let done = false;
    const release = () => {
      if (done) return;
      done = true;
      if (--this.holds > 0) return;
      const typed = this.held;
      this.held = undefined;
      if (typed) this.session?.sendInput(typed);
    };
    ready.then(release, release);
    setTimeout(release, 5000);
  }

  /** Builds the on-screen key bar into `container`. */
  renderKeyBar(container: HTMLElement): void {
    container.setAttribute("role", "toolbar");
    container.setAttribute("aria-label", "Extra keys");
    for (const [label, bytes, name] of KEY_BAR) {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = label;
      button.setAttribute("aria-label", name);
      // Keep focus (and the phone keyboard) on the terminal.
      button.addEventListener("pointerdown", (e) => e.preventDefault());
      button.addEventListener("click", () => {
        this.input(this.cursorKey(bytes));
        this.term.focus();
      });
      container.append(button);
    }
  }

  dispose(): void {
    this.observer.disconnect();
    this.term.dispose();
  }

  private refit(): void {
    try {
      this.fit.fit();
    } catch {
      // Container not visible (e.g. display: none); fit again when it is.
    }
  }

  /** Output arrives one byte at a time; hand it to xterm once per frame. */
  private queue(byte: number): void {
    this.pending.push(byte);
    if (this.flushScheduled) return;
    this.flushScheduled = true;
    requestAnimationFrame(() => {
      this.flushScheduled = false;
      const chunk = new Uint8Array(this.pending);
      this.pending = [];
      this.term.write(chunk);
    });
  }
}
