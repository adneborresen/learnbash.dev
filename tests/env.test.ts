// Environment tests: prove the VM image is what the lessons assume.
// Everything learner-facing is checked through the learner's real shell on
// the terminal, so PATH, aliases and BusyBox shadowing are tested for real.
import { afterAll, beforeAll, describe, expect, test } from "vitest";
import { startChallenge, startSession, typeCommand, type NodeSession } from "../scripts/lib/node-vm.ts";

let node: NodeSession;
beforeAll(async () => {
  node = await startSession();
});
afterAll(async () => {
  await node?.destroy();
});

const sh = (line: string) => typeCommand(node, line);

describe("learner-facing tools are GNU, not BusyBox", () => {
  const tools: Array<[string, RegExp]> = [
    ["bash", /GNU bash, version 5\./],
    ["grep", /\(GNU grep\)/],
    ["find", /\(GNU findutils\)/],
    ["xargs", /\(GNU findutils\)/],
    ["sed", /\(GNU sed\)/],
    ["awk", /GNU Awk/],
    ["diff", /\(GNU diffutils\)/],
    ["less", /^less \d+/m],
    ...[
      "ls", "cat", "cp", "mv", "rm", "mkdir", "rmdir", "touch", "chmod", "stat",
      "wc", "sort", "uniq", "head", "tail", "cut", "tr", "echo", "pwd", "date",
    ].map((t): [string, RegExp] => [t, /\(GNU coreutils\)/]),
  ];
  for (const [tool, expected] of tools) {
    test(tool, async () => {
      // `type -P` finds the executable the learner would run (not a builtin).
      const { output, exitCode } = await sh(
        `p=$(type -P ${tool}); echo "path=$(readlink -f "$p")"; "$p" --version | head -n 3`,
      );
      expect(exitCode).toBe(0);
      expect(output).not.toMatch(/path=\S*busybox/);
      expect(output).toMatch(expected);
    });
  }
});

describe("tools of the later parts", () => {
  const works: Array<[string, string, RegExp]> = [
    ["manual pages", "man ls | head -n 12", /ls - list directory contents/],
    ["manual pages of Bash's built-ins", "help cd | head -n 1", /cd: cd /],
    ["search in the manuals", "man -k 'directory contents'", /ls/],
    ["jq", `echo '{"a":[1,2]}' | jq -c '.a[1]'`, /^2$/m],
    ["bc", "echo 'scale=2; 10/3' | bc", /^3\.33$/m],
    ["vi", "vi --help 2>&1 | head -n 1", /^BusyBox v/m],
    ["checksums, archives", "echo x > f; tar -czf f.tgz f && tar -tzf f.tgz", /^f$/m],
    ["tmux", "tmux new -d -s work 'sleep 60'; tmux ls; tmux kill-session -t work", /^work: 1 windows/m],
    ["xz", "seq 1000 > n.txt; tar -cJf n.tar.xz n.txt; xz n.txt; xzcat n.txt.xz | tail -n 1; tar -tJf n.tar.xz; rm n.*", /^1000\nn\.txt$/m],
    ["colours by name", "tput setaf 2 | od -An -c", /033\s+\[\s+3\s+2\s+m/],
    ["process tools", "ps -o comm= -p $$; pgrep -x init | head -n 1", /bash[\s\S]*^1$/m],
    ["process substitution", "cat <(echo from-a-process)", /^from-a-process$/m],
    ["/dev/stdin", "echo through | cat /dev/stdin", /^through$/m],
    ["the machine's own full name", "hostname -f", /^learnbash$/m],
    ["time zones", "TZ=Asia/Tokyo date -d @0 '+%H:%M %Z'", /^09:00 JST$/m],
    ["ping without root", "ping -c 1 localhost", /1 packets received/],
    ["localhost for wget and nc too", "getent hosts localhost", /^127\.0\.0\.1 /m],
    ["nano for crontab -e and others", 'echo "$EDITOR"', /^nano$/m],
    ["accented letters, typed", "printf 'José' | wc -mc", /^ *4 +5$/m],
  ];
  for (const [name, command, output] of works) {
    test(name, async () => {
      expect((await sh(command)).output.replace(/\r/g, "")).toMatch(output);
    });
  }

  const LIB = ". /usr/local/lib/learnbash/setup-lib.sh; ";
  test("sudo only works where a challenge allows it", async () => {
    await startChallenge(node);
    expect((await sh("sudo -n id -u")).exitCode).not.toBe(0);
    await startChallenge(node, { setup: `${LIB}allow_sudo` });
    expect((await sh("sudo id -u")).output).toMatch(/^0\r?$/m);
  });

  test("web server, host names, open ports", async () => {
    await startChallenge(node, { setup: `${LIB}mkdir /srv/w; echo shop-page > /srv/w/index.html; chmod -R a+rX /srv; host_names shop.example; start_web_server /srv/w 8080` });
    expect((await sh("curl -sS http://shop.example:8080/")).output).toContain("shop-page");
    expect((await sh("curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/nothing")).output).toContain("404");
    expect((await sh("ss -ltn")).output).toContain("127.0.0.1:8080");
  });

  test("SSH with a key", async () => {
    await startChallenge(node, { setup: `${LIB}host_names backup; start_ssh_server` });
    await sh("ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519 && cp ~/.ssh/id_ed25519.pub ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys");
    const { output } = await sh("ssh -o StrictHostKeyChecking=accept-new backup 'echo over-$((1 + 1))'");
    expect(output).toContain("over-2");
    await sh("echo data > d.txt; scp -q d.txt backup:copied.txt");
    expect((await sh("cat copied.txt")).output).toContain("data");
  });

  test("cron runs a crontab every minute", async () => {
    await startChallenge(node, { setup: `${LIB}start_cron` });
    await sh("echo '* * * * * date > /home/learner/ran.txt' | crontab -");
    expect((await sh("crontab -l")).output).toContain("ran.txt");
    await expect.poll(async () => (await node.session.readFile("ran.txt")) ?? "", { timeout: 75_000, interval: 3000 }).toMatch(/20\d\d/);
  }, 90_000);

  test("more users can be added", async () => {
    await startChallenge(node, { setup: `${LIB}allow_sudo` });
    await sh("sudo groupadd shop; sudo useradd -m -G shop amara");
    expect((await node.session.agent.run("ls -A /home/amara")).out).toContain(".bashrc");
    expect((await sh("id -nG amara")).output).toMatch(/amara shop/);
    await startChallenge(node);
  });
});

describe("learner session", () => {
  test("runs as the unprivileged user learner in its home directory", async () => {
    const { output } = await sh(`echo "who=$(id -un) uid=$(id -u) pwd=$PWD"`);
    expect(output).toMatch(/who=learner uid=[1-9]\d* pwd=\/home\/learner/);
  });

  test("prompt looks like a normal Linux prompt", async () => {
    const { output } = await sh("true");
    expect(output).toContain("learner@learnbash:~$ ");
  });

  test("cannot read root's or the agent's private directories", async () => {
    expect((await sh("ls /root")).exitCode).not.toBe(0);
    expect((await sh("ls /run/learnbash")).exitCode).not.toBe(0);
  });

  test("terminal type is xterm-256color and its terminfo entry exists", async () => {
    const { output } = await sh(
      `echo "term=$TERM"; ls /etc/terminfo/x/xterm-256color /usr/share/terminfo/x/xterm-256color 2>/dev/null | head -n1`,
    );
    expect(output).toContain("term=xterm-256color");
    expect(output).toMatch(/terminfo\/x\/xterm-256color/);
  });

  test("Tab completes directory names (lessons recommend it)", async () => {
    // Tab is pressed in the middle of the line; Bash completes the path.
    const { output } = await sh("cd /usr/lo\t && pwd");
    expect(output).toContain("/usr/local\r\n");
    await sh("cd ~");
  });

  test("ls and grep use colours, like on Ubuntu", async () => {
    const { output } = await sh("alias ls grep");
    expect(output).toContain("alias ls='ls --color=auto'");
    expect(output).toContain("alias grep='grep --color=auto'");
  });

  test("clock is set from the host after restoring the snapshot", async () => {
    const { output } = await sh(`date -u +year=%Y`);
    expect(output).toContain(`year=${new Date().getUTCFullYear()}`);
  });

  // Lessons rely on this: musl has no locale collation, so sort uses byte
  // order (uppercase before lowercase), like LC_ALL=C on other systems.
  test("sort uses byte order", async () => {
    const { output } = await sh(`printf 'b\nB\na\nA\n' | sort | tr '\n' ' '; echo`);
    expect(output).toContain("A B a b \r\n");
  });
});

describe("guest agent", () => {
  test("answers PING", async () => {
    expect(await node.session.agent.send("PING")).toEqual({ code: 0, out: "pong" });
  });

  test("runs scripts as root and reports their exit code and output", async () => {
    const r = await node.session.agent.run(`id -un; echo oops >&2; exit 3`);
    expect(r.code).toBe(3);
    expect(r.out).toBe("root\noops");
  });

  test("passes the learner's answer in $ANSWER, unchanged", async () => {
    const answer = `it's "tricky" $HOME *`;
    const r = await node.session.agent.run(`printf '%s' "$ANSWER"`, answer);
    expect(r.out).toBe(answer);
  });

  test("rejects unknown commands", async () => {
    expect((await node.session.agent.send("NOPE" as "PING")).code).toBe(127);
  });

  test("learner_cwd reports the learner shell's current directory", async () => {
    await sh("cd /tmp");
    const r = await node.session.agent.run(`. /usr/local/lib/learnbash/check-lib.sh; learner_cwd`);
    expect(r.out).toBe("/tmp");
    await sh("cd ~");
  });

  test("run_script: output of every kind arrives, and nothing makes it hang", async () => {
    const run = async (script: string, call = "run_script s.sh") => {
      const r = await node.session.agent.run(`cat > /home/learner/s.sh <<'E'
#!/bin/bash
${script}
E
chmod 755 /home/learner/s.sh
. /usr/local/lib/learnbash/check-lib.sh
${call}
printf '%s|%s|%s' "$status" "$out" "$err"`);
      return r.out;
    };
    expect(await run(`echo "hi $1"; echo oops >&2; exit 3`, "run_script s.sh Ada")).toBe("3|hi Ada|oops");
    expect(await run("echo one; echo bad > /dev/stderr; echo two > /dev/stdout; echo worse > /dev/stderr")).toBe("0|one\ntwo|bad\nworse");
    expect(await run("echo; echo a; echo; echo")).toBe("0|\na|");
    expect(await run("exec > >(tee log); echo hi")).toBe("0|hi|");
    expect(await run("sleep 25 & echo started")).toBe("0|started|");
    // What it prints bit by bit isn't lost when a program in the background keeps the pipe open.
    const slowly = "echo one; sleep 0.2; echo two; echo bad >&2; sleep 0.2; echo three; echo worse >&2";
    expect(await run(`sleep 25 & ${slowly}`)).toBe("0|one\ntwo\nthree|bad\nworse");
    // The names and the code of the check aren't on any command line: a script that looks for itself, or ends others, finds only itself.
    expect(await run('pgrep -fc "s[.]sh"; pkill -f "some[-]program"; echo "$# $1 $3"', "prepare='true some-program' run_script s.sh 'a  b' '' $'c\\nd'")).toBe("0|1\n3 a  b c\nd|");
    expect(await run('while read -r l; do echo "<$l>"; done', "stdin=$'x\\ny' run_script s.sh; run_script --again s.sh")).toBe("0||");
    expect((await run("seq 16000")).length).toBe("0||".length + 84893); // more than fits into a pipe
    expect((await run("head -c 2000000 /dev/zero | tr '\\0' x")).length).toBe("0||".length + 1_000_000);
    for (let i = 0; i < 2; i++) expect(await run("yes 'still working'", "seconds=4 run_script s.sh")).toMatch(/still running after 4 seconds/);
    expect(await run("while :; do :; done", "seconds=2 run_script s.sh")).toMatch(/still running after 2 seconds/);
    await node.session.agent.run("rm /home/learner/s.sh");
  }, 120_000);

  test("running_command: the name of what is running, and nothing at a prompt", async () => {
    await node.session.agent.run("cd /home/learner; printf 'read -r x\\n' > plain.sh; { echo '#!/bin/bash'; cat plain.sh; } > with.sh; chmod 755 plain.sh with.sh");
    const running = async (command: string, leave: string) => {
      node.session.typeLines(command);
      await new Promise((resolve) => setTimeout(resolve, 1500));
      const name = await node.session.runningCommand();
      node.session.sendInput(leave);
      await expect.poll(() => node.session.runningCommand(), { timeout: 15_000 }).toBeUndefined();
      return name;
    };
    const ctrlC = String.fromCharCode(3);
    expect(await node.session.runningCommand()).toBeUndefined();
    expect(await running("bash with.sh", ctrlC)).toBe("with.sh");
    expect(await running("bash -x ./plain.sh", ctrlC)).toBe("plain.sh");
    expect(await running("./with.sh", ctrlC)).toBe("with.sh");
    expect(await running("./plain.sh", ctrlC)).toBe("bash");
    expect(await running("bash -c 'read -r x; echo'", ctrlC)).toBe("bash");
    expect(await running("sleep 30 | cat", ctrlC)).toBe("sleep");
    // A shell in the shell waits at its prompt, too.
    expect(await running("bash", "exit\n")).toBeUndefined();
    expect(await running("bash --norc", "exit\n")).toBeUndefined();
    await node.session.agent.run("rm /home/learner/plain.sh /home/learner/with.sh");
  }, 120_000);

  test("Run takes the place of what is half typed", async () => {
    node.session.sendInput("ls -l");
    node.session.typeLines("echo $((40 + 2)) > half.txt");
    await expect.poll(async () => (await node.session.agent.run("cat /home/learner/half.txt; rm /home/learner/half.txt")).out.trim(), { timeout: 20_000 }).toBe("42");
  }, 60_000);

  test("kills scripts that run longer than 60 seconds, and a check says so", async () => {
    const r = await node.session.check("echo half; sleep 90");
    expect(r).toMatchObject({ passed: false, message: expect.stringContaining("more than a minute") });
  }, 100_000);
});
