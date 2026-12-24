// One learner's VM: restores the snapshot, prepares a challenge, checks it.
// Environment-independent: the browser and the Node tests create the v86
// instance differently, then both drive it through this class.
import { AgentClient, type SerialVm } from "./agent-client.ts";

/** The parts of the v86 API the session uses. */
export interface V86Like extends SerialVm {
  add_listener(event: "serial0-output-byte", listener: (byte: number) => void): void;
  add_listener(event: "serial1-output-byte", listener: (byte: number) => void): void;
  serial0_send(data: string): void;
  restore_state(state: ArrayBuffer): Promise<void>;
  run(): Promise<void>;
  is_running(): boolean;
  /** Internal v86 helper (not in its typings); covered by tests/engine.test.ts. */
  zstd_decompress(decompressedSize: number, src: Uint8Array): ArrayBuffer;
  destroy(): Promise<void>;
}

/** The zstd-compressed snapshot plus its size once decompressed. */
export interface Snapshot {
  zst: Uint8Array;
  rawSize: number;
}

export interface StartOptions {
  /** Challenge setup script, run as root before the learner gets the prompt. */
  setup?: string;
  rows?: number;
  cols?: number;
}

export interface CheckResult {
  passed: boolean;
  /** First line of the checker's output: feedback for the learner. */
  message: string;
  /** Everything the checker printed (for debugging and tests). */
  output: string;
}

export class SetupError extends Error {}

const CHECK_LIB = ". /usr/local/lib/learnbash/check-lib.sh";
/** The editor in the page is for scripts and short texts. */
const MAX_FILE = 100_000;
/** Longer texts go to the machine in pieces of so many bytes: the serial line gets slower the more is waiting in it. */
const PIECE = 8_000;

/** Quotes a path inside the home folder for Bash. */
function homePath(file: string): string {
  if (!/^[\w][\w.-]*(\/[\w][\w.-]*)*$/.test(file)) throw new Error(`not a path in the home folder: ${file}`);
  return `'${file}'`;
}

/** Ctrl+E and Ctrl+U: to the end of the line, and delete all of it. */
const CLEAR_LINE = String.fromCharCode(5, 21);

/** The UTF-8 bytes of a text as a string with one character per byte, which is what v86 and btoa take. */
function utf8(text: string): string {
  let bytes = "";
  for (const b of new TextEncoder().encode(text)) bytes += String.fromCharCode(b);
  return bytes;
}

/** The exit status of a script that the agent has stopped (see `timeout` in the Bash course). */
const TIMED_OUT = 124;
const WAS_RESET = "the VM was reset";
const CTRL_L = String.fromCharCode(12); // bash: clear the screen, redraw the prompt

export class VmSession {
  readonly agent: AgentClient;
  /** How long the phases of the last start() took (for diagnostics). */
  lastStartTimings?: { decompressMs: number; restoreMs: number; setupMs: number };
  private vm: V86Like;
  private snapshot: Snapshot;
  private queue: Promise<unknown> = Promise.resolve();
  /** Counts the starts: a request made before the last one is about a machine that's gone. */
  private starts = 0;
  private resetListeners: Array<() => void> = [];

  constructor(vm: V86Like, snapshot: Snapshot) {
    this.vm = vm;
    this.snapshot = snapshot;
    this.agent = new AgentClient(vm);
  }

  /** Bytes the learner's shell writes to the terminal. */
  onOutput(listener: (byte: number) => void): void {
    this.vm.add_listener("serial0-output-byte", listener);
  }

  /** Called right after the VM was put back to the snapshot (clear the screen). */
  onReset(listener: () => void): void {
    this.resetListeners.push(listener);
  }

  /** Keystrokes from the learner. */
  sendInput(data: string): void {
    this.vm.serial0_send(utf8(data));
  }

  /**
   * Puts the VM back into the pristine snapshot state and runs the challenge
   * setup. Used for the first start, for Reset and after a page reload.
   */
  start(options: StartOptions = {}): Promise<void> {
    // At once, also what is still waiting for its turn: a machine that hangs
    // would keep each request for 45 seconds, and Reset is the way out of that.
    this.starts++;
    this.agent.cancelAll(WAS_RESET);
    return this.enqueue(async () => {
      // Decompress on every start instead of keeping a ~60 MB pristine copy:
      // costs a few hundred ms but keeps memory low on phones.
      const t0 = performance.now();
      const state = this.vm.zstd_decompress(this.snapshot.rawSize, this.snapshot.zst);
      const t1 = performance.now();
      await this.vm.restore_state(state);
      if (!this.vm.is_running()) await this.vm.run();
      const t2 = performance.now();
      for (const listener of this.resetListeners) listener();

      // Clock, terminal size and setup in a single round trip to the agent.
      const result = await this.agent.send(
        "START",
        Math.floor(Date.now() / 1000),
        options.rows ?? 24,
        options.cols ?? 80,
        options.setup ?? "true",
      );
      this.lastStartTimings = {
        decompressMs: Math.round(t1 - t0),
        restoreMs: Math.round(t2 - t1),
        setupMs: Math.round(performance.now() - t2),
      };
      if (result.code !== 0) {
        throw new SetupError(`challenge setup failed (exit ${result.code}): ${result.out}`);
      }
      this.vm.serial0_send(CTRL_L);
    });
  }

  /** Runs a checker script; `answer` is what the learner typed into the answer box. */
  check(script: string, answer = ""): Promise<CheckResult> {
    return this.enqueue(async () => {
      const r = await this.agent.run(script, answer);
      const message = r.code === TIMED_OUT ? "The check took more than a minute and was stopped. Is something in the terminal keeping the machine busy? Then try again." : r.out.split("\n")[0];
      return { passed: r.code === 0, message, output: r.out };
    });
  }

  /** Types a command (or several lines) into the learner's shell, in place of what is half typed there. */
  typeLines(text: string): void {
    this.sendInput(`${CLEAR_LINE}${text.replace(/\n+$/, "").replace(/\n/g, "\r")}\r`);
  }

  /** The program in the foreground of the terminal; undefined at the prompt. */
  runningCommand(): Promise<string | undefined> {
    return this.enqueue(async () => {
      const r = await this.agent.run(`${CHECK_LIB}\nrunning_command | head -n 1`);
      return r.out || undefined;
    });
  }

  /** A text file in the learner's home folder; undefined if it doesn't exist. */
  readFile(file: string): Promise<string | undefined> {
    return this.enqueue(async () => {
      const r = await this.agent.run(
        `cd "/home/learner" || exit 9
f=${homePath(file)}
[ -e "$f" ] || exit 3
[ -f "$f" ] || { echo "it isn't a regular file"; exit 1; }
[ "$(stat -c %s "$f")" -le ${MAX_FILE} ] || { echo "it's too large to edit here"; exit 1; }
base64 -w0 "$f"`,
      );
      if (r.code === 3) return undefined;
      if (r.code !== 0) throw new Error(r.out);
      return new TextDecoder().decode(Uint8Array.from(atob(r.out), (c) => c.charCodeAt(0)));
    });
  }

  /**
   * Saves a file in the learner's home folder as the learner (so permissions
   * apply). Returns what Bash says about its syntax when it's a script.
   */
  writeFile(file: string, text: string): Promise<{ problem?: string }> {
    return this.enqueue(async () => {
      const path = homePath(file);
      const script = file.endsWith(".sh") || /^#!.*\b(ba)?sh\b/.test(text);
      const bytes = utf8(text);
      if (bytes.length > MAX_FILE) throw new Error(`it's larger than ${MAX_FILE / 1000} KB, which is too large to edit here`);
      const run = async (command: string) => {
        const r = await this.agent.run(command);
        if (r.code !== 0 && r.code !== 4) throw new Error(r.out.split("\n")[0].replace(/^bash: (line \d+: )?/, "") || "the file couldn't be saved");
        return r;
      };
      // Only the last step touches the learner's file. If there's no space for the new text, the old one is put back.
      const collected = "/run/learnbash/edited";
      const before = "/run/learnbash/before";
      let sent = 0;
      const add = () => `base64 -d ${sent === 0 ? ">" : ">>"} ${collected} <<'B64' || exit 1\n${btoa(bytes.slice(sent, sent + PIECE))}\nB64\n`;
      for (; sent + PIECE < bytes.length; sent += PIECE) await run(add());
      const r = await run(
        `${add()}f=${path}
cd /home/learner || exit 1
rm -f ${before}
[ ! -f "$f" ] || cp -- "$f" ${before} || exit 1
write() { su -s /bin/bash learner -c 'cd && mkdir -p -- "$(dirname -- "$1")" && cat > "$1"' -- bash "$f"; }
write < ${collected} || {
  if [ -f ${before} ]; then cmp -s "$f" ${before} || write < ${before} 2>/dev/null; else [ ! -f "$f" ] || rm -f -- "$f"; fi
  exit 1
}
${script ? 'bash -n -- "$f" || exit 4' : ""}`,
      );
      return r.code === 4 ? { problem: r.out.split("\n")[0].replace(`${file}: `, "") } : {};
    });
  }

  /** Tells the learner's shell the terminal size (so `less` etc. fill the screen). */
  resize(rows: number, cols: number): Promise<void> {
    return this.enqueue(async () => {
      await this.agent.send("WINSIZE", rows, cols);
    });
  }

  destroy(): Promise<void> {
    this.agent.cancelAll("the VM was shut down");
    return this.vm.destroy();
  }

  /** Runs operations one at a time so a Check can't interleave with a Reset. */
  private enqueue<T>(op: () => Promise<T>): Promise<T> {
    const { starts } = this;
    const next = this.queue.then(() => {
      if (starts !== this.starts) throw new Error(WAS_RESET);
      return op();
    });
    this.queue = next.catch(() => undefined);
    return next;
  }
}
