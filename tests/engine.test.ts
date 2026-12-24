// Engine tests: VmSession start/check/reset/resize against the real snapshot.
import fs from "node:fs";
import zlib from "node:zlib";
import { afterAll, beforeAll, describe, expect, test } from "vitest";
import { PLAYGROUND_EXAMPLES, PLAYGROUND_FILE, PLAYGROUND_RUN, PLAYGROUND_SETUP } from "../src/content/playground.ts";
import { SetupError } from "../src/engine/vm-session.ts";
import { stillRunning } from "../src/site/still-running.ts";
import {
  createSession,
  runExample,
  startChallenge,
  STATE_FILE,
  stripAnsi,
  typeCommand,
  type NodeSession,
  withoutEcho,
} from "../scripts/lib/node-vm.ts";

let node: NodeSession;
beforeAll(async () => {
  node = await createSession();
});
afterAll(async () => {
  await node?.destroy();
});

const sh = (line: string) => typeCommand(node, line);

const HELLO_CHECK = `. /usr/local/lib/learnbash/check-lib.sh
f=$LEARNER_HOME/hello.txt
[ -f "$f" ] || fail "There is no file ~/hello.txt yet."
[ "$(cat "$f")" = hi ] || fail "~/hello.txt exists but does not contain exactly: hi"
pass "Nice, ~/hello.txt says hi."`;

describe("VmSession", () => {
  test("v86's built-in zstd decompressor restores the exact snapshot bytes", () => {
    // VmSession relies on this undocumented v86 helper; this test catches a
    // v86 upgrade that removes or changes it.
    const zst = fs.readFileSync(STATE_FILE);
    const expected = zlib.zstdDecompressSync(zst);
    const vm = (node.session as unknown as { vm: { zstd_decompress(n: number, s: Uint8Array): ArrayBuffer } }).vm;
    const actual = new Uint8Array(vm.zstd_decompress(expected.length, new Uint8Array(zst)));
    expect(actual.length).toBe(expected.length);
    expect(Buffer.compare(actual, expected)).toBe(0);
  });

  test("setup runs before the learner gets the prompt", async () => {
    await startChallenge(node, {
      setup: "mkdir -p /home/learner/logs && echo data > /home/learner/logs/a.log && chown -R learner: /home/learner/logs",
    });
    const { output, exitCode } = await sh("cat logs/a.log");
    expect(exitCode).toBe(0);
    expect(output).toContain("data\r\n");
  });

  test("a failing setup script is reported", async () => {
    await expect(node.session.start({ setup: "echo broken >&2; exit 4" })).rejects.toBeInstanceOf(SetupError);
  });

  test("check passes and fails with the checker's first output line", async () => {
    await startChallenge(node);
    let r = await node.session.check(HELLO_CHECK);
    expect(r).toMatchObject({ passed: false, message: "There is no file ~/hello.txt yet." });

    await sh("echo hello > ~/hello.txt");
    r = await node.session.check(HELLO_CHECK);
    expect(r).toMatchObject({ passed: false, message: "~/hello.txt exists but does not contain exactly: hi" });

    await sh("echo hi > ~/hello.txt");
    r = await node.session.check(HELLO_CHECK);
    expect(r).toMatchObject({ passed: true, message: "Nice, ~/hello.txt says hi." });
  });

  test("reset brings back the pristine state (files, directory, variables)", async () => {
    await startChallenge(node);
    await sh("echo hi > ~/hello.txt; cd /tmp; export LEFTOVER=yes");
    await startChallenge(node);
    const { output } = await sh('echo "pwd=$PWD leftover=${LEFTOVER:-none}"; ls -A ~ | grep -c hello.txt');
    expect(output).toContain("pwd=/home/learner leftover=none");
    expect(output).toMatch(/\r\n0\r\n/);
  });

  test("operations queue: a check issued with a reset runs after the reset", async () => {
    await startChallenge(node);
    await sh("echo hi > ~/hello.txt");
    const reset = node.session.start();
    const check = node.session.check(HELLO_CHECK);
    await reset;
    expect((await check).passed).toBe(false); // the file is gone after the reset
    await startChallenge(node);
  });

  test("a reset doesn't wait for what the old machine still has to answer", async () => {
    await startChallenge(node);
    const stuck = [node.session.check("sleep 25"), node.session.readFile("hello.txt")].map((p) => p.catch((e: Error) => e.message));
    await new Promise((resolve) => setTimeout(resolve, 500));
    const reset = node.session.start();
    const before = Date.now();
    expect(await Promise.all(stuck)).toEqual(["the VM was reset", "the VM was reset"]);
    expect(Date.now() - before).toBeLessThan(20_000);
    await reset;
    expect((await sh("echo $((6 * 7))")).output).toContain("42");
    await startChallenge(node);
  });

  test("resize tells the learner's shell the terminal size", async () => {
    await startChallenge(node, { rows: 30, cols: 100 });
    expect((await sh("stty size")).output).toContain("30 100\r\n");
    await node.session.resize(24, 80);
    expect((await sh("stty size")).output).toContain("24 80\r\n");
  });
});

// A clock that's behind makes sleep, timeout and the learner's prompt hang.
test("the machine's clock runs after every start and every restore", async () => {
  const seconds = async (code: string) => Number((await node.session.agent.run(`s=$(cut -d ' ' -f 1 /proc/uptime); ${code}; awk -v s="$s" '{ print $1 - s }' /proc/uptime`)).out);
  for (let i = 1; i <= 3; i++) {
    await startChallenge(node);
    expect(await seconds("sleep 1"), `start ${i}`).toBeGreaterThanOrEqual(1);
  }
  const saved = await node.save();
  for (let i = 1; i <= 3; i++) {
    await node.restore(saved);
    expect(await seconds("sleep 1"), `restore ${i}`).toBeGreaterThanOrEqual(1);
  }
});

describe("files in the editor", () => {
  test("are saved as the learner, and read back as they are on disk", async () => {
    await startChallenge(node);
    const text = '#!/bin/bash\n# é ü 日本 \\ $HOME `x` \'"\n\techo "tab"\n';
    expect(await node.session.writeFile("tools/say-hi.sh", text)).toEqual({});
    expect(await node.session.readFile("tools/say-hi.sh")).toBe(text);
    expect((await sh("stat -c %U tools/say-hi.sh")).output).toContain("learner");
    expect(await node.session.readFile("not-there.sh")).toBeUndefined();
  });

  test("keep their permissions, and mistakes in a script are reported", async () => {
    await startChallenge(node);
    await sh("printf '#!/bin/bash\\necho one\\n' > a.sh; chmod 750 a.sh");
    expect(await node.session.writeFile("a.sh", "#!/bin/bash\necho two\n")).toEqual({});
    expect((await sh("./a.sh; stat -c %a a.sh")).output).toMatch(/two\r\n750/);
    const { problem } = await node.session.writeFile("a.sh", "#!/bin/bash\nif true; then\n  echo three\n");
    expect(problem).toMatch(/line \d+: syntax error/);
    expect((await node.session.readFile("a.sh"))).toContain("three"); // saved all the same
  });

  test("a long text is saved whole and in good time, one that is too long not at all", async () => {
    await startChallenge(node);
    const text = Array.from({ length: 2400 }, (_, i) => `# Zeile ${i}: Grüße aus der Küche 😀\n`).join("");
    expect(new TextEncoder().encode(text).length).toBeGreaterThan(95_000);
    expect(await node.session.writeFile("long.sh", text)).toEqual({});
    expect((await node.session.readFile("long.sh")) === text).toBe(true);
    await expect(node.session.writeFile("long.sh", text + text)).rejects.toThrow("larger than 100 KB");
    expect((await sh("wc -l < long.sh")).output).toContain("2400");
    // Without the right to write, the file stays as it was, and the reason is said.
    await sh("echo old > locked.sh; chmod a-w locked.sh");
    await expect(node.session.writeFile("locked.sh", "echo new\n")).rejects.toThrow("locked.sh: Permission denied");
    expect(await node.session.readFile("locked.sh")).toBe("old\n");
  }, 90_000);

  test("stay inside the home folder", async () => {
    for (const file of ["../../etc/passwd", "/etc/passwd", "a b", "a'b", "-n"]) {
      await expect(node.session.writeFile(file, "x"), file).rejects.toThrow("not a path");
      await expect(node.session.readFile(file), file).rejects.toThrow("not a path");
    }
  });

  test("a full disk: the file keeps the text it had, and a new one isn't left half written", async () => {
    await node.session.writeFile("a.sh", "echo before\n");
    await node.session.check("head -c 200M /dev/zero > /home/learner/big; chown learner /home/learner/big; exit 0");
    const long = "echo after\n".repeat(3000);
    await expect(node.session.writeFile("a.sh", long)).rejects.toThrow("No space left on device");
    expect(await node.session.readFile("a.sh")).toBe("echo before\n");
    await expect(node.session.writeFile("new.sh", long)).rejects.toThrow("No space left on device");
    expect(await node.session.readFile("new.sh")).toBeUndefined();
    await node.session.check("rm /home/learner/big");
    expect(await node.session.writeFile("a.sh", long)).toEqual({});
    expect(await node.session.readFile("a.sh")).toBe(long);
  });

  test("runningCommand names what the terminal is busy with", async () => {
    await startChallenge(node);
    expect(await node.session.runningCommand()).toBeUndefined();
    node.session.typeLines("sleep 30\n");
    await expect.poll(() => node.session.runningCommand(), { timeout: 10000 }).toBe("sleep");
    node.session.sendInput("\x03");
    await expect.poll(() => node.session.runningCommand(), { timeout: 10000 }).toBeUndefined();
    // One of Bash's own commands has no process.
    void node.session.typeLines("read -r name");
    await expect.poll(async () => stillRunning((await node.session.runningCommand()) ?? ""), { timeout: 10000 }).toBe("The last command isn't finished: it may be waiting for an answer. Ctrl+C stops it.");
    node.session.sendInput("Ada\r");
    await expect.poll(() => node.session.runningCommand(), { timeout: 10000 }).toBeUndefined();
    await node.session.typeLines("export TERM=dumb");
    await expect.poll(() => node.session.runningCommand(), { timeout: 10000 }).toBeUndefined();
  });
});

describe("typing several lines, as the Run buttons do", () => {
  const screen = () => stripAnsi(node.terminal.text).replaceAll("\r", "");

  test("each line waits until the shell is ready: sudo and others throw away what comes early", async () => {
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    await node.session.typeLines("echo one > a.txt\nsudo chown root a.txt\nstat -c 'owner %U' a.txt\nfor n in 1 2; do\n  echo \"n $n\"\ndone\n\ncat <<END\nin the text\nEND\n");
    expect(screen()).toMatch(/\nowner root\n/);
    expect(screen()).toMatch(/\nn 1\nn 2\n/);
    expect(screen()).toMatch(/\nin the text\nlearner@/);
  });

  test("they wait for a program that is still running, also a full-screen one, and not at all after a reset", async () => {
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    let done = false;
    const typing = node.session.typeLines("echo text > b.txt\nnano b.txt\necho after-nano").then(() => (done = true));
    await expect.poll(() => node.session.runningCommand(), { timeout: 20000 }).toBe("nano");
    await new Promise((resolve) => setTimeout(resolve, 1000));
    expect(done).toBe(false);
    node.session.sendInput("\x18");
    await typing;
    expect(screen()).toContain("\nafter-nano\n");
    expect(await node.session.readFile("b.txt")).toBe("text\n");

    const abandoned = node.session.typeLines("sleep 30\necho never > c.txt");
    await expect.poll(() => node.session.runningCommand(), { timeout: 10000 }).toBe("sleep");
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    await abandoned;
    await node.session.typeLines("echo fresh");
    expect(await node.session.readFile("c.txt")).toBeUndefined();
  });

  test("a line that was begun and isn't complete makes room", async () => {
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    for (const begun of ["echo 'open", "if true", "cat <<END"]) {
      node.session.sendInput(`${begun}\r`);
      await new Promise((resolve) => setTimeout(resolve, 500));
      expect(await node.session.runningCommand(), begun).toBeUndefined();
      await node.session.typeLines("echo $((40 + 2)) > d.txt");
      expect(await node.session.readFile("d.txt"), begun).toBe("42\n");
      await node.session.check("rm /home/learner/d.txt");
    }
  });

  test("in a shell that doesn't say when it's ready", async () => {
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    await node.session.typeLines("export TERM=dumb\nsh\necho $((40 + 2))\nexit\necho end");
    expect(screen()).toMatch(/\n42\n/);
    expect(screen()).toMatch(/\nend\n/);
  });
});

describe("playground", () => {
  const expected: Record<string, RegExp> = {
    "Busiest visitors in a log": /^( +\d+ 10\.0\.\d\.\d+\n){5}$/,
    "Rename many files safely": /renamed 'notes\/to do\.txt' -> 'notes\/\d{4}-\d\d-\d\d to do\.txt'/,
    "Report from a CSV file": /^lighting +681\.00\nseating +1043\.00\nstorage +1364\.00\ntextiles +550\.00\n$/,
    "Options, usage and errors": /^usage: script\.sh \[-n COUNT\] WORD\n$/,
    "JSON from a web server": /^Jonas still owes 29\.95\n$/,
  };
  test("the machine starts, and every example script does what it says", async () => {
    await startChallenge(node, { setup: PLAYGROUND_SETUP });
    expect(await runExample(node, PLAYGROUND_RUN)).toContain("Hello, world!");
    expect(PLAYGROUND_EXAMPLES.length).toBeGreaterThan(4);
    for (const { title, script } of PLAYGROUND_EXAMPLES) {
      expect(await node.session.writeFile(PLAYGROUND_FILE, script), title).toEqual({});
      if (expected[title]) expect(await runExample(node, PLAYGROUND_RUN), title).toMatch(expected[title]);
      else expect(await runExample(node, `bash -n ${PLAYGROUND_FILE} && echo fine`), title).toContain("fine");
    }
    expect(await runExample(node, "sudo whoami")).toContain("root");
  });
});

test("an example may start a job that prints right after the prompt", async () => {
  await startChallenge(node, { setup: "" });
  // The delays make the text arrive before, while and after the prompt is waited for.
  for (const delay of [0, 0.02, 0.05, 0.1, 0.2, 0.4]) {
    const printed = await runExample(node, `(sleep ${delay}; echo late) 2> /dev/null &\nwait\necho end`);
    expect(printed.replace(/^\[1\].*\n/gm, ""), `after ${delay} seconds`).toBe("late\nend\n");
  }
}, 180_000);

test("the typed line is told apart from what a job in the background prints", () => {
  expect(withoutEcho("wait", "wait")).toBeUndefined();
  expect(withoutEcho("wait\nhello\n", "wait")).toBe("hello\n");
  expect(withoutEcho("import: stopping\nwait\n[1]+  Done\n", "wait")).toBe("import: stopping\n[1]+  Done\n");
  expect(withoutEcho("echo a line that the termi \rnal breaks\nhello\n", "echo a line that the terminal breaks")).toBe("hello\n");
});
