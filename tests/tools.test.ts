// The logic behind the pages' tools, without a browser: the command
// explainer, search, quiz schedule, links with a script, moving progress.
import fs from "node:fs";
import { deflateRawSync } from "node:zlib";
import { describe, expect, test } from "vitest";
import { explainCommand, type CommandData, type ExplainedPart } from "../src/site/explain.ts";
import { loadDocs } from "../scripts/lib/docs.ts";
import { commandData } from "../scripts/vite-plugin-docs.ts";
import { cronWarnings, describeCron, nextRuns, onCalendar, parseCron, type CronJob } from "../src/site/cron.ts";
import { commandWarnings } from "../src/site/explain-warnings.ts";
import { describeChmod, describeMode, letters, modeWarnings, octal, parseMode } from "../src/site/file-mode.ts";
import { highlightBash, tokenize } from "../src/site/highlight.ts";
import { ofTheDay } from "../src/site/of-the-day.ts";
import { advise, isOver, type Answer } from "../src/site/placement.ts";
import { mergeProgress, readExport, writeExport } from "../src/site/progress-file.ts";
import { isContinued, Drafts, parseVersions } from "../src/site/drafts.ts";
import { ProgressStore, STORAGE_KEY } from "../src/site/progress.ts";
import { answered, mergeQuiz, nextQuestion, parseQuiz, QUIZ_KEY } from "../src/site/quiz-schedule.ts";
import { searchPages, type SearchEntry } from "../src/site/search-rank.ts";
import { fromFragment, MAX_SCRIPT, toFragment } from "../src/site/share-link.ts";

const data: CommandData = {
  commands: {
    grep: {
      text: "Prints the lines that match a pattern.",
      url: "/commands/grep/",
      options: [
        { flags: ["-r", "--recursive"], text: "Search in all files of a folder." },
        { flags: ["-n", "--line-number"], text: "Show line numbers." },
        { flags: ["-e"], arg: "PATTERN", text: "Search for this pattern." },
      ],
    },
    head: { text: "Prints the first lines.", url: "/commands/head/", options: [{ flags: ["-n", "--lines"], arg: "NUM", text: "Print NUM lines." }] },
    find: {
      text: "Finds files.",
      url: "/commands/find/",
      options: [
        { flags: ["-name"], arg: "PATTERN", text: "Only names that match." },
        { flags: ["-exec"], arg: "COMMAND", text: "Run a command for each file found." },
      ],
    },
    tar: {
      text: "Packs files into an archive.",
      url: "/commands/tar/",
      options: [
        { flags: ["-c", "--create"], text: "Create an archive." },
        { flags: ["-z", "--gzip"], text: "Compress with gzip." },
        { flags: ["-f", "--file"], arg: "ARCHIVE", text: "The archive's file name." },
      ],
    },
    sudo: { text: "Runs a command as root.", url: "/commands/sudo/", options: [{ flags: ["-u", "--user"], arg: "USER", text: "Run as this user." }] },
    wc: { text: "Counts.", url: "/commands/wc/", options: [{ flags: ["-l", "--lines"], text: "Count lines." }] },
  },
  pages: ["/syntax/pipe/", "/syntax/if/"],
};

/** "text → note" of every explained part, nested parts indented. */
function notes(line: string): string[] {
  const parts = explainCommand(line, data);
  expect(parts.map((p) => p.text).join("")).toBe(line);
  const flat = (list: ExplainedPart[], indent = ""): string[] =>
    list.flatMap((p) => (p.note ? [`${indent}${p.text} → ${p.note}`, ...flat(p.inside ?? [], `${indent}  `)] : []));
  return flat(parts);
}

describe("explaining a command line", () => {
  test("commands, options, arguments, pipes", () => {
    const parts = explainCommand("grep -rn TODO src | wc -l", data);
    expect(parts.find((p) => p.text === "|")?.url).toBe("/syntax/pipe/");
    expect(parts.find((p) => p.text === "grep")?.url).toBe("/commands/grep/");
    expect(notes("grep -rn TODO src | wc -l")).toEqual([
      "grep → Prints the lines that match a pattern.",
      "-rn → -r: Search in all files of a folder. -n: Show line numbers.",
      "TODO → The pattern to look for.",
      "src → Where to look.",
      "| → A pipe: the output of the command on the left becomes the input of the one on the right.",
      "wc → Counts.",
      "-l → Count lines.",
    ]);
  });

  test("option values: apart, attached, after =, and old spellings", () => {
    expect(notes("head -n 5 log")[2]).toBe("5 → NUM for -n: print NUM lines.");
    expect(notes("head -n5 log")[1]).toBe("-n5 → Print NUM lines. Here: 5.");
    expect(notes("head --lines=5 log")[1]).toBe("--lines=5 → Print NUM lines. Here: 5.");
    expect(notes("head -5 log")[1]).toContain("the number of lines");
    expect(notes("grep -e a -e b file")).toContain("file → Where to look.");
    expect(notes("tar czf b.tar.gz docs").slice(1, 3)).toEqual([
      "czf → -c: Create an archive. -z: Compress with gzip. -f: The archive's file name.",
      "b.tar.gz → ARCHIVE for -f: the archive's file name.",
    ]);
  });

  test("a command inside another command", () => {
    expect(notes("sudo -u www grep -n x f").map((n) => n.split(" → ")[0])).toEqual(["sudo", "-u", "www", "grep", "-n", "x", "f"]);
    expect(notes("sudo -u www grep -n x f")[3]).toContain("Prints the lines");
    const exec = notes("find . -name '*.log' -exec grep -n x {} \\;");
    expect(exec).toContain("grep → Prints the lines that match a pattern.");
    expect(exec).toContain("{} → Stands for what was found.");
    expect(exec.at(-1)).toMatch(/^\\; → The end of the command that find runs/);
    expect(notes("timeout 5 head f")[2]).toBe("head → Prints the first lines.");
    expect(notes("time for f in a b; do head f; done")[1]).toMatch(/^for f → Repeats/);
  });

  test("redirections", () => {
    const n = notes("wc -l < in.txt > out.txt 2>> err.log");
    expect(n[2]).toBe("< in.txt → Reads the input from in.txt instead of the keyboard.");
    expect(n[3]).toBe("> out.txt → Writes the output to out.txt. What was in the file is replaced.");
    expect(n[4]).toBe("2>> err.log → Adds error messages to the end of err.log.");
    expect(notes("x > f 2>&1")[2]).toBe("2>&1 → Sends error messages to the same place as the output.");
    expect(notes("echo no >&2").at(-1)).toBe(">&2 → Sends the output to where the error messages go.");
    expect(notes("x &> /dev/null").at(-1)).toBe("&> /dev/null → Throws the output and the error messages away.");
    // A number that Bash chooses, kept in a variable.
    expect(notes("exec {log}> run.log")[1]).toMatch(/^\{log\}> run.log → Opens run.log for writing .* into the variable log/);
    expect(notes('echo x >&"$log"').at(-1)).toBe('>&"$log" → Sends the output to the open file whose number is in $log.');
    expect(notes("exec {log}>&-").at(-1)).toBe("{log}>&- → Closes the file whose number is in the variable log.");
    expect(notes("echo {a,b}>x").at(-1)).toBe(">x → Writes the output to x. What was in the file is replaced.");
    expect(notes("head file2>x").map((l) => l.split(" → ")[0])).toEqual(["head", "file2", ">x"]);
  });

  test("here-documents and here-strings", () => {
    const n = notes("wc -l <<EOF\none\ntwo\nEOF\nwc -l");
    expect(n[2]).toContain("up to a line with only EOF");
    expect(n[3]).toMatch(/^one\ntwo\n → The text itself; \$variables/);
    expect(n[4]).toBe("EOF → The end of the text.");
    expect(n[5]).toBe("wc → Counts.");
    expect(notes("wc <<'X'\n$a\nX")[2]).toContain("taken literally");
    expect(notes("grep a <<< \"$b\"").at(-1)).toContain("The value of the variable b, kept together by the double quotes.");
  });

  test("quotes, variables and substitutions", () => {
    expect(notes(`echo "$name"`)[1]).toBe(`"$name" → Text to print. The value of the variable name, kept together by the double quotes.`);
    expect(notes("echo $name")[1]).toContain("Without quotes, it's split at spaces");
    expect(notes("echo '$name'")[1]).toContain("exactly as it is");
    expect(notes("echo *.txt")[1]).toContain("all matching names");
    expect(notes("echo {a,b}.txt")[1]).toContain("several words");
    const sub = notes(`n=$(grep -c x f | wc -l)`);
    expect(sub[0]).toContain("Sets the variable n. The value is what the command inside prints.");
    expect(sub[1]).toBe("  grep → Prints the lines that match a pattern.");
    expect(sub.at(-1)).toBe("  -l → Count lines.");
    expect(notes("echo ${f%.txt} ${x:-none} $(( 2 * 3 )) $?")).toEqual([
      expect.stringContaining("echo → "),
      expect.stringContaining("the shortest ending that matches .txt"),
      expect.stringContaining("“none” if it's empty or not set"),
      expect.stringContaining("The result of the calculation"),
      expect.stringContaining("The exit status of the last command"),
    ]);
    expect(notes("diff <(sort a) <(sort b)")[2]).toMatch(/^ {2}sort → /);
    expect(notes("LANG=C sort f")[0]).toContain("for the next command only");
  });

  test("find -exec: what follows \\; or + is for find again", () => {
    expect(notes("find . -exec grep -n x {} \\; -name '*.txt'").slice(2)).toEqual([
      "-exec → Run a command for each file found.",
      "grep → Prints the lines that match a pattern.",
      "-n → Show line numbers.",
      "x → The pattern to look for.",
      "{} → Stands for what was found.",
      "\\; → The end of the command that find runs (the backslash keeps it from the shell).",
      "-name → Only names that match.",
      "'*.txt' → PATTERN for -name: only names that match. In single quotes: the text is taken exactly as it is.",
    ]);
    expect(notes("find . -exec wc -l {} +").at(-1)).toMatch(/^\+ → The end of the command that find runs: each time with as many/);
    expect(notes("tr ';' ','").join()).not.toContain("find runs");
  });

  test("where Bash splits words and looks for file names, and where not", () => {
    const splits = /split at spaces|matching names/;
    for (const line of ["[[ $x == *.txt ]]", "case $1 in a) ;; esac", "export PATH=$PATH:/opt/bin", "local file=$1", "wc <<< $x"]) expect(notes(line).join("\n"), line).not.toMatch(splits);
    for (const line of ["[ $x = a ]", "wc $x", "wc *.txt", "export $x"]) expect(notes(line).join("\n"), line).toMatch(splits);
    expect(notes("[[ $1 == -h ]]")[3]).toBe("-h → The text -h.");
    expect(notes("declare -A map=([a]=1)").at(-1)).toMatch(/elements of the list/);
    expect(notes('wc "${a[@]}"')[1]).toMatch(/each one stays a word of its own/);
    expect(notes('wc "${a[*]}"')[1]).toMatch(/kept together/);
  });

  test("parts of a value", () => {
    const note = (word: string) => notes(`x="${word}"; wc "${word}"`).at(-1)!.split(" → ")[1];
    expect(note("${x//\\//_}")).toMatch(/every “\/” replaced by “_”/);
    expect(note("${x/#a/b}")).toMatch(/“a” at the start replaced by “b”/);
    expect(note("${x/%a}")).toMatch(/“a” at the end removed/);
    expect(note("${a[@]:1:2}")).toMatch(/from position 1 on, but only 2 elements/);
    expect(note("${@:2}")).toMatch(/all arguments: from argument 2 on/);
    expect(note("${x: -3}")).toMatch(/the last 3 characters/);
    expect(note("${x:0:-1}")).toMatch(/without the last 1 character /);
    expect(notes("x=$((5 + 3))")[0]).toMatch(/result of the calculation/);
    expect(notes("x=$(( $(wc -l) + 3 ))")[0]).toMatch(/result of the calculation/);
  });

  test("a comment or here-document in parentheses doesn't swallow what follows", () => {
    for (const start of ["arr=(\n a # it's one\n b\n)", "x=$(cat <<EOF\nit's (fine\nEOF\n)", "x=$(wc <<< a)"]) {
      expect(notes(`${start}\nwc -l`).at(-1), start).toBe("-l → Count lines.");
    }
  });

  test("the last argument, and options written without a dash", () => {
    expect(notes("cp a b 2>/dev/null")[2]).toBe("b → Where the copy goes.");
    expect(notes("cp a b # save it")[2]).toBe("b → Where the copy goes.");
    expect(notes("cp -t dir a b").at(-1)).toBe("b → What to copy.");
    expect(notes("tar cfz a.tgz dir").slice(2)).toEqual(["a.tgz → ARCHIVE for -f: the archive's file name.", expect.stringMatching(/^dir → What goes into/)]);
    expect(notes("tar -cfz a.tgz")[1]).toMatch(/Here: z\.$/);
  });

  test("decisions, loops and tests", () => {
    const loop = notes(`for f in *.txt; do head -n 1 "$f"; done`);
    expect(loop[0]).toContain("Each time, f has the next value.");
    expect(loop.map((l) => l.split(" → ")[0])).toEqual(["for f", "in", "*.txt", ";", "do", "head", "-n", "1", '"$f"', ";", "done"]);
    const test_ = notes(`if [[ -f "$1" && $n -gt 3 ]]; then echo yes; else echo no; fi`);
    expect(test_).toContain("-f → True if this is a regular file that exists.");
    expect(test_).toContain("&& → Both sides must be true.");
    expect(test_).toContain("-gt → True if the first number is greater than the second.");
    expect(test_).toContain("else → What to do when no condition was true.");
    expect(notes(`[ -z "$a" ] && exit 1`).at(-2)).toContain("exit → ");
    expect(notes("[[ $a =~ ^(x|y)+$ ]]")).toContain("^(x|y)+$ → The regular expression.");
    const c = notes(`case "$1" in\n  start|go) echo a ;;\n  *) echo b ;;\nesac`);
    expect(c).toContain("start|go) → When it matches start or go:");
    expect(c).toContain("*) → In every other case:");
    expect(c.at(-1)).toContain("esac → ");
    expect(notes("((i++)); greet() { echo hi; }")[2]).toContain("greet() → Defines a function");
    expect(notes("for ((i = 0; i < 3; i++)); do :; done")[1]).toContain("Counts");
  });

  test("unknown things are said to be unknown", () => {
    expect(notes("frobnicate --fast x")[0]).toContain("isn't in our reference");
    expect(notes("grep --banana x")[1]).toContain("man grep");
    expect(notes("./deploy.sh now")[0]).toContain("Runs the program or script ./deploy.sh");
  });

  test("the same command under another name, and what runs another command", () => {
    expect(notes("ggrep -rn TODO src")).toEqual([expect.stringContaining("The GNU version of grep"), ...notes("grep -rn TODO src").slice(1)]);
    expect(explainCommand("ggrep x", data)[0]).toMatchObject({ text: "ggrep", command: "grep", url: "/commands/grep/" });
    expect(notes("ggrep() { echo hi; }; ggrep x").at(-2)).toContain("Runs the function ggrep");
    expect(notes("ionice -c 3 grep x y").slice(-3)).toEqual(notes("grep x y"));
    expect(notes("taskset -c 0,1 grep x y").slice(-3)).toEqual(notes("grep x y"));
    expect(notes("nginx --banana")[1]).toContain("man nginx");
  });

  test("tools whose first word says what to do", () => {
    expect(notes("docker run --rm -it -p 80:80 node:20 grep x y").slice(1)).toEqual([
      expect.stringMatching(/^run → Creates a container/), "--rm → Deletes the container when it ends.", expect.stringMatching(/^-it → -i: .* -t: /), expect.stringMatching(/^-p → /), expect.stringMatching(/^80:80 → PORTS for -p: /),
      expect.stringMatching(/^node:20 → The image/), ...notes("grep x y"), // from here on it's another command
    ]);
    expect(notes("docker compose logs -f web").slice(2)).toEqual(["logs → Prints what the containers wrote.", "-f → Goes on printing new lines.", "web → Only this service."]);
    expect(notes("git log --graph main").slice(1)).toEqual(["log → Lists the commits.", "--graph → Draws lines that show how branches split and joined.", "main → Only this branch, or commits that changed this file."]);
    expect(notes("python3 -m venv .venv").at(-1)).toBe(".venv → An argument for the program.");
    expect(notes("python3 app.py --port 80")[2]).toContain("An option for the script");
    expect(notes("git frobnicate")[1]).toBe("frobnicate → What git should do.");
  });

  test("tools: options with a number, a value that must be attached, several names, two values", () => {
    expect(notes("git log -5 --oneline")[2]).toBe("-5 → Only this many.");
    expect(notes("mysql -u root -psecret shop").slice(3)).toEqual([expect.stringMatching(/^-psecret → The password\. .* Here: secret\.$/), "shop → The database."]);
    expect(notes("mysql -u root -p shop").slice(3)).toEqual(["-p → Asks for the password.", "shop → The database."]);
    expect(notes("iptables -P INPUT DROP").slice(2)).toEqual([expect.stringMatching(/^INPUT → CHAIN for -P/), expect.stringMatching(/^DROP → TARGET for -P/)]);
    expect(notes("git tag --annotate v1.0")[2].split(" → ")[1]).toBe(notes("git tag -a v1.0")[2].split(" → ")[1]);
    expect(notes("git tag -a v1.0 -m x")[3]).toBe("v1.0 → The name.");
    expect(notes("ffmpeg -i a.mp4 -unknown b.mp4")[3]).toContain("man ffmpeg"); // not -u, -n, -k …
  });

  test("tools: words that work like options, and words after a subcommand of a subcommand", () => {
    expect(notes("ip route add default via 10.0.0.1 dev eth0").slice(4)).toEqual([
      expect.stringMatching(/^via → Over this machine/), expect.stringMatching(/^10\.0\.0\.1 → ADDRESS for via/), "dev → On this network card.", expect.stringMatching(/^eth0 → CARD for dev/),
    ]);
    expect(notes("ip link set eth0 up").at(-1)).toBe("up → Switches it on.");
    expect(notes("ip link show up").at(-1)).toBe("up → Only those that are switched on.");
    expect(notes("kubectl rollout status deployment/web").at(-1)).toMatch(/^deployment\/web → What it is about/);
    expect(notes("git log -- main")[2]).toMatch(/^-- → Files follow/);
  });

  test("tools: the options of programs without a page", () => {
    expect(notes("mkfs.ext4 -L data /dev/sdb1").slice(1)).toEqual(["-L → Gives the file system this name.", "data → NAME for -L: gives the file system this name.", "/dev/sdb1 → The partition. Everything on it is lost."]);
    expect(notes("sudo cryptsetup open /dev/sdb1 safe").slice(2)).toEqual(["open → Asks for the passphrase and makes the encrypted disk usable.", "/dev/sdb1 → The encrypted disk.", "safe → The name that it gets under /dev/mapper."]);
    expect(notes("rg -l TODO src").slice(1)).toEqual(["-l → Prints only the names of the files.", "TODO → The pattern to look for.", "src → Where to search."]);
    expect(notes("nslookup -type=MX example.com")[1]).toBe("-type=MX → Which kind of entry to ask for, such as MX for mail or TXT. Here: MX.");
    expect(notes("qpdf --empty --pages a.pdf 1-3 -- b.pdf")[5]).toBe("-- → The end of the list of pages.");
    // Those with a page, or with more in explain-tools.ts, keep what they have.
    expect(notes("systemctl restart nginx")[1]).toBe("restart → Stops a service and starts it again.");
    expect(notes("journalctl -b -1").at(-1)).toMatch(/^-1 → With -b/);
  });

  test("tools: page options that belong to one subcommand", () => {
    const page = (options: Array<[flag: string, arg: string | undefined, text: string]>) => ({ text: "x", url: "/", options: options.map(([flag, arg, text]) => ({ flags: [flag], arg, text })) });
    const own: CommandData = { pages: [], commands: { tmux: page([["-s", "NAME", "With new, give the session this name."], ["-t", "NAME", "With attach or kill-session, say which one."]]), git: page([["-c", "NAME", "With switch, create a branch."]]) } };
    const said = (line: string) => explainCommand(line, own).filter((p) => p.note).map((p) => p.note);
    expect(said("tmux new-session -s work")[2]).toBe("Give the session this name.");
    expect(said("tmux a -t work")[2]).toBe("Say which one.");
    expect(said("tmux capture-pane -s x")[2]).toContain("man tmux");
    expect(said("git switch -c new")[2]).toBe("Create a branch.");
    expect(said("git -c user.name=Ada commit")[1]).toContain("only for this command");
  });

  test("commands that run another one, or don't: taskset -p, screen, parallel, tmux", () => {
    expect(notes("taskset -cp 0,1 1234").at(-1)).toBe("1234 → The process ID of the program.");
    expect(notes("screen -dmS work grep x y").slice(-3)).toEqual(notes("grep x y"));
    expect(notes("screen -r work").at(-1)).toBe("work → The session.");
    expect(notes("parallel -j 4 wc -l ::: a b").slice(3)).toEqual([...notes("wc -l"), expect.stringMatching(/^::: → The values/), "a → One of the values for the command.", "b → One of the values for the command."]);
    const line = explainCommand("parallel 'wc -l {}; echo {}' ::: a", data).find((p) => p.text.startsWith("'"));
    expect(line?.note).toBe("A whole command line, for the shell.");
    expect(line?.inside?.filter((p) => p.command).map((p) => p.command)).toEqual(["wc", "echo"]);
    expect(notes("tmux new -d \\; split-window -h \\; attach").filter((n) => /^(\\;|split-window|attach)/.test(n))).toEqual([
      expect.stringContaining("another one follows"), "split-window → Divides the window.", expect.stringContaining("another one follows"), "attach → Shows a session again.",
    ]);
  });

  test("scripts, functions and everyday tools without a page", () => {
    expect(notes("greet() { echo hi; }; greet Ada").slice(-2)).toEqual([
      "greet → Runs the function greet, which is defined here.",
      "Ada → An argument for greet: there, it's $1.",
    ]);
    expect(notes("./deploy.sh --fast web1").slice(1)).toEqual([
      "--fast → An option for deploy.sh: what it does depends on that program.",
      "web1 → An argument for deploy.sh: there, it's $2.",
    ]);
    expect(notes("bash -x backup.sh -v").map((n) => n.split(" → ")[1])).toEqual([
      expect.stringContaining("Starts Bash"), expect.stringContaining("Prints each command"), "The script to run.", expect.stringContaining("An option for the script"),
    ]);
    expect(notes("bash -c 'echo hi'")[2]).toBe("'echo hi' → A whole command line, for the shell.");
    // Commands in quotes, for another shell: explained inside, and with a warning about double quotes.
    const inside = (line: string) => explainCommand(line, data).flatMap((p) => p.inside ?? []).filter((p) => p.note).map((p) => p.text);
    expect(inside("ssh web01 'cd /srv && df -h'")).toEqual(["cd", "/srv", "&&", "df", "-h"]);
    expect(inside("sh -c 'df -h'")).toEqual(["df", "-h"]);
    expect(inside("trap 'echo \"$file\"' EXIT")).toEqual(["echo", '"$file"']);
    expect(notes('ssh web01 "echo $HOME"')[2]).toContain("this shell puts in the values after each $");
    expect(notes('ssh web01 "echo \\$HOME"')[2]).not.toContain("this shell puts in the values");
    expect(notes("ssh web01 grep -n x log").slice(2)).toEqual(notes("grep -n x log"));
    expect(notes("bash -c 'echo \"$1\"' x lamp").slice(-2)).toEqual([expect.stringContaining("$0"), expect.stringContaining("$1")]);
    expect(notes("trap '' INT")[1]).toContain("ignored");
    // A - alone: the output, the input, or something of its own.
    expect(notes("tar -c -f - site")[3]).toContain("the output");
    expect(notes("tar -x -f -")[3]).toContain("the input");
    expect(notes("cat a - b")[2]).toMatch(/file.*stands for the input/);
    expect(notes("cd -")[1]).toBe("- → The folder you were in before.");
    expect(notes("git switch -")[2]).toBe("- → The branch you were on before.");
    expect(notes("echo -")[1]).not.toContain("the input");
    expect(notes("sed -Ei.bak 's/a/b/' f")[1]).toMatch(/^-Ei\.bak → -E: .* -i: Changes the file itself, and keeps a copy .* with \.bak/);
    expect(notes("chmod -x run.sh")[1]).toBe("-x → The permissions to set. Takes away from everyone the permission to run it (for a folder: enter it).");
    expect(notes("find . ! -name x")[2]).toContain("Not:");
    expect(notes("dd if=a.img of=/dev/sdb")[1]).toContain("read from");
    expect(notes("grep -rnh x .")[1]).toContain("-h: Leaves out the file names.");
    expect(notes("while read -r l; do :; done < <(head f)")).toContain("  head → Prints the first lines.");
  });

  test("options that belong to a part of the line, not to the first command", () => {
    const all = commandData(loadDocs().docs);
    // Each line, and what must be said about one of its words.
    const cases: Array<[line: string, word: string, note: RegExp]> = [
      ["docker run --rm alpine ls -l /etc", "-l", /one entry per line/],
      ['docker run -it --entrypoint sh nginx -c "echo hi"', '"echo hi"', /whole command line, for the shell/],
      ["git commit -C HEAD~1", "-C", /Takes the message/],
      ["git -C /srv status", "-C", /Work in this folder/],
      ["sudo A=1 make", "A=1", /Sets this variable for the command/],
      ["kill -9 -1234", "-1234", /whole group of processes/],
      ["ssh -4 -p 22 host", "host", /machine to log in to/],
      ["ssh -4 -p 22 host", "-4", /Only over IPv4/],
      ["grep -e foo f.txt", "f.txt", /Where to look/],
      ["grep f.txt -e foo", "f.txt", /Where to look/],
      ["pnpm -w add -D vite", "add", /Installs packages/],
      ["iptables -A OUTPUT --dport 443", "--dport", /goes to this port/],
      ["yum list installed", "installed", /Only those that are installed/],
      ["ls ~ada", "~ada", /home folder of the user ada/],
      ["nc -l 8080", "8080", /port to listen on/],
      ["man 5 crontab", "5", /section of the manual/],
      ["vim +12 f", "+12", /Goes to line 12/],
      ["tail +5 f", "+5", /everything from line 5 on/],
      ["echo ${!x}", "${!x}", /variable whose name is in x/],
      ["echo ${x@Q}", "${x@Q}", /with quotes around it/],
      ['echo "${a[${#a[@]}-1]}"', '"${a[${#a[@]}-1]}"', /element \$\{#a\[@\]\}-1 of the array a/],
      ["echo ${date +%A}", "${date +%A}", /write \$\(…\)/],
      ["echo ${!pre*}", "${!pre*}", /names of all variables that start with pre/],
      ["cat <&3", "<&3", /input from file descriptor 3/],
      ["exec 3<> f", "3<> f", /reading and writing/],
      ["$ ls -l", "$", /The prompt/],
      ["ada@pc:~$ cat f", "ada@pc:~$", /The prompt/],
      ["gzip -d a.gz", "a.gz", /compressed file/],
      ["head -20 f", "-20", /number of lines/],
      ["curl --banana 5 https://x", "5", /^Perhaps the value of --banana, .* Otherwise: the address/],
      ["grep --banana x f", "f", /Where to look/],
      ["find . -banana 5", "5", /^Perhaps the value of -banana, which we don't know\.$/],
      ["time A=1 env", "A=1", /for the next command only/],
      ["awk '{print}' f -f p.awk", "'{print}'", /The awk program/],
      ["% ls", "%", /The prompt/],
      ["ps u -p 1", "u", /^With its user/],
      ["exec <&-", "<&-", /Closes the input/],
      ["tar -cQzf a.tgz docs", "a.tgz", /^ARCHIVE for -f/],
      ["git status -C /tmp", "-C", /Look for it in man git/],
      ["log::info() { local x=$1; }", "log::info()", /Defines a function/],
    ];
    for (const [line, word, note] of cases) expect(explainCommand(line, all).find((p) => p.text.trim() === word)?.note, `${word} in ${line}`).toMatch(note);
    // Names that every JavaScript object has aren't commands.
    for (const name of ["constructor", "toString", "__proto__"]) expect(notes(`${name} -x`)[0]).toMatch(/isn't in our reference/);
    expect(notes("A=1 B=2 make").slice(0, 2)).toEqual([expect.stringContaining("Sets the variable A for the next command only"), expect.stringContaining("Sets the variable B for the next command only")]);
    expect(notes('x=$(case $1 in a) echo A;; esac); echo "$x"')[0]).toMatch(/^x=\$\(case \$1 in a\) echo A;; esac\) → Sets the variable x/);
  });

  test("warnings: what can't be undone, code from elsewhere, silent mistakes", () => {
    const warn = (line: string) => commandWarnings(line, explainCommand(line, data)).map((w) => w.text);
    const cases: Array<[line: string, warning: RegExp]> = [
      ["rm -rf /", /whole system folder/],
      ["sudo rm -rf ~", /whole system folder/],
      ["rm -r build", /no trash can/],
      ["rm *.log", /ls in place of rm/],
      ['rm -rf "$dir"/cache', /variable dir is empty/],
      ["find . -delete -name '*.tmp'", /before the tests/],
      ["dd if=a.iso of=/dev/sdb", /whole disk/],
      ["sudo parted /dev/sdb mklabel gpt", /divides a disk/],
      ["ionice -c 3 rm -r build", /no trash can/],
      ["sudo shutdown -h now", /can't be switched on/],
      ["sudo userdel -r ada", /home folder too/],
      ["sudo iptables -F", /rules of the firewall/],
      ["sudo ufw enable", /lock yourself out/],
      ["docker system prune -a --volumes", /data in volumes/],
      ["docker compose down -v", /data in them/],
      ["docker volume rm data", /data in the volume/],
      ["docker rm -f $(docker ps -aq)", /all containers/],
      ["sudo systemctl poweroff", /can't be switched on/],
      ["sudo init 0", /can't be switched on/],
      ["sudo deluser --remove-home ada", /home folder too/],
      ["sudo iptables -F INPUT", /the list INPUT\. If everything/],
      ["sudo iptables -t nat -F", /the table nat, also those that other programs need/],
      ["sudo iptables -P INPUT DROP", /lock yourself out/],
      ["sudo ufw --force enable", /lock yourself out/],
      ["sudo cryptsetup luksFormat /dev/sdb1", /lsblk twice/],
      ["dropdb shop", /whole database/],
      ["git restore .", /aren't committed/],
      ["git checkout -- a.txt", /aren't committed/],
      ["cat x > /dev/sda", /whole disk/],
      ["curl -fsSL https://get.example.com | sudo bash", /without showing it/],
      ["curl -s https://x.example | tee log | sh", /without showing it/],
      ["bash <(curl -s https://x.example)", /without showing it/],
      ["curl -s https://x.example | bash -euo pipefail", /without showing it/],
      ["curl -s https://x.example | bash -s -- --yes", /without showing it/],
      ['eval "$(curl -s https://x.example)"', /without showing it/],
      ["source <(curl -s https://x.example)", /without showing it/],
      ["file = notes.txt", /without spaces/],
      ["sudo wipefs -a /dev/sdb", /lsblk twice/],
      ["git clean -fd", /with -n first/],
      ["grep -e x f > f", /empties f /],
      ['sh -c "$(curl -fsSL https://x.example/install.sh)"', /without showing it/],
      [":(){ :|:& };:", /fork bomb/],
      ["chmod -R 777 /var/www", /Every user/],
      ["kill -9 123", /without -9 first/],
      ["crontab -r", /whole crontab/],
      ["git push --force", /history on the server/],
      ["sort a.txt > a.txt", /empties a\.txt/],
      ["cat a.txt | sort > a.txt", /empties a\.txt/],
      ["sudo echo x > /etc/hosts", /sudo tee FILE/],
      ["sudo echo x >> /etc/hosts", /sudo tee -a FILE/],
      ["git -C /srv/app reset --hard origin/main", /aren't committed/],
      ["git --no-pager -c a.b=c reset --hard", /aren't committed/],
      ["git -C /srv/app clean -fdx", /with -n first/],
      ["git clean --force -d", /with -n first/],
      ["git push -uf origin main", /history on the server/],
      ["git push origin +main", /history on the server/],
      ["git checkout -f", /aren't committed/],
      ["git switch --discard-changes main", /aren't committed/],
      ["find . -exec rm {} \\;", /every file that find/],
      ["find . -name '*.log' -exec rm -f {} + -print", /every file that find/],
      ["find . -print0 | xargs -0 rm -f", /the list that comes through the pipe/],
      ["sudo cp debian.iso /dev/sdb", /Writes over a whole disk/],
      ["cat debian.iso | sudo tee /dev/sdb > /dev/null", /Writes over a whole disk/],
      ["sudo sgdisk -l table.bak /dev/sdb", /divides a disk/],
      ["sudo ls 2>> /var/log/x", /sudo tee -a FILE/],
      ["curl -s https://x.example | php -- --install-dir=bin", /without showing it/],
      ["sudo blkdiscard /dev/nvme0n1", /Writes over a whole disk/],
      ["sudo badblocks -wsv /dev/sdb", /Writes over a whole disk/],
      ["sudo sgdisk --zap-all /dev/sdb", /divides a disk/],
      ["sudo mke2fs -t ext4 /dev/sdb1", /divides a disk/],
      ["sudo lvremove /dev/vg/data", /a logical volume and everything on it/],
      ["sudo zpool destroy tank", /whole pool/],
      ["sudo zfs destroy -r tank/data", /part of the pool/],
      ["sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sda /dev/sdb", /these disks is lost/],
      ["curl -sS https://getcomposer.org/installer | php", /without showing it/],
      ["curl -s https://x.example | ash", /without showing it/],
      ["sudo ufw --force reset", /firewall off/],
      ["sudo nft flush ruleset", /rules of the firewall/],
      ["kubectl -n x delete namespace prod", /the namespace with everything/],
      ["kubectl delete pods --all", /kubectl get pods shows/],
      ["redis-cli FLUSHALL", /everything in this database/],
      ["psql -c 'DROP DATABASE shop'", /whole table or database/],
      ['mysql shop -e "delete from users;"', /every row/],
      ["for f in $(ls *.jpg); do echo $f; done", /split at spaces/],
      ["echo “hi”", /typographic/],
      ["ls –l", /long dash/],
      ["sed -iE 's/a+/b/' f", /copy called FILEE/],
      ["name = Ada", /without spaces/],
      ["[[-f x ]]", /space after \[\[/],
      ['if ["$a" = b ]; then echo x; fi', /space after \[,/],
    ];
    for (const [line, warning] of cases) expect(warn(line), line).toEqual(expect.arrayContaining([expect.stringMatching(warning)]));
    for (const line of [
      'echo "rm -rf /"', "grep -r 'rm -rf /' .", "rm notes.txt", "rm -i *.log", "curl -o x.sh https://x.example", "curl -s https://x.example | jq .", "sort a.txt > b.txt",
      'eval "$(ssh-agent -s)"', "chmod 755 run.sh", "chmod =r notes.txt", "chmod = secret.txt", "chmod +rwx run.sh", "jq '.[] | [.a, .b]' f.json", "for f in *.jpg; do rm -- \"$f\"; done", "echo hi | sudo tee /etc/motd", "sort -o a.txt a.txt", "kill 123", "sed -i.bak 's/a/b/' f", "sed -Ei 's/a/b/' f", "git push", "a=1 b=2 ls",
      "curl -s https://x.example | python3 -m json.tool", "curl -s https://x.example | perl -ne 'print if /a/'", 'bash deploy.sh "$(curl -s https://x.example)"',
      "echo ===== Done =====", "grep = settings.ini", "tr = ' ' < f", 'echo "It’s done"', "ls # the “big” ones", "sudo fdisk -l", "wipefs /dev/sdb1", "rm './*'", "git clean -nfd", "grep error app.log > error",
      "sudo shutdown -r now", "sudo shutdown -c", "sudo sfdisk -d /dev/sda > table.txt", "sudo parted -l", "sudo iptables -L -n", "docker ps -a",
      "shutdown --show", "sudo systemctl reboot", "docker network prune", "docker compose down", "sudo ufw --dry-run enable", "git restore --staged a.txt", "git checkout main", "sudo iptables -P INPUT ACCEPT", "mkswap /swapfile",
      "git push --force-with-lease", "git push origin main", "git -C /srv/app status", "git clean -n", "git switch -c fix", "find . -ok rm {} \\;", "find . -exec rm -i {} \\;", "find . -exec grep -l x {} +", "ls | xargs -p rm",
      "sudo cp /dev/sda disk.img", "echo x | tee a.txt", "sudo sgdisk -p /dev/sda", "sudo mkfs.ext4 -n /dev/sdb1", "mkfs.ext4 --help", "sudo mdadm --detail /dev/md0", "zfs list", "curl -s https://x.example | php -l", "sudo badblocks -sv /dev/sdb", "ufw --dry-run reset", "git clean --force --dry-run", "curl -s https://x.example | php -r 'echo 1;'",
      "sudo ufw status", "sudo nft list ruleset", "kubectl delete pod web-1", "kubectl get pods --all-namespaces", "redis-cli get x", "psql -c 'SELECT 1'", "mysql -e 'DELETE FROM users WHERE id = 3'", "sudo ls >> ~/list.txt",
      "echo It’s done", 'echo "Prix : 5 €"', 'echo "Be kind. —Unknown"', 'if [ "$name" == "Ada" || "$name" == "Bob" || "$name" == "Cy" ]; then echo x; fi',
    ]) expect(warn(line), line).toEqual([]);
  });

  test("never hangs or loses text on unfinished or strange input", () => {
    for (const line of [
      "", " ", "'", '"', "`", "$(", "${", "$((", "echo $(", 'echo "$(ls', "a | | b", ")", "((", "[[", "[", "for", "for x", "for x in", "case", "case x in", "case x in a", ";;",
      "<", ">", "<<", "<<<", "<<EOF", "<<EOF\nabc", "2>&", "&>", "\\", "echo \\", "x=(", "x=(a b)", "f() {", "a=b=c", "echo 'it''s'", "$", "$$", "echo $'a\\'b'", "!", "! grep x", "{ a; }", "é→😀 | ls", "\n\n", "a\\\nb",
      "function", "select", "tar", "ps aux", "kill -9 12", "find . -exec", "sudo", "xargs -I{} echo {}", "echo \"a\"'b'$c", "[ a > b ]", "[[ a < b ]]", "if", "while read -r l; do echo \"$l\"; done < <(ls)",
    ]) {
      expect(explainCommand(line, data).map((p) => p.text).join(""), JSON.stringify(line)).toBe(line);
    }
  });
});

describe("colouring Bash code", () => {
  test("keeps every character", () => {
    for (const code of ["", "echo 'a", 'echo "$x', "cat <<EOF\n$a\nEOF\n", "# only", "a=1 b=\"x y\" cmd", "case $x in a) b;; esac", "echo ${a:-\"b c\"}", "<<", "x=$(ls | wc -l)"]) {
      expect(tokenize(code).map((t) => t.text).join(""), JSON.stringify(code)).toBe(code);
    }
  });

  test("escapes HTML", () => {
    expect(highlightBash('echo "<b>" > a&b')).not.toMatch(/<b>|&b/);
  });

  test("tells commands, options, variables, strings and comments apart", () => {
    const kinds = (code: string) => tokenize(code).filter((t) => t.kind !== "plain").map((t) => `${t.kind}:${t.text}`);
    expect(kinds('ls -l "$dir" # all')).toEqual(["command:ls", "option:-l", 'string:"', "variable:$dir", 'string:"', "comment:# all"]);
    expect(kinds("if grep -q x; then")).toEqual(["keyword:if", "command:grep", "option:-q", "operator:;", "keyword:then"]);
  });
});

describe("search", () => {
  const e = (title: string, kind: SearchEntry["kind"], text = "", words = ""): SearchEntry => ({ title, kind, text, words, url: `/${title}/` });
  const entries = [
    e("grep", "Command", "Print the lines that match a pattern.", "search find text"),
    e("find", "Command", "Find files by name, type, size and age.", "search locate"),
    e("rm", "Command", "Delete files and folders.", "delete remove"),
    e("Permission denied", "Error message", "You aren't allowed to read, change or run this.", "chmod sudo"),
    e("$? the exit status", "Bash syntax", "Whether the last command succeeded.", "exit-status return code"),
    e("Lost spreadsheet", "Course", "Finding files by name · Part 2", "find"),
    e("Loop over files", "Guide", "How to do something for every file.", "for loop spaces"),
  ];
  const titles = (q: string) => searchPages(entries, q).map((x) => x.title);

  test("the page with that name comes first", () => {
    expect(titles("find")[0]).toBe("find");
    expect(titles("GREP")).toEqual(["grep"]);
    expect(titles("$?")).toEqual(["$? the exit status"]);
    expect(titles("rm")[0]).toBe("rm");
  });

  test("finds by keywords and whole questions", () => {
    expect(titles("delete")[0]).toBe("rm");
    expect(titles("how to loop over files in bash")[0]).toBe("Loop over files");
    expect(titles("permission")[0]).toBe("Permission denied");
    expect(titles("")).toEqual([]);
    expect(titles("the")).toEqual(expect.any(Array));
    expect(titles("qwerty")).toEqual([]);
    expect(titles("rm qwerty")[0]).toBe("rm"); // nothing has both words: the closest page
  });

  test("a pasted command line leads to its command and to the explainer", () => {
    for (const line of ["rm -rf build", "sudo rm -r ~/old", "$ rm *.tmp"]) {
      const [first, second] = searchPages(entries, line);
      expect(first.title, line).toBe("rm");
      expect(second, line).toMatchObject({ title: line, url: `/explain/#${encodeURIComponent(line)}` });
    }
    expect(titles("find files by name")).not.toContain("find files by name");
  });
});

describe("quiz schedule", () => {
  const now = new Date("2026-01-10T12:00:00Z");
  test("right answers come back later and later, wrong ones at once", () => {
    let d = answered({}, "a", true, now);
    expect(d.a).toEqual({ box: 1, due: "2026-01-11T12:00:00.000Z" });
    d = answered(d, "a", true, now);
    expect(d.a).toEqual({ box: 2, due: "2026-01-13T12:00:00.000Z" });
    d = answered(d, "a", false, now);
    expect(d.a).toEqual({ box: 0, due: now.toISOString() });
    for (let i = 0; i < 20; i++) d = answered(d, "a", true, now);
    expect(d.a.box).toBe(6);
  });

  test("what's due comes first, then what's new, then nothing", () => {
    const ids = ["a", "b", "c"];
    const d = answered(answered({}, "b", false, now), "a", true, now);
    expect(nextQuestion(ids, d, [], now)).toBe("b");
    expect(nextQuestion(ids, d, ["b"], now)).toBe("c");
    expect(nextQuestion(["a"], d, [], now)).toBeUndefined();
    expect(nextQuestion(["b"], d, ["b"], now)).toBe("b"); // nothing else to ask
  });

  test("bad saved data is ignored", () => {
    for (const raw of [null, "x", "[]", "null", '{"a":null}', '{"a":{"box":-1,"due":"x"}}']) expect(parseQuiz(raw)).toEqual({});
  });

  test("two browsers' answers are combined", () => {
    const a = answered({}, "x", true, now);
    const b = { y: answered({}, "y", true, now).y, x: { box: 0, due: now.toISOString() } };
    expect(mergeQuiz(a, b)).toEqual({ x: a.x, y: b.y });
  });
});

describe("a script in a link", () => {
  test("round-trips, with any characters", async () => {
    const script = "#!/bin/bash\necho \"Grüße, $1 → 😀\"\n".repeat(20);
    const fragment = (await toFragment(script))!;
    expect(fragment).toMatch(/^#script=[\w-]+$/);
    expect(fragment.length).toBeLessThan(200);
    expect(await fromFragment(fragment)).toBe(script);
    expect(await fromFragment((await toFragment(""))!)).toBe("");
  });

  test("damaged and foreign links give nothing", async () => {
    const good = (await toFragment("echo hello world, this is a script"))!;
    for (const bad of ["", "#", "#about", "#script=", "#script=%%%", good.slice(0, -9), "#script=AAAA"]) expect(await fromFragment(bad), bad).toBeUndefined();
  });

  test("there is a link only for what can be opened again", async () => {
    const longest = "é".repeat(MAX_SCRIPT / 2); // it's the bytes that count
    expect(await fromFragment((await toFragment(longest))!)).toBe(longest);
    expect(await toFragment(`${longest}a`)).toBeUndefined();
  });

  test("a tiny link can't unpack to something huge", async () => {
    const packed = deflateRawSync("a".repeat(5_000_000)).toString("base64url");
    expect(packed.length).toBeLessThan(10_000);
    expect(await fromFragment(`#script=${packed}`)).toBeUndefined();
  });
});

class MemoryStorage {
  items = new Map<string, string>();
  getItem = (key: string) => this.items.get(key) ?? null;
  setItem = (key: string, value: string) => void this.items.set(key, value);
  key = (i: number) => [...this.items.keys()][i] ?? null;
  get length() {
    return this.items.size;
  }
}

describe("moving progress", () => {
  test("a file from one browser is combined with what another one has", () => {
    const from = new MemoryStorage();
    from.setItem(STORAGE_KEY, JSON.stringify({ solved: { a: "2026-01-02", b: "2026-01-03" }, hints: { a: 1 } }));
    from.setItem(QUIZ_KEY, JSON.stringify({ q: { box: 2, due: "2026-02-01T00:00:00Z" } }));
    const to = new MemoryStorage();
    to.setItem(STORAGE_KEY, JSON.stringify({ solved: { a: "2026-01-01", c: "2026-01-04" }, hints: { a: 3, c: 1 } }));
    expect(readExport(to, writeExport(from))).toEqual({ solved: 2, scriptsLeftOut: 0 });
    expect(JSON.parse(to.getItem(STORAGE_KEY)!)).toEqual({ solved: { a: "2026-01-01", b: "2026-01-03", c: "2026-01-04" }, hints: { a: 3, c: 1 } });
    expect(JSON.parse(to.getItem(QUIZ_KEY)!)).toEqual({ q: { box: 2, due: "2026-02-01T00:00:00Z" } });
  });

  test("other files are refused and change nothing", () => {
    const to = new MemoryStorage();
    for (const text of ["", "hello", "[]", "null", "{}", '{"format":"other"}']) expect(() => readExport(to, text), text).toThrow(/progress file/);
    expect(to.items.size).toBe(0);
    expect(() => readExport(to, '{"format":"learnbash-progress","progress":{"solved":{"a":5}}}')).not.toThrow();
    expect(mergeProgress({ solved: {}, hints: {} }, { solved: {}, hints: {} })).toEqual({ solved: {}, hints: {} });
  });

  test("a text with changes is the same text, another one isn't", () => {
    const text = "#!/bin/bash\n\necho one\necho two\n";
    for (const after of [text, `${text}echo three\n`, "#!/bin/bash\necho two\n", "#!/bin/bash\n\necho 1\necho two\n"]) expect(isContinued(text, after), after).toBe(true);
    for (const after of ["", "echo other\n", "#!/bin/bash\n\nls\n"]) expect(isContinued(text, after), after).toBe(false);
    expect(isContinued("", "echo one\n")).toBe(true); // there was nothing to lose
  });

  test("the learner's scripts come along, next to the ones that are there", () => {
    const [from, to] = [new MemoryStorage(), new MemoryStorage()];
    new Drafts("greet:greet.sh", from).record("echo from the laptop");
    new Drafts("greet:greet.sh", to).record("echo from the desktop");
    new Drafts("other:other.sh", from).record("echo other");
    readExport(to, writeExport(from));
    expect(new Drafts("greet:greet.sh", to).versions()).toEqual(["echo from the desktop", "echo from the laptop"]);
    expect(new Drafts("other:other.sh", to).versions()).toEqual(["echo other"]);
    readExport(to, writeExport(from)); // once more changes nothing
    expect(new Drafts("greet:greet.sh", to).versions()).toHaveLength(2);
    expect(() => readExport(to, '{"format":"learnbash-progress","scripts":{"a:b":7,"../x":["y"]}}')).not.toThrow();
    expect([...to.items.keys()].filter((k) => k.startsWith("learnbash:draft"))).toHaveLength(2);
  });

  test("no script is lost, however many versions there are on both sides", () => {
    const [from, to] = [new MemoryStorage(), new MemoryStorage()];
    const write = (storage: MemoryStorage, where: string) => {
      const drafts = new Drafts("greet:greet.sh", storage);
      for (const n of [1, 2, 3, 4, 5]) {
        drafts.close();
        drafts.record(`echo ${where} ${n}`);
      }
    };
    write(from, "laptop");
    write(to, "desktop");
    expect(readExport(to, writeExport(from))).toEqual({ solved: 0, scriptsLeftOut: 0 });
    const both = new Drafts("greet:greet.sh", to);
    expect(both.versions()).toHaveLength(10);
    // The latest ones of both first: those are offered first.
    expect(both.versions().slice(0, 4)).toEqual(["echo desktop 5", "echo laptop 5", "echo desktop 4", "echo laptop 4"]);
    // Going on writing takes away the oldest one at a time, not all that are more than usual.
    for (const text of ["e", "ec", "echo", "echo new"]) both.record(text);
    expect(both.versions()).toHaveLength(10);
    expect(both.versions()[0]).toBe("echo new");
    expect(both.versions().at(-1)).toBe("echo desktop 1");
  });

  test("scripts that don't fit are counted, and the rest is there", () => {
    const [from, to] = [new MemoryStorage(), new MemoryStorage()];
    from.setItem(STORAGE_KEY, JSON.stringify({ solved: { a: "2026-01-02" }, hints: {} }));
    new Drafts("big:big.sh", from).record("x".repeat(5000));
    new Drafts("small:small.sh", from).record("echo small");
    const { setItem } = to;
    to.setItem = (key, value) => {
      if (value.length > 4000) throw new DOMException("full", "QuotaExceededError");
      setItem(key, value);
    };
    expect(readExport(to, writeExport(from))).toEqual({ solved: 1, scriptsLeftOut: 1 });
    expect(new Drafts("small:small.sh", to).versions()).toEqual(["echo small"]);
    to.setItem = () => { throw new Error("blocked"); };
    expect(() => readExport(to, writeExport(from))).toThrow(/doesn't let the page save/);
  });

  test("the latest answer to a quiz question counts, also when it was wrong", () => {
    const now = new Date("2026-05-01T12:00:00Z");
    const known = answered(answered({}, "q", true, new Date("2026-04-01T12:00:00Z")), "q", true, new Date("2026-04-10T12:00:00Z"));
    const missed = answered(known, "q", false, now);
    expect(mergeQuiz(known, missed)).toEqual(missed);
    expect(mergeQuiz(missed, known)).toEqual(missed);
  });

  test("two tabs don't undo each other's progress", () => {
    const storage = new MemoryStorage();
    const [one, two] = [new ProgressStore(storage), new ProgressStore(storage)];
    one.markSolved("a");
    two.markSolved("b");
    one.markSolved("c");
    const fresh = new ProgressStore(storage);
    for (const id of ["a", "b", "c"]) expect(fresh.isSolved(id), id).toBe(true);
  });
});

describe("scripts kept in the browser", () => {
  test("what is written replaces itself, and nothing earlier", () => {
    const storage = new MemoryStorage();
    const first = new Drafts("x:a.sh", storage);
    for (const text of ["e", "ec", "echo", "echo one"]) first.record(text);
    expect(first.versions()).toEqual(["echo one"]);

    const nextVisit = new Drafts("x:a.sh", storage);
    nextVisit.record("e"); // a letter typed by accident
    expect(nextVisit.versions()).toEqual(["e", "echo one"]);
    nextVisit.resume("echo one");
    nextVisit.record("echo one, changed");
    expect(nextVisit.versions()).toEqual(["echo one, changed", "e"]);
  });

  test("emptying the file, or closing it, starts another version", () => {
    const drafts = new Drafts("x:a.sh", new MemoryStorage());
    drafts.record("echo one");
    drafts.record(" \n");
    drafts.record("echo two");
    drafts.close();
    drafts.record("echo three");
    expect(drafts.versions()).toEqual(["echo three", "echo two", "echo one"]);
    for (let i = 0; i < 9; i++) {
      drafts.close();
      drafts.record(`echo number ${i}`);
    }
    expect(drafts.versions()).toHaveLength(5);
  });

  test("without storage, or with something odd in it, there is nothing", () => {
    const blocked = new Drafts("x:a.sh", { getItem: () => { throw new Error("blocked"); }, setItem: () => { throw new Error("blocked"); } });
    expect(() => blocked.record("echo")).not.toThrow();
    expect(blocked.versions()).toEqual([]);
    for (const raw of ["", "{}", "7", '[1,null,""]', "echo"]) expect(parseVersions(raw), raw).toEqual([]);
  });
});

test("the exercise of the day: each once before any returns", () => {
  for (const count of [1, 2, 78, 100]) {
    const items = Array.from({ length: count }, (_, i) => i);
    const seen = items.map((i) => ofTheDay(items, new Date(2027, 0, 1 + i, 23, 59)));
    expect(new Set(seen).size).toBe(count);
  }
  expect(ofTheDay([])).toBeUndefined();
  expect(ofTheDay([1, 2, 3], new Date(2027, 0, 5, 0, 1))).toBe(ofTheDay([1, 2, 3], new Date(2027, 0, 5, 23, 59)));
});

describe("where should I start?", () => {
  const answers = (marks: string): Answer[] => [...marks].map((m, i) => ({ part: `p${i + 1}`, right: m === "+" }));

  test("two misses in a row end it, or the last question", () => {
    expect(isOver(answers("+"), 16)).toBe(false);
    expect(isOver(answers("-"), 16)).toBe(false);
    expect(isOver(answers("--"), 16)).toBe(true);
    expect(isOver(answers("+-+-"), 16)).toBe(false);
    expect(isOver(answers("+++"), 3)).toBe(true);
  });

  test("the first miss is where to start", () => {
    expect(advise(answers("--"))).toEqual({ start: "p1", known: [], later: [] });
    expect(advise(answers("++-+--"))).toEqual({ start: "p3", known: ["p1", "p2"], later: ["p4"] });
    expect(advise(answers("+++"))).toEqual({ known: ["p1", "p2", "p3"], later: [] });
  });
});

describe("cron schedules", () => {
  const job = (line: string) => {
    const j = parseCron(line);
    if (typeof j === "string") throw new Error(`${line}: ${j}`);
    return j;
  };

  test("the table on the page says what the code says", () => {
    const html = fs.readFileSync(new URL("../cron/index.html", import.meta.url), "utf8");
    const rows = [...html.matchAll(/<a href="#([^"]+)"><code class="nw">([^<]+)<\/code><\/a><\/td><td>([^<]+)</g)];
    expect(rows.length).toBeGreaterThan(10);
    for (const [, hash, line, words] of rows) {
      expect(decodeURIComponent(hash)).toBe(line);
      expect(describeCron(job(line)), line).toBe(words);
    }
  });

  test("in words", () => {
    for (const [line, words] of [
      ["@daily /x", "At 00:00 every day."],
      ["15 9-17 * * 1-5", "Every hour from 09:15 to 17:15, from Monday to Friday."],
      ["*/7 * * * *", "Every hour at the minutes 0, 7, 14, … and 56."],
      ["0 12 * 3-10 6,0", "At 12:00 on Saturday and Sunday from March to October."],
      ["0 0 1,15 * 1", "At 00:00 on the 1st and 15th of every month, and also on every Monday."],
      ["0 0 */2 * 1", "At 00:00 on the 1st, 3rd, 5th, … and 31st of every month, but only if it is a Monday."],
      ["0 8 1-31 * 1", "At 08:00 every day."], // neither field has a *, so either is enough
      ["0 0 * * 7", "At 00:00 every Sunday."],
      ["5,35 8-18 * JAN mon", "At the minutes 5 and 35 of the hours from 08 to 18, every Monday in January."],
    ]) expect(describeCron(job(line)), line).toBe(words);
  });

  // `crontab -T` of cronie 1.7.2 refuses these too, except the ranges that go past the end and ~.
  test("mistakes in the fields", () => {
    for (const [line, message] of [
      ["", "five time fields"], ["* * * *", "only 4"], ["0 25 * * *", "from 0 to 23"], ["0 0 0 * *", "from 1 to 31"], ["*/0 * * * *", "step of 0"],
      ["5/15 * * * *", "5-59/15 or */15"], ["0 22-2 * * *", "22-23,0-2"], ["0 0 * * fri-mon", "5-6,0-1"], ["1,2, * * * *", "minute"], ["0 0 ? * 1", "day of the month"],
      ["0 0 * january *", "month"], ["@every_minute x", "@hourly"], ["PATH=/bin:/usr/bin", "variable"], ["# 0 3 * * * x", "comment"], ["~ * * * *", "random"],
      ["0 0 12 * * ?", "Write: 0 12 * * *"], ["0 0 12 ? * MON-FRI", "Write: 0 12 * * MON-FRI"], ["0 10 ? * MON *", "Write: 0 10 * * MON"],
    ]) {
      const result = parseCron(line);
      expect(typeof result, line).toBe("string");
      expect(result, line).toContain(message);
    }
  });

  // The numbers of AWS and Quartz: 1 is Sunday, 7 is Saturday. A/N there means "from A on, every N".
  test("schedules of other programs are translated, not just shortened", () => {
    const written = (line: string) => /Write: (\S+ \S+ \S+ \S+ \S+)(?= |$)/.exec(parseCron(line) as string)?.[1];
    for (const [line, days] of [
      ["0 10 ? * 2 *", [1]], ["0 10 ? * 1 *", [0]], ["0 10 ? * 7 *", [6]], ["0 10 ? * 2-6 *", [1, 2, 3, 4, 5]], ["0 10 ? * 1,4,7 *", [0, 3, 6]], ["0 10 ? * 1-7 *", [0, 1, 2, 3, 4, 5, 6]],
      ["0 10 ? * MON-FRI *", [1, 2, 3, 4, 5]], ["0 10 ? * 2-6/2 *", [1, 3, 5]], ["0 10 ? * 2/2 *", [1, 3, 5]], ["0 10 ? * */2 *", [0, 2, 4, 6]], ["cron(0 10 ? * 2 *)", [1]], ["0 0 10 ? * 2", [1]], ["0 0 10 ? * 2 2027", [1]],
    ] as const) {
      const fields = written(line);
      expect(fields, line).toBeDefined();
      expect(job(fields!).schedule!.weekdays, line).toEqual(days);
      expect(job(fields!).schedule!.hours, line).toEqual([10]);
    }
    for (const [line, fields] of [
      ["0/15 * * * ? *", "*/15 * * * *"], ["5/20 8-18 ? * MON-FRI *", "5-59/20 8-18 * * MON-FRI"], ["0 0/6 1/5 1/3 ? *", "0 */6 */5 */3 *"], ["0 0/5 14 * * ?", "*/5 14 * * *"], ["0 0 12 * * ? 2027", "0 12 * * *"],
    ]) {
      expect(written(line), line).toBe(fields);
      expect(typeof parseCron(fields), fields).toBe("object");
    }
    expect(parseCron("0 10 ? * 2 *")).toContain("1 is Sunday");
    expect(parseCron("0 10 ? * MON *")).not.toContain("Sunday");
    // Spring writes the seconds too, but counts the weekdays as cron does.
    expect(parseCron("0 0 10 ? * 2")).toContain("Spring");
    expect(written("0 0 10 ? * 0")).toBe("0 10 * * 0");
    expect(parseCron("0 0 10 ? * 1/2")).toMatch(/stays 1-7\/2\.\) Write: 0 10 \* \* \*\/2$/); // Spring: Monday, Wednesday, Friday, Sunday
    expect(parseCron("0 0 10 ? * */2")).not.toContain("Spring counts");
    // cron has nothing for these: no line that would run on other days.
    for (const line of ["0 10 ? * 6#3 *", "0 10 ? * 6L *", "0 10 L * ? *", "0 10 15W * ? *", "0 0 10 LW * ?"]) {
      expect(written(line), line).toBeUndefined();
      expect(parseCron(line), line).toContain("cron has no");
    }
    expect(parseCron("0 25 ? * 2 *")).toContain("from 0 to 23");
    expect(parseCron("0 10 ? * 8 *")).toContain("from 0 to 7");
    expect(parseCron("0 10 ? * 2 /x")).toMatch(/^"\?" isn't/); // a mistake in a line for cron, not a schedule for AWS
    expect(parseCron("0 10 ? * 6-2 *")).toContain("5-6,0-1");
  });

  test("what is suggested in place of a mistake works, and means the same", () => {
    for (const [line, days, hours] of [
      ["0 22-4/2 * * *", undefined, [0, 2, 4, 22]], ["0 22-2 * * *", undefined, [0, 1, 2, 22, 23]], ["0 23-0 * * *", undefined, [0, 23]],
      ["0 0 * * 7/2", [0, 2, 4, 6]], ["0 0 * * 7-2", [0, 1, 2]], ["0 0 * * 7-4/2", [0, 2, 4]], ["0 0 * * fri-mon", [0, 1, 5, 6]], ["0 0 * * 5-2/2", [0, 2, 5]], ["0 5/6 * * *", undefined, [5, 11, 17, 23]],
    ] as const) {
      const said = parseCron(line) as string;
      const instead = /(?:everywhere: |in front of it: )(\S+)/.exec(said)?.[1];
      expect(instead, `${line}: ${said}`).toBeDefined();
      const fields = line.split(" ");
      fields[days ? 4 : 1] = instead!;
      const s = job(fields.join(" ")).schedule!;
      expect(days ? s.weekdays : s.hours, `${line}: ${instead}`).toEqual(days ?? hours);
    }
  });

  test("the next times", () => {
    const from = new Date("2026-12-23T07:20:30Z"); // a Wednesday
    const next = (line: string, n = 3) => nextRuns(job(line), from, n).map((d) => d.toISOString().slice(0, 16));
    expect(next("*/7 * * * *")).toEqual(["2026-12-23T07:21", "2026-12-23T07:28", "2026-12-23T07:35"]);
    expect(next("20 7 * * *", 1)).toEqual(["2026-12-24T07:20"]); // that minute has begun
    expect(next("30 8 * * 1-5", 4)).toEqual(["2026-12-23T08:30", "2026-12-24T08:30", "2026-12-25T08:30", "2026-12-28T08:30"]);
    expect(next("0 0 1 * 1")).toEqual(["2026-12-28T00:00", "2027-01-01T00:00", "2027-01-04T00:00"]);
    expect(next("0 0 */10 * 5", 2)).toEqual(["2027-01-01T00:00", "2027-05-21T00:00"]); // both must fit
    expect(next("0 0 29 2 *", 2)).toEqual(["2028-02-29T00:00", "2032-02-29T00:00"]);
    expect(nextRuns(job("0 0 29 2 *"), new Date("2096-03-01T00:00:00Z"), 1)[0].getUTCFullYear()).toBe(2104);
    // The calendar repeats after 400 years. What isn't in there never comes.
    expect(next("0 9 1 1 */7", 1)).toEqual(["2034-01-01T09:00"]);
    expect(nextRuns(job("0 0 29 2 */7"), new Date("2088-03-01T00:00:00Z"), 1)[0].getUTCFullYear()).toBe(2128);
    for (let weekday = 0; weekday < 7; weekday++) expect(next(`0 0 */31 1 ${weekday}`, 5), `1 January, weekday ${weekday}`).toHaveLength(5);
    expect(next("0 0 29 2 */7", 5)).toHaveLength(5);
    expect(next("0 0 30 2 *")).toEqual([]);
    expect(next("0 0 31 2,4,6,9,11 *")).toEqual([]);
    expect(next("@reboot x")).toEqual([]);
  });

  test("warnings, and none for ordinary lines", () => {
    const warned = (line: string) => cronWarnings(job(line) as CronJob).join(" ");
    for (const [line, message] of [
      ["* 3 * * * /x", "0 3 * * *"], ["*/7 * * * * /x", "only 4"], ["*/90 * * * * /x", "same as 0"], ["0 0 13 * 5 /x", "either"], ["0 0 31 2 * /x", "never runs"],
      ["0 3 * * * tar -czf b-$(date +%F).tgz x", "\\%"], ["0 3 * * * ./x.sh", "whole path"], ["0 3 * * * bash backup.sh", "whole path"], ["0 3 * * * root /x", "/etc/cron.d"],
      ["0 3 * * * /x 2>&1 >> log", "wrong way round"], ["0 3 * * * /x &> log", "sh"], ["0 0 12 * * 1 /x", "without seconds"],
      ["0 0 8 * * MON-FRI", "without seconds"], ["0 0 8 * * sat,sun /x", "without seconds"], ["0 3 * * * echo a; ./x.sh", "whole path"],
    ]) expect(warned(line), line).toContain(message);
    for (const line of ["0 9 1 1 */7 /x", "0 0 29 2 */7 /x"]) expect(warned(line), line).not.toContain("never runs");
    for (const line of ["0 3 * * * /home/ada/backup.sh >> /home/ada/backup.log 2>&1", "*/5 * * * * cd /srv/shop && php cron.php", "0 0 * * 0 bash -c 'x'", "@daily ~/bin/x", "0 0 * * * date +\\%F >> ~/log", "0 */6 * * * /x", "0 9 1 * * /x",
      "0 3 * * * cd /srv/app && ./run.sh", "0 6 * * * cd /home/learner/shelf && ./make-list.sh >> job.log 2>&1", "0 3 * * * (cd ~/app; ./run.sh)", "0 3 * * * bash -c '/x &> /tmp/y'", "0 3 * * * monitor --all"]) {
      expect(warned(line), line).toBe("");
    }
  });

  // 900 random schedules gave the same next six times in systemd-analyze calendar (systemd 255).
  test("the same for a systemd timer", () => {
    for (const [line, ...lines] of [
      ["30 8 * * 1-5", "Mon..Fri *-*-* 08:30:00"], ["*/5 * * * *", "*-*-* *:00/5:00"], ["* * * * *", "*-*-* *:*:00"], ["0 */2 * * *", "*-*-* 00/2:00:00"], ["0 9,17 * * 0,6", "Sat,Sun *-*-* 09,17:00:00"],
      ["0 0 1 1,4,7,10 *", "*-01/3-01 00:00:00"], ["15 3 */2 * *", "*-*-01..31/2 03:15:00"], ["0 0 * * 1,4,7", "Mon,Thu,Sun *-*-* 00:00:00"], ["0 8-18 * * 7", "Sun *-*-* 08..18:00:00"], ["@daily", "*-*-* 00:00:00"], ["@reboot"],
      ["0 6 13 * 5", "*-*-13 06:00:00", "Fri *-*-* 06:00:00"],
      // With 00/5, systemd 255 leaves out midnight on the 1st of each month.
      ["0 */5 * * *", "*-*-* 00..23/5:00:00"], ["*/7 * * * *", "*-*-* *:00..59/7:00"], ["0 0 1 */5 *", "*-01..12/5-01 00:00:00"],
    ]) expect(onCalendar(parseCron(line) as CronJob), line).toEqual(lines);
  });
});

describe("file permissions", () => {
  test("numbers and letters turn into each other", () => {
    for (let mode = 0; mode <= 0o7777; mode++) {
      expect(parseMode(letters(mode))?.mode, letters(mode)).toBe(mode);
      expect(parseMode(octal(mode))?.mode).toBe(mode);
    }
    expect(letters(0o4755)).toBe("rwsr-xr-x");
    expect(letters(0o1776)).toBe("rwxrwxrwT");
    expect(parseMode("drwxr-sr-x 2 ada shop 4096 Mar  2 2026 site")).toEqual({ mode: 0o2755, target: "folder" });
    expect(parseMode("-rw-r--r--.")).toEqual({ mode: 0o644, target: "file" });
    for (const text of ["", "75", "75555", "789", "rwx", "rwxrwxrwz", "ls -l"]) expect(parseMode(text), text).toBeUndefined();
  });

  test("in words", () => {
    expect(describeMode(0o755)).toEqual(["The owner may read, change and run it.", "The group and everyone else may read and run it."]);
    expect(describeMode(0o640)).toEqual(["The owner may read and change it.", "The group may read it.", "Everyone else may do nothing with it."]);
    expect(describeMode(0o2770, "folder").at(-1)).toBe("New files in it belong to the folder's group (setgid).");
    expect(describeMode(0)[0]).toMatch(/^Nobody/);
    // setuid counts for everyone who may run the file, also when the owner may not.
    for (const mode of [0o4755, 0o4655, 0o4611, 0o4750]) expect(describeMode(mode).at(-1), octal(mode)).toContain("rights of the file's owner");
    expect(describeMode(0o4644).at(-1)).toContain("does nothing");
    expect(describeMode(0o2745).at(-1)).toContain("does nothing");
    expect(modeWarnings(0o777).join(" ")).toContain("may change this file");
    expect(modeWarnings(0o644, "folder").join(" ")).toContain("without x");
    // Deleting in a folder takes w and x, so without the x nobody is warned about it.
    for (let others = 0; others < 8; others++) {
      const text = [...modeWarnings(0o770 | others, "folder")].join(" ");
      expect(text.includes("may delete the files"), String(others)).toBe(describeMode(0o770 | others, "folder").at(-1)!.includes("delete"));
    }
    expect(modeWarnings(0o666, "folder").join(" ")).not.toContain("may delete");
    expect(modeWarnings(0o666).join(" ")).toContain("may change this file");
    for (const [mode, target] of [[0o644, "file"], [0o755, "file"], [0o600, "file"], [0o755, "folder"], [0o1777, "folder"], [0o2770, "folder"], [0o711, "folder"]] as const) expect(modeWarnings(mode, target), octal(mode)).toEqual([]);
  });

  test("the table on the page is right", () => {
    const html = fs.readFileSync(new URL("../chmod/index.html", import.meta.url), "utf8");
    const rows = [...html.matchAll(/<a href="#(\d+)">(\d+)<\/a><\/td><td><code>([^<]+)</g)];
    expect(rows.length).toBe(8);
    for (const [, hash, number, text] of rows) {
      expect(hash).toBe(number);
      expect(letters(parseInt(number, 8))).toBe(text);
    }
  });

  test("chmod's argument in the explainer", () => {
    expect(describeChmod("755")).toBe("For a file, that means: the owner may read, change and run it; the group and everyone else may read and run it.");
    expect(describeChmod("u+x")).toBe("Also allows the owner to run it (for a folder: enter it).");
    expect(describeChmod("go-w")).toBe("Takes away from the group and everyone else the permission to change it.");
    expect(describeChmod("u=rw,go=")).toBe("Allows the owner to read and change it, and nothing else. Takes every permission away from the group and everyone else.");
    expect(describeChmod("u=rwX,go=rX")).toBe("Allows the owner to read and change it and enter folders, and nothing else. Allows the group and everyone else to read it and enter folders, and nothing else.");
    // Without a letter for the people, the umask counts, and that leaves the w to the owner.
    expect(describeChmod("+x")).toBe("Also allows everyone to run it (for a folder: enter it).");
    expect(describeChmod("a+w")).toBe("Also allows everyone to change it.");
    const umask = "Usually only the owner: without a letter in front, chmod follows the umask.";
    expect(describeChmod("+w")).toBe(`Also allows the owner to change it. ${umask} For everyone, write a+w.`);
    expect(describeChmod("-w")).toBe(`Takes away from the owner the permission to change it. ${umask} For everyone, write a-w.`);
    expect(describeChmod("+rw")).toBe(`Also allows everyone to read it and the owner to change it. ${umask} For everyone, write a+rw.`);
    expect(describeChmod("=rw")).toBe(`Allows everyone to read it and the owner to change it, and nothing else. ${umask} For everyone, write a=rw.`);
    expect(describeChmod("-wx")).toBe(`Takes away from everyone the permission to run it (for a folder: enter it) and from the owner the permission to change it. ${umask} For everyone, write a-wx.`);
    expect(describeChmod("=r")).toBe("Allows everyone to read it, and nothing else.");
    expect(describeChmod("$mode")).toBeUndefined();
    expect(explainCommand("chmod -R g+w site", { commands: {}, pages: [] }).map((p) => p.note).join(" ")).toContain("Also allows the group to change it.");
  });
});
