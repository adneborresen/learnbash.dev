// Runs the learnbash VM headlessly in Node (build scripts and tests).
import fs from "node:fs";
import path from "node:path";
import v8 from "node:v8";
import { V86 } from "v86";
import { AgentClient } from "../../src/engine/agent-client.ts";
import { VmSession, type StartOptions, type V86Like } from "../../src/engine/vm-session.ts";
import { ROOT } from "./paths.ts";

// v86 translates the guest's code to many small WebAssembly modules, again
// after every restore. By default V8 also optimises them, which costs three
// times the processor time of everything else in these short runs.
v8.setFlagsFromString("--liftoff-only");

export { ROOT };
export const IMAGE_DIR = path.join(ROOT, "build/image");
export const STATE_DIR = path.join(ROOT, "build/state");
export const STATE_FILE = path.join(STATE_DIR, "state.bin.zst");
export const VM_CONFIG: { memoryMB: number; cmdline: string } = JSON.parse(
  fs.readFileSync(path.join(ROOT, "image/vm-config.json"), "utf8"),
);

function image(file: string): { buffer: ArrayBuffer } {
  const b = fs.readFileSync(file);
  return { buffer: b.buffer.slice(b.byteOffset, b.byteOffset + b.byteLength) };
}

/** Collects text written to the terminal and lets callers wait for output. */
export class SerialText {
  text = "";
  private waiters: Array<() => void> = [];

  constructor(subscribe: (listener: (byte: number) => void) => void) {
    subscribe((b) => {
      this.text += String.fromCharCode(b);
      for (const w of [...this.waiters]) w();
    });
  }

  /** Waits until `needle` appears in output produced after this call. */
  waitFor(needle: string | RegExp, timeoutMs = 30000): Promise<string> {
    const start = this.text.length;
    return new Promise((resolve, reject) => {
      const check = () => {
        const tail = this.text.slice(start);
        const hit = typeof needle === "string" ? tail.includes(needle) : needle.test(tail);
        if (!hit) return;
        done();
        resolve(tail);
      };
      const done = () => {
        clearTimeout(timer);
        this.waiters = this.waiters.filter((w) => w !== check);
      };
      const timer = setTimeout(() => {
        done();
        reject(new Error(`timed out waiting for ${needle}; last output: ${JSON.stringify(this.text.slice(-300))}`));
      }, timeoutMs);
      this.waiters.push(check);
    });
  }
}

function createV86(extra: Record<string, unknown>): V86 {
  return new V86({
    wasm_path: path.join(ROOT, "node_modules/v86/build/v86.wasm"),
    bios: image(path.join(ROOT, "image/bios/seabios.bin")),
    vga_bios: image(path.join(ROOT, "image/bios/vgabios.bin")),
    memory_size: VM_CONFIG.memoryMB * 1024 * 1024,
    uart1: true,
    autostart: true,
    disable_speaker: true,
    disable_keyboard: true,
    disable_mouse: true,
    ...extra,
  });
}

/** Cold-boots the kernel + initramfs (only used to create the snapshot). */
export function bootFromImage() {
  const vm = createV86({
    bzimage: image(path.join(IMAGE_DIR, "vmlinuz")),
    initrd: image(path.join(IMAGE_DIR, "initrd.gz")),
    cmdline: VM_CONFIG.cmdline,
  });
  return {
    vm,
    terminal: new SerialText((l) => vm.add_listener("serial0-output-byte", l)),
    agent: new AgentClient(vm),
    destroy: () => vm.destroy(),
  };
}

export interface NodeSession {
  session: VmSession;
  terminal: SerialText;
  /** The machine as it is now, to go back to with restore(). It must be idle at the prompt. */
  save(): Promise<ArrayBuffer>;
  /** Puts back a saved machine. Much cheaper than startChallenge(), which decompresses and runs the setup. */
  restore(saved: ArrayBuffer): Promise<void>;
  destroy(): Promise<void>;
}

/**
 * Works around a mistake in v86's set_tsc(), which restore_state() uses to put
 * back the processor's clock: it computes the new offset from the time since
 * the last restore instead of the real one. Every second restore the clock
 * would be behind what the kernel has seen, and Linux stands still until it
 * has caught up: sleep and timeout never end. Setting the clock to the time it
 * shows makes the old offset 0, and the next restore is right. (The website
 * isn't affected: VmSession.start() sets the date, which makes the kernel
 * accept the clock as it is.)
 */
function resetClockOffset(vm: V86) {
  const { cpu } = (vm as unknown as { v86: { cpu: { store_current_tsc(): void; set_tsc(low: number, high: number): void; current_tsc: Uint32Array } } }).v86;
  cpu.store_current_tsc();
  cpu.set_tsc(cpu.current_tsc[0], cpu.current_tsc[1]);
}

/** Creates a VM session from the saved snapshot, exactly like the website. */
export async function createSession(): Promise<NodeSession> {
  const manifest = JSON.parse(fs.readFileSync(path.join(STATE_DIR, "manifest.json"), "utf8"));
  const vm = createV86({});
  await new Promise<void>((resolve) => vm.add_listener("emulator-ready", () => resolve()));
  const session = new VmSession(vm as unknown as V86Like, {
    zst: new Uint8Array(fs.readFileSync(STATE_FILE)),
    rawSize: manifest.sizes.stateRaw,
  });
  const terminal = new SerialText((l) => session.onOutput(l));
  return {
    session,
    terminal,
    save: async () => (await vm.save_state()) as ArrayBuffer,
    restore: async (saved) => {
      resetClockOffset(vm);
      await vm.restore_state(saved);
    },
    destroy: () => session.destroy(),
  };
}

/** (Re)starts a challenge and waits until the learner's prompt is visible. */
export async function startChallenge(node: NodeSession, options: StartOptions = {}): Promise<void> {
  const prompt = node.terminal.waitFor("$ ", 20000);
  await node.session.start(options);
  await prompt;
}

/** createSession() + startChallenge(). */
export async function startSession(options: StartOptions = {}): Promise<NodeSession> {
  const node = await createSession();
  await startChallenge(node, options);
  return node;
}

/** Removes terminal control sequences (colours, cursor movement, titles). */
export function stripAnsi(text: string): string {
  return text
    .replace(/\x1b\][^\x07\x1b]*(\x07|\x1b\\)/g, "")
    .replace(/\x1b\[[0-9;?]*[ -/]*[@-~]/g, "")
    .replace(/\x1b[()][0-9A-Za-z]/g, "");
}

/** The terminal's bytes, collected as one character each, as text. */
const utf8Text = (bytes: string) => new TextDecoder().decode(Uint8Array.from(bytes, (c) => c.charCodeAt(0)));

let sentinel = 0;
/**
 * Types a command (one line, or several for a here-document or a loop) into
 * the learner's shell, waits until it has finished and returns what the
 * terminal printed (without colour codes) plus the command's exit code.
 * (A command that reads from the keyboard would swallow the marker line.)
 */
export async function typeCommand(
  node: NodeSession,
  line: string,
  timeoutMs = 30000,
): Promise<{ output: string; exitCode: number }> {
  const id = ++sentinel;
  // The marker is assembled at runtime, so the echoed command line itself
  // never matches the pattern we wait for.
  const pattern = new RegExp("__LB_DONE_" + id + "__:(\\d+)\\r\\n");
  const done = node.terminal.waitFor(pattern, timeoutMs);
  const marker = "__lb_rc=$?; __lb_m=__LB_DONE_" + id + '; echo "${__lb_m}__:${__lb_rc}"\n';
  node.session.sendInput(line + "\n");
  node.session.sendInput(marker);
  // sudo and ssh throw away what was typed before they started, marker
  // included. When the prompt is back and nothing has happened for a while,
  // type it again (a second marker is harmless: its id is never waited for).
  let seen = node.terminal.text.length;
  let quiet = 0;
  const retry = setInterval(() => {
    const length = node.terminal.text.length;
    quiet = length === seen ? quiet + 1 : 0;
    seen = length;
    if (quiet < 4 || !stripAnsi(node.terminal.text.slice(-120)).endsWith("$ ")) return;
    quiet = 0;
    node.session.sendInput(marker);
  }, 250);
  try {
    const output = utf8Text(stripAnsi(await done));
    return { output, exitCode: Number(pattern.exec(output)![1]) };
  } finally {
    clearInterval(retry);
  }
}

const PROMPT = /(?:learner|root)@learnbash:[^\n]*?[$#] $/;
// (Readline goes back to the start of the line before it shows a prompt.)
const CONTINUED = /(?:^|[\r\n])> $/;
// A job in the background may print right after the prompt. Then the prompt isn't the last thing on the screen.
const PROMPT_THEN_TEXT = /(^|[\r\n])(?:learner|root)@learnbash:[^\n]*?[$#] (?=[^\n]*\n)/;

/**
 * What the terminal shows for a typed line, without the line itself; undefined
 * as long as that hasn't appeared. A job in the background may print before it.
 */
export function withoutEcho(text: string, line: string): string | undefined {
  if (!text.startsWith(line.slice(0, 8))) {
    const at = text.indexOf(`\n${line}\n`);
    if (at >= 0) return text.slice(0, at + 1) + text.slice(at + line.length + 2);
  }
  // (The terminal breaks a long line, so it can't always be found as it was typed.)
  const end = text.indexOf("\n");
  return end < 0 ? undefined : text.slice(end + 1);
}

/**
 * Types an example from a document line by line, with what its Run button uses,
 * and returns what the commands print: no prompts, no echo, no carriage returns.
 */
export async function runExample(node: NodeSession, example: string, timeoutMs = 20000): Promise<string> {
  let printed = "";
  const lines = example.split("\n");
  for (const [i, line] of lines.entries()) {
    const from = node.terminal.text.length;
    let ready = 0; // when the button would type the next line
    void node.session.type(`${line}\r`).then(() => (ready = Date.now()));
    // Done when the terminal shows a prompt again and stays quiet.
    const deadline = Date.now() + timeoutMs;
    let quietFor = 0;
    let length = -1;
    for (;;) {
      await new Promise((resolve) => setTimeout(resolve, 40));
      const text = stripAnsi(node.terminal.text.slice(from)).replaceAll("\r\n", "\n");
      quietFor = node.terminal.text.length === length ? quietFor + 1 : 0;
      length = node.terminal.text.length;
      const after = withoutEcho(text, line);
      if (after !== undefined && quietFor >= 3) {
        if (PROMPT.test(after)) {
          printed += after.replace(PROMPT, "");
          break;
        }
        if (CONTINUED.test(`\n${after}`)) {
          printed += after.replace(CONTINUED, "");
          break;
        }
        // Only after a second without anything new: a program could print something that looks like a prompt.
        if (quietFor >= 25 && PROMPT_THEN_TEXT.test(after)) {
          printed += after.replace(PROMPT_THEN_TEXT, "$1");
          break;
        }
      }
      if (i < lines.length - 1 && ready > 0 && Date.now() - ready > 4000) throw new Error(`Run would type the next line too early after ${JSON.stringify(line)}; the terminal shows: ${JSON.stringify(text.slice(-300))}`);
      if (Date.now() > deadline) throw new Error(`no prompt after ${JSON.stringify(line)}; the terminal shows: ${JSON.stringify(text.slice(-300))}`);
    }
    for (let wait = 0; i < lines.length - 1 && ready === 0; wait += 40) {
      if (wait > 3000) throw new Error(`Run would not type the next line after ${JSON.stringify(line)}`);
      await new Promise((resolve) => setTimeout(resolve, 40));
    }
  }
  return utf8Text(printed).replaceAll("\r", "");
}
