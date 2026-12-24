// The editor above the terminal: files in the learner's home folder, kept in
// step with the machine. Changes are saved by themselves shortly after typing
// stops, before the terminal gets the keyboard and before Check. What the
// terminal does to a file shows up here.
import type { VmSession } from "../engine/vm-session.ts";
import { CodeEditor } from "./code-editor.ts";
import { Drafts, isContinued } from "./drafts.ts";
import { syntaxErrorPage } from "./syntax-errors.ts";

const SAVE_AFTER = 700;

interface OpenFile {
  name: string;
  /** What is on the machine; undefined: there is no such file. */
  contents: string | undefined;
  /** The same with \n at the end of every line, as in the text area. */
  saved: string | undefined;
  /** All lines have Windows line endings. A text area can't hold them, so they are put back when it's saved. */
  crlf: boolean;
  /** The text in the editor. */
  text: string;
  tab: HTMLButtonElement;
  problem?: string;
  /** Earlier versions of the text, kept in this browser. */
  drafts?: Drafts;
  /** Those the learner can put back, and which of them is shown now. */
  earlier: string[];
  shown?: number;
}

export interface FileEditorOptions {
  /** Where unsaved work is kept for the next visit, e.g. the exercise's id. */
  draftKey?: string;
  /** The learner has changed the text, here or in the terminal, or put an earlier one back (not: another text was loaded). */
  onEdit?: () => void;
}

/** Text files end with a line break; editors such as nano add it too. */
const withFinalNewline = (text: string) => (text === "" || text.endsWith("\n") ? text : `${text}\n`);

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
  private saving: Promise<string | undefined> = Promise.resolve(undefined);

  constructor(root: HTMLElement, names: string[], options: FileEditorOptions = {}) {
    this.options = options;
    root.classList.add("file-editor");
    root.innerHTML = `<div class="file-bar">
        <div class="file-tabs" role="tablist" aria-label="Files"></div>
        <span class="file-status" role="status"></span>
      </div>
      <p class="file-restore" hidden><span></span> <button type="button" class="put-back"></button> <button type="button" class="dismiss">Close</button></p>
      <div class="file-code" role="tabpanel"></div>
      <p class="file-problem" role="status" hidden></p>
      <div class="keys editor-keys"></div>`;
    const tabs = root.querySelector<HTMLElement>(".file-tabs")!;
    this.status = root.querySelector(".file-status")!;
    this.problem = root.querySelector(".file-problem")!;
    this.restore = root.querySelector(".file-restore")!;
    this.restore.querySelector(".put-back")!.addEventListener("click", () => this.putBack());
    this.restore.querySelector(".dismiss")!.addEventListener("click", () => {
      this.current.earlier = [];
      this.offerEarlier();
      this.editor.textarea.focus();
    });
    this.editor = new CodeEditor(root.querySelector(".file-code")!, () => this.onTyping());
    this.editor.renderKeyBar(root.querySelector(".editor-keys")!);
    this.files = names.map((name) => {
      const tab = document.createElement("button");
      tab.type = "button";
      tab.setAttribute("role", "tab");
      tab.textContent = name;
      const drafts = options.draftKey ? new Drafts(`${options.draftKey}:${name}`, draftStorage()) : undefined;
      const file: OpenFile = { name, contents: undefined, saved: undefined, crlf: false, text: "", tab, drafts, earlier: [] };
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

  /** Puts the cursor into a line (the first one is 1) and shows it. */
  goToLine(line: number): void {
    this.editor.goToLine(line);
  }

  attach(session: VmSession): void {
    this.session = session;
  }

  /** The text of the file that's shown. */
  get text(): string {
    return this.current.text;
  }

  /**
   * Shows the files as they are on the machine after a (re)start. With `keep`, the
   * machine gets what is in the editor instead, also what was typed during the restart.
   */
  async reload(keep = false): Promise<void> {
    clearTimeout(this.timer);
    keep &&= !this.editor.textarea.disabled; // there was nothing in it yet
    for (const file of this.files) {
      const contents = await this.session!.readFile(file.name);
      const { text } = file;
      this.take(file, contents);
      if (keep) file.text = text;
      else this.findEarlier(file);
    }
    this.editor.textarea.disabled = false;
    this.show(this.current);
    if (keep) await this.flush();
  }

  /** The file as it is on the machine. */
  private take(file: OpenFile, contents: string | undefined): void {
    file.contents = contents;
    file.crlf = contents !== undefined && contents.includes("\r\n") && !/(^|[^\r])\n/.test(contents);
    file.saved = contents?.replaceAll("\r\n", "\n");
    file.text = file.saved ?? "";
    file.problem = undefined;
  }

  /** Reads the files again soon, unless they have unsaved changes: a command may have changed them. */
  refreshSoon(delay = 700): void {
    clearTimeout(this.refreshTimer);
    this.refreshTimer = setTimeout(() => void this.refresh().catch(console.error), delay);
  }

  /**
   * Puts another text into the file that's shown. What the learner had written
   * there stays one of the earlier versions, unless this is that very text.
   */
  setText(text: string): void {
    const file = this.current;
    this.editor.value = text;
    file.text = text;
    if (file.drafts?.versions()[0] === text) {
      file.drafts.resume(text);
      file.earlier = [];
    } else this.findEarlier(file);
    this.offerEarlier();
    this.saveSoon();
  }

  /**
   * Saves everything that isn't saved yet. If that fails, the machine still has
   * an earlier text: resolves to a sentence that says so, for whoever wanted to
   * run or check the present one.
   */
  flush(): Promise<string | undefined> {
    clearTimeout(this.timer);
    return (this.saving = this.saving.then(() => this.save()));
  }

  /**
   * Before a file is run: saves it, and shows what a command has done to it in
   * the meantime, so that what runs is what's in the editor. Resolves like flush().
   */
  async sync(): Promise<string | undefined> {
    const failed = await this.flush();
    if (failed === undefined) await this.refresh();
    return failed;
  }

  private async save(): Promise<string | undefined> {
    if (!this.session) return undefined;
    let failed: string | undefined;
    for (const file of this.files) {
      if (!this.isDirty(file)) continue;
      const text = withFinalNewline(file.text);
      this.status.textContent = "Saving…";
      try {
        const contents = file.crlf ? text.replaceAll("\n", "\r\n") : text;
        const { problem } = await this.session.writeFile(file.name, contents);
        file.contents = contents;
        file.saved = text;
        file.problem = problem && `Bash can't read this script yet: ${problem}`;
        this.status.textContent = this.isDirty(file) ? "" : "Saved";
      } catch (e) {
        console.error(e);
        file.problem = `${file.name} couldn't be saved: ${(e as Error).message}`;
        failed ??= file.problem;
        this.status.textContent = "Not saved";
      }
      if (file === this.current) this.showProblem();
    }
    return failed;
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
      const before = file.contents;
      const now = await this.session.readFile(file.name).catch(() => before);
      if (now === before || this.isDirty(file)) continue;
      const { text } = file;
      this.take(file, now);
      // Written with nano or a command: the learner's work as well. But if a command has put
      // something else in its place, what was there is a version of its own, to be put back.
      const lost = !isContinued(text, file.text) && file.drafts?.versions().includes(text);
      if (lost) file.drafts?.close();
      file.drafts?.record(file.text);
      if (lost) {
        file.earlier = file.drafts!.versions().filter((t) => t !== file.text);
        file.shown = undefined;
      }
      if (file === this.current) {
        this.show(file);
        this.options.onEdit?.();
      }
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
    this.offerEarlier();
  }

  private showProblem(): void {
    this.problem.textContent = this.current.problem ?? "";
    const page = syntaxErrorPage(this.current.problem ?? "");
    if (page) this.problem.append(" ", Object.assign(document.createElement("a"), { href: page, textContent: "What does this mean?" }));
    this.problem.hidden = !this.current.problem;
  }

  private onTyping(): void {
    const file = this.current;
    file.text = this.editor.value;
    file.drafts?.record(file.text);
    // Whoever goes on writing in a version that was put back has made the choice.
    if (file.shown !== undefined) file.earlier = [];
    this.offerEarlier();
    this.saveSoon();
    this.options.onEdit?.();
  }

  private saveSoon(): void {
    this.status.textContent = "";
    clearTimeout(this.timer);
    this.timer = setTimeout(() => void this.flush(), SAVE_AFTER);
  }

  /** Another text is in the file now: the learner may want one of the earlier ones back. */
  private findEarlier(file: OpenFile): void {
    file.drafts?.close();
    file.earlier = file.drafts?.versions().filter((text) => text !== file.text) ?? [];
    file.shown = undefined;
  }

  private offerEarlier(): void {
    const { earlier, shown, name } = this.current;
    const left = shown === undefined ? earlier.length : earlier.length - 1;
    this.restore.hidden = left <= 0 || this.editor.textarea.disabled;
    this.restore.querySelector("span")!.textContent =
      shown === undefined ? `You wrote something in ${name} before.` : `This is version ${shown + 1} of ${earlier.length}, the newest first.`;
    this.restore.querySelector(".put-back")!.textContent = shown === undefined ? "Put it back" : "Show the next one";
  }

  private putBack(): void {
    const file = this.current;
    // What was typed since then is a version as well.
    if (file.shown === undefined && !file.earlier.includes(file.text) && file.drafts?.versions().includes(file.text)) file.earlier.push(file.text);
    file.shown = file.shown === undefined ? 0 : (file.shown + 1) % file.earlier.length;
    file.text = file.earlier[file.shown];
    file.drafts?.resume(file.text);
    this.show(file);
    this.options.onEdit?.();
    this.editor.textarea.focus();
    void this.flush();
  }
}
