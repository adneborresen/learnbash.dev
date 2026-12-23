// The editor above the terminal: files in the learner's home folder, kept in
// step with the machine. Changes are saved by themselves shortly after typing
// stops, before the terminal gets the keyboard and before Check. What the
// terminal does to a file shows up here.
import type { VmSession } from "../engine/vm-session.ts";
import { CodeEditor } from "./code-editor.ts";

const SAVE_AFTER = 700;

interface OpenFile {
  name: string;
  /** The text on the machine; undefined: there is no such file. */
  saved: string | undefined;
  /** The text in the editor. */
  text: string;
  tab: HTMLButtonElement;
  problem?: string;
}

export interface FileEditorOptions {
  /** Where unsaved work is kept for the next visit, e.g. the exercise's id. */
  draftKey?: string;
}

/** Text files end with a line break; editors such as nano add it too. */
const withFinalNewline = (text: string) => (text === "" || text.endsWith("\n") ? text : `${text}\n`);

const DRAFTS = "learnbash:draft:v1:";

function draftStorage(): Storage | undefined {
  try {
    return window.localStorage;
  } catch {
    return undefined;
  }
}

export class FileEditor {
  private editor: CodeEditor;
  private files: OpenFile[];
  private current: OpenFile;
  private session?: VmSession;
  private timer?: ReturnType<typeof setTimeout>;
  private refreshTimer?: ReturnType<typeof setTimeout>;
  private status: HTMLElement;
  private problem: HTMLElement;
  private restore: HTMLElement;
  private options: FileEditorOptions;
  private saving: Promise<void> = Promise.resolve();

  constructor(root: HTMLElement, names: string[], options: FileEditorOptions = {}) {
    this.options = options;
    root.classList.add("file-editor");
    root.innerHTML = `<div class="file-bar">
        <div class="file-tabs" role="tablist" aria-label="Files"></div>
        <span class="file-status" role="status"></span>
      </div>
      <p class="file-restore" hidden>You wrote something here last time. <button type="button">Put it back</button></p>
      <div class="file-code" role="tabpanel"></div>
      <p class="file-problem" role="status" hidden></p>
      <div class="keys editor-keys"></div>`;
    const tabs = root.querySelector<HTMLElement>(".file-tabs")!;
    this.status = root.querySelector(".file-status")!;
    this.problem = root.querySelector(".file-problem")!;
    this.restore = root.querySelector(".file-restore")!;
    this.restore.querySelector("button")!.addEventListener("click", () => this.putBack());
    this.editor = new CodeEditor(root.querySelector(".file-code")!, () => this.onTyping());
    this.editor.renderKeyBar(root.querySelector(".editor-keys")!);
    this.files = names.map((name) => {
      const tab = document.createElement("button");
      tab.type = "button";
      tab.setAttribute("role", "tab");
      tab.textContent = name;
      const file: OpenFile = { name, saved: undefined, text: "", tab };
      tab.addEventListener("click", () => this.show(file));
      tabs.append(tab);
      return file;
    });
    tabs.addEventListener("keydown", (e) => {
      const step = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
      if (!step) return;
      const next = this.files[(this.files.indexOf(this.current) + step + this.files.length) % this.files.length];
      this.show(next);
      next.tab.focus();
    });
    this.editor.textarea.addEventListener("keydown", (e) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "s") {
        e.preventDefault();
        void this.flush();
      }
    });
    this.editor.textarea.addEventListener("focus", () => this.refreshSoon(0));
    this.editor.textarea.disabled = true;
    this.current = this.files[0];
    this.show(this.current);
  }

  attach(session: VmSession): void {
    this.session = session;
  }

  /** The text of the file that's shown. */
  get text(): string {
    return this.current.text;
  }

  /** Shows the files as they are on the machine after a (re)start. */
  async reload(): Promise<void> {
    clearTimeout(this.timer);
    for (const file of this.files) {
      file.saved = await this.session!.readFile(file.name);
      file.text = file.saved ?? "";
      file.problem = undefined;
    }
    this.editor.textarea.disabled = false;
    this.show(this.current);
    this.offerDrafts();
  }

  /** Reads the files again soon, unless they have unsaved changes: a command may have changed them. */
  refreshSoon(delay = 700): void {
    clearTimeout(this.refreshTimer);
    this.refreshTimer = setTimeout(() => void this.refresh().catch(console.error), delay);
  }

  /** Puts text into the file that's shown, as if it was typed. */
  setText(text: string): void {
    this.editor.value = text;
    this.onTyping();
  }

  /** Saves everything that isn't saved yet. */
  flush(): Promise<void> {
    clearTimeout(this.timer);
    return (this.saving = this.saving.then(() => this.save()));
  }

  private async save(): Promise<void> {
    if (!this.session) return;
    for (const file of this.files) {
      if (!this.isDirty(file)) continue;
      const text = withFinalNewline(file.text);
      this.status.textContent = "Saving…";
      try {
        const { problem } = await this.session.writeFile(file.name, text);
        file.saved = text;
        file.problem = problem && `Bash can't read this script yet: ${problem}`;
        this.status.textContent = this.isDirty(file) ? "" : "Saved";
      } catch (e) {
        console.error(e);
        file.problem = `${file.name} couldn't be saved: ${(e as Error).message}`;
        this.status.textContent = "Not saved";
      }
      if (file === this.current) this.showProblem();
    }
  }

  /** An empty text for a file that doesn't exist isn't a change. */
  private isDirty(file: OpenFile): boolean {
    const saved = file.saved ?? "";
    return file.text !== saved && withFinalNewline(file.text) !== saved;
  }

  private async refresh(): Promise<void> {
    if (!this.session) return;
    await this.saving;
    for (const file of this.files) {
      if (this.isDirty(file)) continue;
      const now = await this.session.readFile(file.name).catch(() => file.saved);
      if (now === file.saved || this.isDirty(file)) continue;
      file.saved = now;
      file.text = now ?? "";
      file.problem = undefined;
      if (file === this.current) this.show(file);
    }
  }

  private show(file: OpenFile): void {
    this.current = file;
    for (const f of this.files) {
      f.tab.setAttribute("aria-selected", String(f === file));
      f.tab.tabIndex = f === file ? 0 : -1;
    }
    if (this.editor.value !== file.text) this.editor.value = file.text;
    this.editor.label = `Text of ${file.name}`;
    // Until the machine is ready, nobody knows whether the file is there.
    const missing = !this.editor.textarea.disabled && file.saved === undefined;
    this.editor.textarea.placeholder = missing ? `# ${file.name} doesn't exist yet. Type here to create it.` : "";
    if (!this.isDirty(file)) this.status.textContent = file.saved === undefined ? "" : "Saved";
    this.showProblem();
  }

  private showProblem(): void {
    this.problem.textContent = this.current.problem ?? "";
    this.problem.hidden = !this.current.problem;
  }

  private onTyping(): void {
    this.current.text = this.editor.value;
    this.status.textContent = "";
    this.saveDraft(this.current);
    clearTimeout(this.timer);
    this.timer = setTimeout(() => void this.flush(), SAVE_AFTER);
  }

  // A reload starts a fresh machine, which would lose a script. The text is
  // also kept in this browser, and offered again on the next visit.
  private draftName(file: OpenFile): string {
    return `${DRAFTS}${this.options.draftKey}:${file.name}`;
  }

  private saveDraft(file: OpenFile): void {
    if (!this.options.draftKey) return;
    this.restore.hidden = true;
    try {
      draftStorage()?.setItem(this.draftName(file), file.text);
    } catch {
      // Full or blocked storage: the text just isn't there next time.
    }
  }

  private draft(file: OpenFile): string | undefined {
    if (!this.options.draftKey) return undefined;
    try {
      const text = draftStorage()?.getItem(this.draftName(file));
      return text && text !== file.text ? text : undefined;
    } catch {
      return undefined;
    }
  }

  private offerDrafts(): void {
    this.restore.hidden = !this.files.some((f) => this.draft(f) !== undefined);
  }

  private putBack(): void {
    for (const file of this.files) file.text = this.draft(file) ?? file.text;
    this.restore.hidden = true;
    this.show(this.current);
    this.editor.textarea.focus();
    void this.flush();
  }
}
