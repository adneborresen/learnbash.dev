import { afterAll, beforeAll, expect, test } from "vitest";
import { loadChallenges } from "../scripts/lib/challenges.ts";
import { createSession, startChallenge, type NodeSession } from "../scripts/lib/node-vm.ts";

const { challenges } = loadChallenges();
const recovery = challenges.find((c) => c.meta.id === "get-your-prompt-back")!;
let node: NodeSession;
beforeAll(async () => { node = await createSession(); });
afterAll(async () => { await node?.destroy(); });

for (const [name, key] of [["Ctrl+C", "\x03"], ["Ctrl+D", "\x04"]]) {
  test(`${name} recovers from cat; a correct answer while waiting is rejected`, async () => {
    await startChallenge(node, { setup: recovery.setup });
    node.session.sendInput("cat\n");
    // expect.poll gives up after 1 s by default; a busy machine needs longer.
    await expect.poll(async () => (await node.session.agent.run("ps -t ttyS0 -o comm=")).out, { timeout: 30_000 }).toMatch(/^cat$/m);
    node.session.sendInput("^C\n"); // Typing the notation does not interrupt cat.
    const waiting = await node.session.check(recovery.check, recovery.meta.expected_answer!);
    expect(waiting.passed).toBe(false);
    expect(waiting.message).toContain("Ctrl+C");
    const prompt = node.terminal.waitFor("$ ");
    node.session.sendInput(key);
    await prompt;
    expect((await node.session.check(recovery.check, recovery.meta.expected_answer!)).passed).toBe(true);
  });
}

test("common answer mistakes get feedback about the mistake they made", async () => {
  const count = challenges.find((c) => c.meta.id === "how-many-errors")!;
  await startChallenge(node, { setup: count.setup });
  for (const [name, command, feedback] of [
    ["ignored-case", "grep -i ERROR /home/learner/logs/app.log | wc -l", "lowercase error"],
    ["all-lines", "wc -l < /home/learner/logs/app.log", "whole file"],
    ["counted-words", "grep ERROR /home/learner/logs/app.log | wc -w", "words"],
  ]) {
    const answer = count.wrong.find((attempt) => attempt.name === name)!.answer!;
    expect((await node.session.agent.run(command)).out.trim()).toBe(answer.trim());
    for (const input of [answer, `+000${answer.trim()}`]) {
      const result = await node.session.check(count.check, input);
      expect(result.passed).toBe(false);
      expect(result.message).toContain(feedback);
    }
  }
  const boundaries = challenges.find((c) => c.meta.id === "first-and-last-lines")!;
  await startChallenge(node, { setup: boundaries.setup });
  for (const answer of ["investigating", "Investigating"]) {
    const result = await node.session.check(boundaries.check, answer);
    expect(result.passed).toBe(false);
    expect(result.message).toContain("capitals");
  }
});

test("incident exercises restore identical source evidence and deliberate sorting traps", async () => {
  let appHash: string | undefined;
  let accessHash: string | undefined;
  for (const id of ["first-and-last-lines", "which-log-broke", "count-the-lines", "how-many-errors", "save-the-evidence", "write-the-report", "put-lines-in-order", "count-repeat-visits", "top-visitor", "incident-handover"]) {
    const c = challenges.find((item) => item.meta.id === id)!;
    await startChallenge(node, { setup: c.setup });
    const appPath = id === "which-log-broke" ? "/home/learner/incident/web-06.log" : "/home/learner/logs/app.log";
    const files = await node.session.agent.run(`test ! -f ${appPath} || sha256sum ${appPath}\ntest ! -f /home/learner/access.log || sha256sum /home/learner/access.log`);
    for (const line of files.out.split("\n")) {
      const hash = line.split(/\s+/)[0];
      if (line.endsWith(appPath)) {
        appHash ??= hash;
        expect(hash, id).toBe(appHash);
      }
      if (line.endsWith("/access.log")) {
        accessHash ??= hash;
        expect(hash, id).toBe(accessHash);
      }
    }
    if (id === "top-visitor") {
      const textLeader = await node.session.agent.run("sort -r /home/learner/visit-counts.txt | head -n 1");
      const numericLeader = await node.session.agent.run("sort -nr /home/learner/visit-counts.txt | head -n 1");
      expect(textLeader.out).toBe("9 198.51.100.23");
      expect(numericLeader.out).toBe("40 203.0.113.42");
      const smallest = c.wrong.find((attempt) => attempt.name === "smallest-first")!;
      const smallestOutput = await node.session.agent.run(`cd /home/learner\n${smallest.commands.join("\n")}`);
      expect(smallestOutput.out.trim()).toBe(`2 ${smallest.answer!.trim()}`);
    }
  }
  const totals = await node.session.agent.run("cd /home/learner\nwc -l < logs/app.log\ngrep -c ERROR logs/app.log\ngrep -c WARN logs/app.log\nwc -l < access.log");
  expect(totals.out).toBe("500\n71\n39\n88");
  expect((await node.session.agent.run("uniq -c /home/learner/access.log | sort -nr | head -n 1")).out.trim()).toBe("25 198.51.100.7");
}, 120_000);

/** Starts a challenge with interactive steps that a solution.sh can't take. */
async function interactive(id: string) {
  const c = challenges.find((item) => item.meta.id === id)!;
  await startChallenge(node, { setup: c.setup });
  return { check: (answer?: string) => node.session.check(c.check, answer) };
}
const keys = (text: string) => node.session.sendInput(text);
/** Waits until a program (by its name, `ps -o comm`) runs in the learner's terminal, or no longer does. */
const running = (name: string, yes = true) =>
  expect.poll(async () => (await node.session.agent.run("ps -t ttyS0 -o comm=")).out.split("\n").includes(name), { timeout: 30_000 }).toBe(yes);
const pause = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
/** Runs a command that opens vi, and waits for its status line ("labels.txt 1/43 2%"). */
async function vi(command: string) {
  const drawn = node.terminal.waitFor(/ \d+\/\d+ \d+%/, 40_000);
  keys(`${command}\n`);
  await drawn;
  await pause(500);
}
/** Esc, and then a command. In one go, vi would take the two for a special key, such as an arrow. */
async function escape(command: string) {
  keys("\x1b");
  await pause(1000);
  keys(command);
}

test("Ctrl+Z: a job that asks a question is answered and goes on in the background", async () => {
  const { check } = await interactive("pause-and-resume");
  keys("./print-labels.sh &\n");
  await running("print-labels.sh");
  expect((await check()).passed).toBe(false);
  const front = node.terminal.waitFor("./print-labels.sh\r\n", 20_000);
  keys("fg\n");
  await front;
  const started = node.terminal.waitFor("Printing in the warehouse", 20_000);
  keys("2\n");
  await started;
  expect((await check()).passed, "still in front").toBe(false);
  const paused = node.terminal.waitFor("Stopped", 20_000);
  keys("\x1a");
  await paused;
  expect((await check()).passed, "only paused").toBe(false);
  const background = node.terminal.waitFor("./print-labels.sh &", 20_000);
  keys("bg\n");
  await background;
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("vi: leaving without saving", async () => {
  const { check } = await interactive("get-me-out");
  await vi("./change-notice.sh");
  keys("hello");
  expect((await check("1682")).passed, "still open").toBe(false);
  const refused = node.terminal.waitFor("No write since last change", 20_000);
  await escape(":q\r");
  await refused;
  await running("vi");
  const number = node.terminal.waitFor("Version 1682 is still online.", 20_000);
  await escape(":q!\r");
  await number;
  expect(await check("1682")).toMatchObject({ passed: true });
}, 120_000);

test("vi: writing a line and saving it", async () => {
  const { check } = await interactive("write-something");
  await vi("vi ~/cold-room.txt");
  keys("i2027-01-14 Door does not close, Omar has been told\r");
  expect((await check()).message).toContain("isn't saved yet");
  await escape(":wq\r");
  await running("vi", false);
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("vi: moving, deleting and undoing", async () => {
  const { check } = await interactive("move-and-delete");
  await vi("vi ~/labels.txt");
  const right = "\x1b[C", down = "\x1b[B";
  keys("Gdd"); // the last line
  keys("ggdd"); // too much
  keys("u"); // so back with it
  keys(`gg${right.repeat(9)}x`);
  keys(`${down.repeat(9)}dd`);
  keys(":wq\r");
  await running("vi", false);
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("vi: searching, and replacing in the whole file", async () => {
  const { check } = await interactive("find-and-replace");
  await vi("vi ~/website/delivery.txt");
  keys("/Comet\rnn");
  keys(":%s/Comet/Lark/g\r"); // the street too
  keys("u"); // so back with it
  expect((await check()).message).toContain("isn't saved yet");
  keys(":%s/Comet Parcels/Lark Parcels/g\r");
  keys(":wq\r");
  await running("vi", false);
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("vi: a file that belongs to root", async () => {
  const { check } = await interactive("fix-the-config");
  await vi("vi /etc/shop/shop.conf");
  keys("ggdd");
  const refused = node.terminal.waitFor("is read only", 20_000);
  keys(":w\r");
  await refused;
  await pause(1500); // the message stays for a moment
  keys(":q!\r");
  await running("vi", false);
  await vi("sudo vi /etc/shop/shop.conf");
  keys(":%s/db1.internal/db2.internal/g\r");
  keys("gg/debug = on\rdd");
  keys("/300\r$x"); // the first 300 is the timeout of the database
  keys("ggO# 2027-02-08 Minh: the database is on db2 now");
  await escape(":wq\r");
  await running("sudo", false); // vi itself has a terminal of its own then
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("Ctrl+C: a program in front is stopped, and started again in the background", async () => {
  const { check } = await interactive("in-the-background");
  const inFront = node.terminal.waitFor("Making 900 previews", 20_000);
  keys("./previews.sh\n");
  await inFront;
  expect((await check()).message).toContain("Ctrl+C");
  const prompt = node.terminal.waitFor("$ ", 20_000);
  keys("\x03");
  await prompt;
  expect((await check()).message).toContain("isn't running");
  keys("./previews.sh > previews.log &\n");
  keys("jobs > running.txt\n");
  await expect.poll(async () => (await check()).message, { timeout: 30_000, interval: 2000 }).toContain("the prompt is yours");
}, 120_000);

test("Ctrl+C: a log is followed until its line has come", async () => {
  const { check } = await interactive("follow-the-log");
  const seen = node.terminal.waitFor(/gate 4\b.*ERROR E17/, 60_000);
  keys("tail -f /var/log/scanners.log\n");
  await seen;
  await running("tail");
  const prompt = node.terminal.waitFor("$ ", 20_000);
  keys("\x03");
  await prompt;
  await running("tail", false);
  expect(await check("E17")).toMatchObject({ passed: true });
}, 120_000);

test("a closed terminal: what was started with & ends, what was started with nohup goes on", async () => {
  const { check } = await interactive("keep-it-running");
  const uploading = async () => (await node.session.agent.run("pgrep -c upload-photos")).out.trim();
  for (const [start, left] of [["./upload-photos.sh > ~/upload.log &", "0"], ["nohup ./upload-photos.sh > ~/upload.log 2>&1 &", "1"]]) {
    keys(`${start}\n`);
    await expect.poll(uploading, { timeout: 30_000 }).toBe("1");
    const again = node.terminal.waitFor("$ ", 30_000);
    await pause(500);
    keys("close-terminal\n");
    await again;
    await pause(2000);
    expect(await uploading(), start).toBe(left);
    // The new terminal takes commands.
    const answer = node.terminal.waitFor("still 12 here", 20_000);
    keys("echo still $((3 * 4)) here\n");
    await answer;
  }
  expect(await check()).toMatchObject({ passed: true });
}, 120_000);

test("top shows the hungry program, and q ends it", async () => {
  const { check } = await interactive("who-is-hungry");
  const shown = node.terminal.waitFor("load average", 30_000);
  keys("top\n");
  await shown;
  await running("top");
  await pause(4000);
  keys("q");
  await running("top", false);
  expect((await check("price-imp+")).message).toContain("cut");
  expect(await check("price-import")).toMatchObject({ passed: true });
}, 120_000);

test("Ctrl+C: a script with a trap finishes its work first", async () => {
  const c = challenges.find((item) => item.meta.id === "stop-gracefully")!;
  await startChallenge(node, { setup: c.setup });
  await node.session.agent.run(`cat > /tmp/write.sh <<'END'\n${c.solution.join("\n")}\nEND\nsu learner -c 'bash /tmp/write.sh'`);
  const first = node.terminal.waitFor("5101 is ready.", 30_000);
  keys("./write-invoices.sh\n");
  await first;
  await pause(500);
  const stopped = node.terminal.waitFor("Stopped after order 5102.", 20_000);
  keys("\x03");
  await stopped;
  const invoices = await node.session.agent.run("cd /home/learner/invoices; ls; tail -n 1 5102.txt");
  expect(invoices.out).toBe("5101.txt\n5102.txt\nThank you for your order.");
}, 120_000);

test("ssh: a key is copied with a typed password, and then opens the server", async () => {
  const { check } = await interactive("log-in-with-a-key");
  const password = (await node.session.agent.run("awk '/password/ { print $2 }' /home/learner/access.txt")).out.trim();
  const trust = node.terminal.waitFor("continue connecting", 40_000);
  keys("ssh-copy-id shop@web01\n");
  await trust;
  const asked = node.terminal.waitFor("password:", 40_000);
  keys("yes\n");
  await asked;
  const added = node.terminal.waitFor("added: 1", 40_000);
  keys(`${password}\n`);
  await added;
  const there = node.terminal.waitFor(/shop@.*\$ /, 40_000);
  keys("ssh shop@web01\n");
  await there;
  const back = node.terminal.waitFor("Connection to web01 closed", 20_000);
  keys("exit\n");
  await back;
  expect(await check()).toMatchObject({ passed: true });
}, 200_000);
