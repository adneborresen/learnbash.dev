// A small code editor for Bash: a normal text area (so typing, selecting,
// undo, touch keyboards and screen readers work as usual) over the same text
// in colour. Tab indents; Escape and then Tab moves on to the next control.
import { highlightBash } from "./highlight.ts";
import "./code-editor.css";

const INDENT = "  ";
/** Characters that are hard to reach on a phone's keyboard. */
const EDITOR_KEYS = ["Tab", "$", '"', "'", "(", ")", "{", "}", "[", "]", "|", "&", ">", "<", ";", "=", "#", "!", "\\", "/", "-", "*"];

let nextId = 1;

export class CodeEditor {
  readonly textarea: HTMLTextAreaElement;
  private colours: HTMLElement;
  private numbers: HTMLElement;
  private lineCount = 0;
  private leaving = false;
  private onChange: () => void;

  constructor(container: HTMLElement, onChange: () => void) {
    this.onChange = onChange;
    const helpId = `editor-help-${nextId++}`;
    container.classList.add("code-editor");
    container.innerHTML = `<div class="code-numbers" aria-hidden="true"></div>
      <div class="code-area">
        <pre class="code-colours" aria-hidden="true"><code></code></pre>
        <textarea wrap="off" autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false" aria-describedby="${helpId}"></textarea>
      </div>
      <p class="visually-hidden" id="${helpId}">Tab indents. To leave the editor with the keyboard, press Escape and then Tab.</p>`;
    this.textarea = container.querySelector("textarea")!;
    this.colours = container.querySelector(".code-colours")!;
    this.numbers = container.querySelector(".code-numbers")!;
    this.textarea.addEventListener("input", () => {
      this.draw();
      this.onChange();
    });
    this.textarea.addEventListener("scroll", () => this.syncScroll());
    this.textarea.addEventListener("keydown", (e) => this.onKey(e));
    this.textarea.addEventListener("blur", () => (this.leaving = false));
    // A scrollbar can come and go with the size of the window.
    new ResizeObserver(() => this.syncScroll()).observe(this.textarea);
    this.draw();
  }

  get value(): string {
    return this.textarea.value;
  }

  /** Shows another text (this can't be undone with Ctrl+Z). */
  set value(text: string) {
    this.textarea.value = text;
    this.textarea.setSelectionRange(0, 0);
    this.textarea.scrollTop = 0;
    this.draw();
  }

  /** Puts the cursor into a line (the first one is 1), behind its indentation, and marks its number until the text changes. */
  goToLine(line: number): void {
    const lines = this.value.split("\n");
    const at = Math.min(Math.max(line, 1), lines.length) - 1;
    const start = lines.slice(0, at).reduce((sum, l) => sum + l.length + 1, 0);
    this.textarea.focus({ preventScroll: true });
    // Only the cursor: if the line were selected, the next key would replace it.
    const cursor = start + /^\s*/.exec(lines[at])![0].length;
    this.textarea.setSelectionRange(cursor, cursor);
    this.numbers.innerHTML = lines.map((_, i) => (i === at ? `<mark>${i + 1}</mark>` : i + 1)).join("\n");
    this.lineCount = 0; // so that the next change draws the numbers again
    const { lineHeight } = getComputedStyle(this.textarea);
    this.textarea.scrollTop = Math.max(0, at * parseFloat(lineHeight) - this.textarea.clientHeight / 3);
    this.textarea.scrollLeft = 0;
    this.textarea.scrollIntoView({ block: "nearest" });
  }

  set label(text: string) {
    this.textarea.setAttribute("aria-label", text);
  }

  /** Keys for phones, shown like the terminal's. */
  renderKeyBar(container: HTMLElement): void {
    container.setAttribute("role", "toolbar");
    container.setAttribute("aria-label", "Extra keys for the editor");
    for (const key of EDITOR_KEYS) {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = key;
      if (key === "Tab") button.setAttribute("aria-label", "Tab (indent)");
      button.addEventListener("pointerdown", (e) => e.preventDefault()); // keep the keyboard open
      button.addEventListener("click", () => {
        this.textarea.focus();
        if (key === "Tab") this.indent(false);
        else this.insert(key);
      });
      container.append(button);
    }
  }

  private draw(): void {
    const text = this.textarea.value;
    // A final line break needs something after it to take up a line.
    this.colours.firstElementChild!.innerHTML = highlightBash(text) + "\n ";
    const lines = text.split("\n").length;
    if (lines !== this.lineCount) {
      this.lineCount = lines;
      this.numbers.textContent = Array.from({ length: lines }, (_, i) => i + 1).join("\n");
    }
    this.syncScroll();
  }

  private syncScroll(): void {
    // Scrollbars that take up space make the text area's view smaller. The colours and
    // numbers need the same size, or they can't be scrolled as far.
    const { offsetWidth, offsetHeight, clientWidth, clientHeight } = this.textarea;
    this.colours.style.width = `calc(100% - ${offsetWidth - clientWidth}px)`;
    this.colours.style.height = `calc(100% - ${offsetHeight - clientHeight}px)`;
    this.numbers.style.marginBottom = `${offsetHeight - clientHeight}px`;
    this.colours.scrollTop = this.textarea.scrollTop;
    this.colours.scrollLeft = this.textarea.scrollLeft;
    this.numbers.scrollTop = this.textarea.scrollTop;
  }

  /** Types text at the cursor; keeps the browser's undo history. */
  private insert(text: string): void {
    // Deprecated, but the only way to change a text area that Ctrl+Z can undo.
    // (With nothing to insert, browsers disagree on what insertText does.)
    if (text === "" ? document.execCommand?.("delete") : document.execCommand?.("insertText", false, text)) return;
    const { selectionStart, selectionEnd } = this.textarea;
    this.textarea.setRangeText(text, selectionStart, selectionEnd, "end");
    this.textarea.dispatchEvent(new Event("input", { bubbles: true }));
  }

  private onKey(e: KeyboardEvent): void {
    if (e.key === "Escape") {
      this.leaving = true;
      return;
    }
    if (e.key === "Tab" && !e.ctrlKey && !e.metaKey && !e.altKey) {
      if (this.leaving) return; // to the next control
      e.preventDefault();
      this.indent(e.shiftKey);
      return;
    }
    if (e.key !== "Shift") this.leaving = false;
    if (e.key === "Enter" && !e.ctrlKey && !e.metaKey && !e.isComposing) {
      e.preventDefault();
      const line = this.value.slice(0, this.textarea.selectionStart).split("\n").pop()!;
      const deeper = /(\b(then|do|else|in)|[{(])\s*(#.*)?$/.test(line) ? INDENT : "";
      this.insert(`\n${/^\s*/.exec(line)![0]}${deeper}`);
    }
  }

  private indent(back: boolean): void {
    const { selectionStart: start, selectionEnd: end } = this.textarea;
    const text = this.value;
    if (start === end && !back) {
      this.insert(INDENT);
      return;
    }
    const from = text.lastIndexOf("\n", start - 1) + 1;
    const block = text.slice(from, end);
    const changed = back ? block.replace(/^ {1,2}/gm, "") : block.replace(/^(?=.)/gm, INDENT);
    if (changed === block) return;
    this.textarea.setSelectionRange(from, end);
    this.insert(changed);
    if (start !== end) this.textarea.setSelectionRange(from, from + changed.length);
  }
}
