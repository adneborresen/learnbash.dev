// Content tooling that needs no VM: the TODO-REVIEW scanner (npm run todo-review),
// the course-level checks of the challenge loader, and the slices that CI
// splits the challenge tests into.
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { afterAll, expect, test } from "vitest";
import { challengeShard, CHALLENGES_DIR, findTodoReviews, loadAllExercises, loadChallenges } from "../scripts/lib/challenges.ts";
import { docBodyHtml, docExamples, loadDocs } from "../scripts/lib/docs.ts";
import { commandData, tryHere } from "../scripts/vite-plugin-docs.ts";
import { searchEntries } from "../scripts/vite-plugin-search.ts";
import { correctedQuery, respell, searchPages } from "../src/site/search-rank.ts";
import { OTHER_COMMANDS, SAME_AS, SEE } from "../src/site/explain-commands.ts";
import { TOOLS, type Tool } from "../src/site/explain-tools.ts";
import { explainCommand, type ExplainedPart } from "../src/site/explain.ts";

// Built at runtime so this file doesn't show up in the real scan.
const M = ["TODO", "REVIEW"].join("-");
const root = fs.mkdtempSync(path.join(os.tmpdir(), "learnbash-todo-"));
afterAll(() => fs.rmSync(root, { recursive: true, force: true }));

test("course sources use LF, including shell scripts typed into the Linux guest", () => {
  const walk = (dir: string) => {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const file = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(file);
      else if (/\.(md|sh|answer)$/.test(entry.name)) {
        expect(fs.readFileSync(file).includes(13), file).toBe(false);
      }
    }
  };
  walk(CHALLENGES_DIR);
});

function write(file: string, text: string) {
  fs.mkdirSync(path.dirname(path.join(root, file)), { recursive: true });
  fs.writeFileSync(path.join(root, file), text);
}

test("finds markers in content, docs, code and config, and nowhere else", () => {
  write("challenges/01-x/challenge.md", `Text. <!-- ${M}: true everywhere? -->\n\`\`\`\nexample <!-- ${M}: in a code block -->\n\`\`\`\n`);
  write("public/_headers", `# ${M}: right hosts?\n/*\n  X-Test: 1\n`);
  write("image/Dockerfile", `FROM alpine\n# ${M}: pin?\n`);
  write("scripts/a.ts", `// ${M}: check\nconst s = 'lists ${M} markers'; // mentions it, not a marker\n`);
  write("docs/notes.md", `Ask an expert to go through the ${M} list.\n`);
  write("node_modules/pkg/x.md", `<!-- ${M}: not ours -->\n`);
  write("dist/index.html", `<!-- ${M}: build output -->\n`);
  write("public/vm/vm.json", `{"note": "# ${M} generated"}\n`);

  expect(findTodoReviews(root).map((t) => `${t.file}:${t.line}`).sort()).toEqual([
    "challenges/01-x/challenge.md:1",
    "image/Dockerfile:2",
    "public/_headers:1",
    "scripts/a.ts:1",
  ]);
});

function challenge(dir: string, folder: string, part: string) {
  const id = folder.slice(3);
  const sections = ["Story", "Goal", "Hint 1", "Hint 2", "Hint 3", "Explanation"].map((s) => `## ${s}\nText.\n`).join("\n");
  write(`${dir}/${folder}/challenge.md`, `---\nid: ${id}\ntitle: Title of ${id}\nmodule: ${part}\nconcept: Something\nintroduces: [${id}]\ncheck: state\n---\n\n${sections}`);
  for (const f of ["setup.sh", "check.sh", "solution.sh", "wrong/nothing.sh"]) write(`${dir}/${folder}/${f}`, "true\n");
}

test("a part's challenges are numbered together, in the order of the parts", () => {
  challenge("ok", "01-a", "find-your-way");
  challenge("ok", "05-b", "find-your-way");
  challenge("ok", "07-c", "incident");
  expect(loadChallenges(path.join(root, "ok")).errors).toEqual([]);

  challenge("split", "01-a", "find-your-way");
  challenge("split", "02-b", "incident");
  challenge("split", "03-c", "find-your-way");
  expect(loadChallenges(path.join(root, "split")).errors).toEqual([
    'challenges/03-c: part "find-your-way" continues after challenges of another part; number a part\'s challenges together',
  ]);

  challenge("swapped", "01-a", "incident");
  challenge("swapped", "02-b", "find-your-way");
  expect(loadChallenges(path.join(root, "swapped")).errors).toEqual([
    'challenges/02-b: part "find-your-way" comes before "incident" in src/content/parts.ts, so its challenges must be numbered first',
  ]);
});

test("the slices of the challenge tests leave no challenge out, and a bad slice is an error", () => {
  const all = Array.from({ length: 30 }, (_, i) => i + 1);
  expect(challengeShard(all, undefined)).toEqual(all);
  expect(challengeShard(all, "")).toEqual(all);
  expect(challengeShard(all, "2/4")).toEqual([2, 6, 10, 14, 18, 22, 26, 30]);

  // Together the slices are every challenge exactly once, also when they
  // don't divide evenly or there are more slices than challenges.
  for (const count of [1, 4, 7, 30, 31]) {
    const slices = Array.from({ length: count }, (_, i) => challengeShard(all, `${i + 1}/${count}`));
    expect(slices.flat().sort((a, b) => a - b), `${count} slices`).toEqual(all);
  }

  for (const bad of ["0/4", "5/4", "2/0", "2", "/4", "2/", "2/4/1", "-2/4", "1.5/4", "two/four", " 2/4", "2/4 ", "2 / 4", "2-4"]) {
    expect(() => challengeShard(all, bad), JSON.stringify(bad)).toThrow("CHALLENGE_SHARD must look like 2/4");
  }
});

test("the command explainer knows what the site teaches", () => {
  const { challenges, practice } = loadAllExercises();
  const { docs } = loadDocs();
  const data = commandData(docs);
  const lines = [
    ...docs.flatMap((d) => docExamples(d.body).map((e) => e.command)),
    ...[...challenges, ...practice].map((e) => e.solution.join("\n")),
  ];
  let explained = 0;
  const unknown: string[] = [];
  const read = (parts: ExplainedPart[]) => {
    for (const p of parts) {
      if (p.note) explained++;
      if (/isn't in our reference|Look for it in man|^The text .*, given to the command/.test(p.note ?? "")) unknown.push(p.text);
      read(p.inside ?? []);
    }
  };
  for (const line of lines) read(explainCommand(line, data));
  // Not zero: some examples are wrong on purpose.
  expect(unknown.length / explained, unknown.join("\n")).toBeLessThan(0.01);
});

test("what the explainer says about other commands leads to pages that exist", () => {
  const { docs } = loadDocs();
  const urls = new Set(docs.map((d) => d.url));
  const own = new Set(docs.filter((d) => d.kind === "commands").map((d) => d.slug));
  for (const [name, url] of Object.entries(SEE)) expect(urls.has(url), `${name}: ${url}`).toBe(true);
  for (const [name, [, command]] of Object.entries(SAME_AS)) expect(own.has(command) || command === "readlink", `${name}: ${command}`).toBe(true);
  // A command with a page is explained by its page.
  expect([...Object.keys(OTHER_COMMANDS), ...Object.keys(SEE)].filter((name) => own.has(name))).toEqual([]);
  const textsOf = (t: string | Tool): string[] =>
    typeof t === "string" ? [t] : [t.text, ...Object.values(t.options ?? {}), ...(t.args ?? []), t.rest, ...Object.values(t.subs ?? {}).flatMap(textsOf)].filter((x) => x !== undefined);
  for (const text of [...Object.values(OTHER_COMMANDS), ...Object.values(SAME_AS).map(([t]) => t), ...Object.values(TOOLS).flatMap(textsOf)]) expect(text).toMatch(/^\S[^]*(\.|…)$/);
});

test("the search answers what people ask", () => {
  const entries = searchEntries();
  const first: Record<string, string> = {
    "how to exit vim": "/howto/leave-vim/", "delete a folder": "/commands/rm/", "rename a file": "/commands/mv/", "copy folder": "/commands/cp/",
    "permission denied": "/errors/permission-denied/", "check if file exists": "/syntax/file-tests/", "bash for loop": "/syntax/for-loop/",
    "read file line by line": "/syntax/read-lines/", "find large files": "/howto/biggest-files-and-folders/", "disk full": "/guides/disk-full/", "command not found": "/errors/command-not-found/",
    "2>&1": "/syntax/redirect-errors/", "$?": "/syntax/exit-status/", "&&": "/syntax/and-or/", "|": "/syntax/pipe/", "extract tar.gz": "/howto/unpack-any-archive/", "count lines": "/commands/wc/",
    "cron every 5 minutes": "/cron/", "chmod calculator": "/chmod/", "regex tester": "/regex/", "ps1 generator": "/prompt/", "bash syntax checker": "/playground/", "shellcheck online": "/playground/", jwt: "/commands/base64/", "zsh prompt": "/prompt/", "scp folder": "/commands/scp/", "undo rm": "/howto/recover-a-deleted-file/",
    "bash string contains": "/howto/string-contains/", "generate password": "/howto/make-a-password/", "tmux": "/commands/tmux/", "unbound variable": "/errors/unbound-variable/", "run script": "/guides/your-first-script/", "find exec": "/commands/find/", "learn linux": "/guides/learning-plan/", "cheat sheet": "/guides/cheat-sheet/", "copy file to server": "/commands/scp/",
    // Pasted messages and whole questions, with their punctuation.
    "bash: gti: command not found": "/errors/command-not-found/", "zsh: command not found: brew": "/errors/command-not-found/", "bash: ./a.sh: Permission denied": "/errors/permission-denied/",
    "bash: [: too many arguments": "/errors/too-many-arguments/", "cp: -r not specified; omitting directory 'x'": "/errors/is-a-directory/",
    // One word that is a whole keyword, typing mistakes, and what people ask about the site itself.
    reboot: "/commands/shutdown/", dir: "/commands/ls/", move: "/commands/mv/", copy: "/commands/cp/", delete: "/commands/rm/",
    chmd: "/commands/chmod/", greo: "/commands/grep/", systemclt: "/commands/systemctl/", "delte file": "/commands/rm/", "enviroment variables": "/commands/env/",
    privacy: "/privacy/", "delete my progress": "/progress/", "work offline": "/progress/", license: "/licenses/", "docker permission denied": "/errors/docker-permission-denied/", docker: "/guides/docker-basics/", "try catch": "/howto/catch-an-error/", "max value": "/howto/largest-and-smallest/", yaml: "/howto/read-a-yaml-file/", "unique id": "/syntax/random/", "docker compose": "/guides/docker-basics/",
    iptables: "/commands/iptables/", nftables: "/commands/iptables/", sysctl: "/commands/sysctl/", getfacl: "/commands/setfacl/", vpn: "/guides/wireguard/", samba: "/guides/share-folders/", nfs: "/guides/share-folders/", "install ubuntu": "/guides/install-linux/", "dual boot": "/guides/install-linux/", "raspberry pi": "/guides/install-linux/", fail2ban: "/howto/stop-password-guessing-on-ssh/", "bash starts with": "/syntax/compare-strings/", "bash recursion": "/syntax/functions/", ppa: "/errors/unable-to-locate-package/", termux: "/guides/open-a-terminal/",
    "tilde on keyboard": "/howto/type-special-characters/", "what does && mean": "/syntax/and-or/", "pipe symbol": "/syntax/pipe/", "how to type pipe symbol": "/howto/type-special-characters/", "backslash on mac": "/howto/type-special-characters/", altgr: "/howto/type-special-characters/", "keyboard layout": "/howto/type-special-characters/",
    "run a bash script": "/guides/your-first-script/", "clear screen": "/commands/clear/", swap: "/howto/add-swap/", setuid: "/guides/permissions/", "7zip": "/howto/unpack-any-archive/", "last line": "/commands/tail/", "regex online": "/regex/",
    "script cd doesn't work": "/commands/cd/", "capture stdout and stderr in different variables": "/howto/catch-an-error/", "print array": "/syntax/arrays/", "stack trace": "/syntax/debugging/", "loop through dates": "/guides/dates-and-times/", "check bash version": "/guides/bash-versions/",
    "server hacked": "/howto/was-my-server-hacked/", "unknown process high cpu": "/howto/was-my-server-hacked/", "port 80 without root": "/howto/use-port-80-without-root/", "monitor server": "/guides/monitor-a-server/", "apt-mark hold": "/howto/hold-or-downgrade-a-package/", "downgrade package": "/howto/hold-or-downgrade-a-package/", "curl behind proxy": "/howto/use-a-proxy/",
    "install node on ubuntu": "/howto/newer-version-of-a-program/", nvm: "/howto/newer-version-of-a-program/", "newer python version": "/howto/newer-version-of-a-program/", "redis cli": "/guides/databases-from-the-shell/", "backup to s3": "/guides/backups/", "illegal instruction": "/errors/segmentation-fault/", "average of a column": "/howto/sum-a-column/",
    "how to check linux version": "/howto/which-linux-is-this/", "how to check disk space": "/commands/df/", "how to check dns": "/commands/dig/", "check root": "/howto/am-i-root/", "bash check if port is open": "/commands/nc/", "get ip address": "/howto/my-ip-address/", "how to get parent directory": "/commands/dirname/", "bash get keypress": "/howto/press-any-key/",
    "how to change terminal title": "/howto/change-the-prompt/", "how to reset bashrc": "/guides/startup-files/", "replace tabs with spaces": "/commands/tr/", "cpu temperature": "/howto/what-hardware-is-this/", "how to find broken symlinks": "/commands/find/", root: "/guides/glossary/#users-and-permissions",
    "error: externally-managed-environment": "/errors/externally-managed-environment/", "python virtual environment": "/errors/externally-managed-environment/", "pip install": "/errors/externally-managed-environment/", "python venv": "/errors/externally-managed-environment/", "error: failed to push some refs to 'origin'": "/errors/failed-to-push-some-refs/", "fatal: refusing to merge unrelated histories": "/errors/failed-to-push-some-refs/", "Failed to connect to bus: No such file or directory": "/errors/not-booted-with-systemd/",
    "curl: (35) SSL routines wrong version number": "/errors/ssl-certificate-problem/", "grep: warning: stray \\ before d": "/errors/invalid-regular-expression/", "su: Authentication failure": "/commands/su/", "source: not found": "/commands/source/", "Illegal option -o pipefail": "/syntax/strict-mode/", "Transport endpoint is not connected": "/guides/share-folders/", "Invalid cross-device link": "/commands/ln/",
    "${name:-default}": "/syntax/default-values/", "${file%.txt}": "/syntax/string-operations/", "${#list[@]}": "/syntax/arrays/", "{1..10}": "/syntax/brace-expansion/", "$((a+b))": "/syntax/arithmetic/", "$(date)": "/syntax/command-substitution/", "<<'EOF'": "/syntax/here-document/", "2>/dev/null": "/syntax/dev-null/", ">&2": "/syntax/redirect-errors/",
    "#!/bin/bash": "/syntax/shebang/", "[ -f file ]": "/syntax/file-tests/", '[ -z "$a" ]': "/syntax/compare-strings/", "drwxr-xr-x": "/guides/permissions/", "*/5 * * * *": "/cron/", "\\033[31m": "/howto/print-in-colour/", "*.txt": "/syntax/glob/", ":(){ :|:& };:": "/errors/cannot-fork/",
    "ps aux": "/commands/ps/", "git status": "/commands/git/", "sleep 5": "/commands/sleep/", "cd Documents": "/commands/cd/", "chmod u+x": "/commands/chmod/", "sudo apt install nginx": "/commands/apt/", "install tree": "/guides/package-managers/", "install linux": "/guides/install-linux/", "sudo apt install": "/commands/apt/",
    "Unable to negotiate with 192.168.1.1 port 22: no matching host key type found. Their offer: ssh-rsa": "/errors/no-matching-host-key-type/", "curl: (52) Empty reply from server": "/guides/website-is-down/", "a.sh: 1: Syntax error: Bad for loop variable": "/guides/bash-sh-zsh/", "remote: Support for password authentication was removed on August 13, 2021.": "/guides/git-basics/",
    "tar: a.log: file changed as we read it": "/commands/tar/", "bash: ./script.sh: Permission denied": "/errors/permission-denied/", "rm: cannot remove 'x': No such file or directory": "/errors/no-such-file-or-directory/", "sudo: a terminal is required to read the password": "/errors/a-terminal-is-required/", "Out of memory: Killed process": "/errors/killed/",
    "create a file": "/commands/touch/", "create alias": "/commands/alias/", hashmap: "/syntax/associative-arrays/", "view file contents": "/commands/cat/", "list running services": "/commands/systemctl/", "subnet mask": "/guides/networking-basics/", "home directory": "/guides/linux-folders/", "bash csv": "/guides/read-csv-and-json/", "word splitting": "/syntax/word-splitting/", "load average": "/commands/top/", "/etc/shadow": "/commands/passwd/", "backup to external drive": "/guides/backups/", ntp: "/howto/is-the-clock-right/",
    bluetooth: "/explain/#bluetoothctl", screenshot: "/explain/#scrot", battery: "/howto/what-hardware-is-this/", appimage: "/howto/newer-version-of-a-program/", shellshock: "/guides/bash-versions/", tsv: "/commands/cut/", "GPG error NO_PUBKEY": "/errors/failed-to-fetch/", "Your branch and 'origin/main' have diverged": "/errors/failed-to-push-some-refs/", "curl: (23) Failure writing output to destination": "/commands/curl/",
    fsck: "/commands/fsck/", "check filesystem": "/commands/fsck/", chroot: "/commands/chroot/", iostat: "/commands/iostat/", "disk io": "/commands/iostat/", "forgot root password": "/howto/forgotten-password/", "reset password linux": "/commands/passwd/", "change dns server": "/howto/change-the-dns-server/", "flush dns cache": "/howto/change-the-dns-server/",
    iperf3: "/howto/how-fast-is-the-network/", "network speed test": "/howto/how-fast-is-the-network/", entr: "/howto/react-when-a-file-changes/", inotifywait: "/howto/react-when-a-file-changes/", "watch file for changes": "/howto/react-when-a-file-changes/", "change default editor": "/howto/change-the-default-editor/", "disk health": "/howto/is-the-disk-failing/", smartctl: "/howto/is-the-disk-failing/", "upgrade ubuntu to 26.04": "/howto/upgrade-to-a-new-ubuntu/",
    raid: "/guides/raid/", mdadm: "/guides/raid/", "software raid": "/guides/raid/", luks: "/guides/encrypt-a-disk/", cryptsetup: "/guides/encrypt-a-disk/", "encrypt usb stick": "/guides/encrypt-a-disk/", "encrypt disk": "/guides/encrypt-a-disk/", modprobe: "/commands/modprobe/", lsmod: "/commands/modprobe/", "kernel module": "/commands/modprobe/", chrony: "/howto/is-the-clock-right/", "sync time": "/howto/is-the-clock-right/",
    "ssh tutorial": "/commands/ssh/", argparse: "/guides/command-line-options/", "linux terminal online": "/playground/", "bash challenges": "/practice/",
    // Without a page of its own, but explained:
    nethogs: "/explain/#nethogs", "install ionice": "/commands/nice/", "whois example.com": "/explain/#whois",
    fizzbuzz: "/practice/fizzbuzz/", factorial: "/guides/classic-exercises/", "is this command safe": "/guides/commands-from-an-ai/", whiptail: "/howto/menu-with-windows/", "lets encrypt": "/guides/host-a-website/", "hosts file": "/guides/networking-basics/", "validate email": "/syntax/regex-match/", "wifi password": "/commands/nmcli/",
    ripgrep: "/guides/modern-tools/", fzf: "/guides/modern-tools/", ncdu: "/guides/modern-tools/", "resize images": "/howto/convert-pictures/", "heic to jpg": "/howto/convert-pictures/", "mp4 to mp3": "/howto/convert-audio-and-video/", ffmpeg: "/howto/convert-audio-and-video/", "merge pdf": "/howto/work-with-pdfs/", cowsay: "/guides/fun-in-the-terminal/", neofetch: "/howto/which-linux-is-this/",
    envsubst: "/howto/fill-in-a-template/", sshpass: "/howto/answer-questions-automatically/", "answer yes automatically": "/howto/answer-questions-automatically/", "notify when command finishes": "/howto/tell-me-when-it-is-done/", "xdg-open": "/howto/open-a-file-from-the-terminal/", "bash style guide": "/guides/style-guide/", shfmt: "/guides/style-guide/",
    "what does this symbol mean": "/guides/symbols/", "ascii table": "/guides/characters-and-bytes/", "smart quotes": "/guides/characters-and-bytes/", "list of special characters": "/guides/symbols/", "~": "/guides/symbols/", "bash symbols": "/guides/symbols/",
    "how do I delete a folder?": "/commands/rm/", "what does chmod do?": "/commands/chmod/", "cron jobs": "/guides/cron/", "what's a symlink?": "/commands/ln/", "$()": "/syntax/command-substitution/",
  };
  for (const [query, url] of Object.entries(first)) expect(searchPages(entries, query)[0]?.url, query).toBe(url);
  expect(respell(entries, "premissions of direcotry")).toBe("permissions of directory");
  expect(correctedQuery(entries, "premissions of direcotry")).toBe("permissions of directory");
  expect(correctedQuery(entries, "grep -r passwrd")).toBeUndefined(); // the results are for exactly this line
  expect(respell(entries, "let's encypt?")).toBe("let's encrypt");
  for (const query of ["permi", "grep -rn x", "kubernetes", "zzzz", "sound", "wget: unabel to resolve"]) expect(respell(entries, query), query).toBeUndefined();
});

test("a pasted error message leads to its page", () => {
  const entries = searchEntries();
  const first = (line: string) => searchPages(entries, line)[0]?.url;
  const { docs } = loadDocs();
  const messages = (doc: (typeof docs)[number]) => {
    const lines: string[] = [];
    let block: string | null = null;
    for (const line of doc.body.split("\n")) {
      const fence = /^```(\w*)/.exec(line);
      if (fence) block = block === null ? fence[1] : null;
      else if (block === "" || block === "output") lines.push(line);
    }
    return lines.filter((l) => /: \S/.test(l) && !/^([-dl]rw|total|exit status)/.test(l));
  };
  for (const doc of docs.filter((d) => d.kind === "errors")) {
    // The first message in the output blocks of the page, as a reader would paste it.
    const [message] = messages(doc);
    if (message) expect(first(message), message).toBe(doc.url);
  }
  // Wherever a message ends with the name of a page, no other page comes first, unless it's about that very message.
  const titled = new Map(docs.filter((d) => d.kind === "errors").map((d) => [d.meta.title.toLowerCase(), d.url]));
  const others = new Set(["/commands/chroot/", "/guides/linux-and-macos/", "/howto/use-port-80-without-root/", "/errors/cannot-change-locale/", "/errors/bad-interpreter/", "/errors/loading-shared-libraries/", "/errors/not-booted-with-systemd/", "/errors/docker-permission-denied/", "/errors/sed-invalid-command-code/"]);
  let checked = 0;
  for (const line of docs.flatMap(messages)) {
    const page = titled.get(line.split(": ").at(-1)!.toLowerCase());
    if (!page) continue;
    checked++;
    const url = first(line)!;
    expect(url === page || others.has(url), `${line}: ${url}`).toBe(true);
  }
  expect(checked).toBeGreaterThan(100);
  // The same beginning with another reason, and the names that differ on every machine.
  const real: Record<string, string> = {
    "cp: cannot create regular file '/mnt/usb/a.txt': No space left on device": "no-space-left-on-device", "cp: cannot create regular file '/mnt/usb/a.txt': Read-only file system": "read-only-file-system",
    "cp: cannot create regular file '/mnt/a.txt': No such file or directory": "no-such-file-or-directory", "rmdir: failed to remove 'photos': Permission denied": "permission-denied",
    "rmdir: failed to remove '/mnt/usb': Resource busy": "device-or-resource-busy", "chmod: changing permissions of '/mnt/x': Read-only file system": "read-only-file-system",
    "tar: backup.tar: Cannot open: Permission denied tar: Error is not recoverable: exiting now": "permission-denied",
    "git@gitlab.com: Permission denied (publickey). fatal: Could not read from remote repository.": "permission-denied-publickey",
    "root@web01: Permission denied (publickey,gssapi-keyex,gssapi-with-mic).": "permission-denied-publickey",
    "ada@web01: Permission denied (publickey,password).": "permission-denied-publickey", "Permission denied, please try again.": "permission-denied-publickey",
    "sudo: unable to resolve host web01: Name or service not known": "unable-to-resolve-host", "wget: unable to resolve host address 'shop.example'": "could-not-resolve-host",
    "sudo: unable to resolve host ip-10-0-0-5: Temporary failure in name resolution": "unable-to-resolve-host",
    "./a.sh: line 3: 12345 Segmentation fault      (core dumped) ./prog": "segmentation-fault", "Out of memory: Killed process 1234 (node)": "killed",
    "/usr/bin/env: 'python': No such file or directory": "bad-interpreter", "env: ‘python3’: No such file or directory": "bad-interpreter",
  };
  for (const [line, page] of Object.entries(real)) expect(first(line), line).toBe(`/errors/${page}/`);
  // The words of other systems, shells and versions, which are in the keywords.
  const systems: Record<string, string> = {
    "error: unexpected argument '--foo' found": "/errors/invalid-option/", "ls: illegal option -- z": "/errors/invalid-option/", "mkdir: photos: File exists": "/errors/file-exists/",
    "zsh: permission denied: ./script.sh": "/errors/permission-denied/", "Error: listen EADDRINUSE: address already in use :::3000": "/errors/address-already-in-use/",
    "ssh: connect to host 10.0.0.5 port 22: Operation timed out": "/errors/connection-timed-out/", "sed: -e expression #1, char 3: unterminated `s' command": "/errors/sed-unknown-option/",
    "bash: warning: setlocale: LC_CTYPE: cannot change locale (UTF-8): No such file or directory": "/errors/cannot-change-locale/",
    "ImportError: libGL.so.1: cannot open shared object file: No such file or directory": "/errors/loading-shared-libraries/",
    "ERROR: permission denied while trying to connect to the docker API at unix:///var/run/docker.sock": "/errors/docker-permission-denied/",
    "-bash: systemctl: command not found": "/errors/not-booted-with-systemd/",
    "ping: shop.example: Name or service not known": "/errors/could-not-resolve-host/", "ln: failed to create symbolic link 'new': Already exists": "/errors/file-exists/",
  };
  for (const [line, url] of Object.entries(systems)) expect(first(line), line).toBe(url);
});

test("tables and outputs work with a keyboard and a screen reader", () => {
  for (const doc of loadDocs().docs) {
    const html = docBodyHtml(doc);
    expect(html, `${doc.url}: a wide table scrolls, so the keyboard has to reach it`).not.toContain('<div class="table-wrap"><table>');
    expect(html, `${doc.url}: a heading of a column without words`).not.toContain("<th></th>");
    expect(html, `${doc.url}: an empty box`).not.toMatch(/<pre[^>]*><code>\s*<\/code>/);
  }
});

test("a page only promises examples to run when it has them", () => {
  const words = new Map<string, number>();
  for (const doc of loadDocs().docs) {
    const text = tryHere(doc);
    words.set(text, (words.get(text) ?? 0) + 1);
    const buttons = docBodyHtml(doc).split('class="run"').length - 1;
    expect(/Every|Run button/.test(text), `${doc.url} has ${buttons} examples to run`).toBe(buttons > 0);
    expect(text.startsWith("Every"), `${doc.url}: other blocks of code`).toBe(buttons > 0 && !/^```(?!run$|output$)\w+/m.test(doc.body));
  }
  expect(words.size).toBe(3);
});
