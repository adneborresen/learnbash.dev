// What to look out for in a command line, before running it: things that can't
// be undone, code from elsewhere, and mistakes that Bash doesn't point out.
// Works on the parts found by explain.ts, so that text in quotes isn't
// mistaken for a command.
import { RUNS_ANOTHER } from "./explain-commands.ts";
import type { ExplainedPart } from "./explain.ts";

export interface Warning {
  /** danger: may destroy something. mistake: probably doesn't do what was meant. */
  kind: "danger" | "mistake";
  text: string;
}

interface Command {
  name: string;
  /** Words after the name; redirections such as "> out.txt" are one word. */
  words: string[];
  /** Commands inside its $( ) and <( ). */
  inside: Command[];
  /** The one that feeds it through a pipe. */
  from?: Command;
  /** The one that runs it, such as find or xargs, with the word in front of it. */
  by?: { command: Command; word: string };
  /** It isn't a command at all, but stands inside of [ … || … ]. */
  inTest: boolean;
  sudo: boolean;
}

const OPERATORS = new Set(["|", "|&", "||", "&&", ";", "&", "(", ")", ";;", ";&", ";;&"]);
const WRAPPERS = new Set(["sudo", "xargs", "nohup", "env", "exec", "command", "time", "timeout", "nice", "watch", ...Object.keys(RUNS_ANOTHER)]);
const SHELLS = new Set(["bash", "sh", "zsh", "dash", "ash", "ksh", "fish", "tcsh", "csh", "python", "python3", "perl", "node", "ruby", "php", "lua"]);
const DOWNLOADS = new Set(["curl", "wget"]);
/** Their first words are ordinary text, also when it is a =. */
const TAKES_TEXT = new Set(["echo", "printf", "grep", "egrep", "fgrep", "zgrep", "tr", "expr"]);

function commandsIn(parts: ExplainedPart[]): Command[] {
  const found: Command[] = [];
  let current: Command | undefined;
  let before: Command | undefined;
  let sudo = false;
  let inTest = false;
  const end = (piped: boolean) => {
    before = piped ? current : undefined;
    current = undefined;
    sudo = false;
  };
  for (const part of parts) {
    if (part.at !== undefined) end(false); // the next $( ) of the same word
    if (!part.note) {
      if (part.text.includes("\n")) {
        end(false);
        inTest = false;
      }
      continue;
    }
    if (part.text === "[") inTest = true;
    const inside = part.inside ? commandsIn(part.inside) : [];
    if (part.command) {
      if (current && WRAPPERS.has(current.name)) sudo ||= current.name === "sudo" || current.name === "doas";
      const by = current && { command: current, word: current.words.at(-1) ?? "" };
      current = { name: part.command, words: [], inside, from: before, by, inTest, sudo };
      found.push(current);
    } else if (OPERATORS.has(part.text)) end(part.text === "|" || part.text === "|&");
    else if (current) {
      current.words.push(part.text);
      current.inside.push(...inside);
      // What comes behind the \; of -exec belongs to find again.
      if (current.by?.command.name === "find" && /^(\\;|[';"]{3}|\+)$/.test(part.text)) current = current.by.command;
    } else if (inside.length > 0) found.push(...inside);
    if (part.text === "]") inTest = false;
  }
  return found;
}

const unquoted = (word: string) => word.replace(/["']/g, "");
const isOption = (word: string) => /^-./.test(word);
/** The words from the subcommand on, without what git itself takes in front of it: git -C FOLDER reset … */
function fromSubcommand(words: string[]): string[] {
  let at = 0;
  while (at < words.length && isOption(words[at])) at += /^(-[Cc]|--git-dir|--work-tree|--namespace|--config-env)$/.test(words[at]) ? 2 : 1;
  return words.slice(at);
}
/** Has the command this one-letter option, also in a bundle such as -rf? */
const has = (c: Command, letter: string, long?: string) => c.words.some((w) => (/^-[A-Za-z]+$/.test(w) && w.includes(letter)) || (long !== undefined && w === long));
/** The word without what's in quotes or after a backslash: where * is a pattern. */
const bare = (word: string) => word.replace(/\\.|'[^']*'|"(?:\\.|[^"\\])*"/g, "");
const isRedirection = (word: string) => /^\d*(<<<|[<>&]+($|[^(]))/.test(word);

/** The word an interpreter takes its program from: after -c or -e, or the first that isn't an option. None: it reads its input. */
function programOf(c: Command): string | undefined {
  const shell = /sh$/.test(c.name);
  const own = shell ? /^-[A-Za-z]*c/ : c.name.startsWith("python") ? /^-[A-Za-z]*[cm]/ : c.name === "php" ? /^-([rBRFEfl]|-run|-file)/ : /^(-[A-Za-z0-9]*[eEp]|--eval|--print)/;
  const at = c.words.findIndex((w) => own.test(w));
  if (at >= 0) return c.words.slice(at, at + 2).join(" ");
  if (c.words.includes("-") || (shell && has(c, "s"))) return undefined;
  // bash -o pipefail: a setting, not a script.
  return c.words.find((w, i) => !isOption(w) && !isRedirection(w) && !(shell && /^[-+]\w*[oO]$/.test(c.words[i - 1] ?? "")));
}
const DISK = /^\/dev\/(sd|hd|vd|xvd|nvme|mmcblk|disk|rdisk)/;
const TOP = /^(\/|\/\*|~|~\/|~\/\*|\$HOME|\$HOME\/|\$\{HOME\}|\/(home|etc|usr|var|boot|bin|lib|opt|root|srv)\/?\*?)$/;

/** The file that is emptied and written to. */
function redirectTarget(word: string): string | undefined {
  return /^(?:1|&)?>\|?\s*([^>&\s].*)$/.exec(word)?.[1];
}
/** Folders in which only root may write. */
const ROOTS = /^\/(etc|usr|root|var|opt|boot|sys|proc)\//;

export function commandWarnings(line: string, parts: ExplainedPart[]): Warning[] {
  const found = new Map<string, Warning>();
  const danger = (text: string) => found.set(text, { kind: "danger", text });
  const mistake = (text: string) => found.set(text, { kind: "mistake", text });

  // Text in quotes and comments may contain any of these. So may a word such as It’s.
  const code = bare(line).replace(/(^|\s)#.*/g, "").replace(/(?<=\p{L})’(?=\p{L})/gu, "");
  if (/[“”„‘’‚]/.test(code)) mistake("The quotes in this line are typographic ones (“ ”), from a web page or a word processor. For Bash they are ordinary letters. Type them again as \" or '.");
  if (/(^|\s)[–—][A-Za-z-]/.test(code)) mistake("An option starts with a long dash (–). That happens when text is copied from a document. Type it again as - or --.");
  if (/\u00a0/.test(code)) mistake("There is a special space in this line (a non-breaking space) that Bash doesn't treat as a space. Type the spaces again.");
  if (/([\w:.]+)\s*\(\s*\)\s*\{\s*\1\s*\|\s*\1\s*&\s*\}\s*;\s*\1/.test(line)) danger("This is a fork bomb: it starts copies of itself until the machine hangs. Don't run it.");

  const firewall = (plain: string[]) => {
    const after = (option: RegExp) => plain.slice(plain.findIndex((w) => option.test(w)) + 1 || plain.length);
    const table = after(/^(-t|--table)$/)[0] ?? "filter";
    if (plain.some((w) => /^(-[a-zA-Z]*F|--flush)$/.test(w))) {
      const next = after(/^(-[a-zA-Z]*F|--flush)$/)[0] ?? "-";
      const list = isOption(next) || next === "-" || isRedirection(next) ? undefined : next;
      const what = `Deletes all rules of ${list ? `the list ${list}` : table !== "filter" ? `the table ${table}` : "the firewall"}`;
      if (table !== "filter") danger(`${what}, also those that other programs need, such as Docker.`);
      else danger(`${what}.${!list || /^(INPUT|OUTPUT)$/.test(list) ? " If everything without a rule is refused, you can't reach the machine any more." : ""}`);
    }
    if (/^(INPUT|OUTPUT) DROP\b/.test(after(/^(-P|--policy)$/).join(" "))) danger("Refuses everything without a rule. If you are logged in with ssh and no rule allows that, you lock yourself out.");
  };

  const containers = (c: Command, words: string[]) => {
    const all = has(c, "a", "--all");
    if (c.name !== "docker-compose" && words.includes("prune")) {
      const kind = words[words.indexOf("prune") - 1];
      // Pruning networks and builds loses nothing that can't be made again.
      if (kind === "container" || kind === "system") danger(`Deletes all containers that have ended, with what was saved in them.${kind === "system" && all ? " Also all images that no container uses." : ""}${c.words.includes("--volumes") ? " Also the data in volumes that no container uses." : ""}`);
      if (kind === "volume") danger(`Deletes the data in volumes that no container uses at the moment.${c.name === "docker" && !all ? " A new Docker only takes those without a name." : ""}`);
      if (kind === "image" && all) danger("Deletes all images that no container uses at the moment. They must be downloaded or built again.");
    }
    if ((c.name === "docker-compose" || words[0] === "compose") && words.includes("down") && has(c, "v", "--volumes")) danger("Deletes the volumes too, with the data in them, such as a database.");
    if (words[0] === "volume" && /^(rm|remove)$/.test(words[1] ?? "")) danger("Deletes the data in the volume, such as a database.");
    if ((words[0] === "rm" || (words[0] === "container" && words[1] === "rm")) && c.inside.some((d) => d.name === c.name && (d.words.includes("ps") || d.words.includes("ls")))) danger("Deletes all containers that this list contains, with what was saved in them.");
  };

  const check = (c: Command) => {
    c.inside.forEach(check);
    const plain = c.words.map(unquoted);
    const targets = plain.filter((w) => !isOption(w) && !/^\d*[<>&]/.test(w));

    const bracket = /^\[\[?(?=[^[])/.exec(c.name);
    if (bracket) mistake(`There must be a space after ${bracket[0]}, because it is a command with arguments.`);
    else if (/^=(=?$|[^=])/.test(c.words[0] ?? "") && !TAKES_TEXT.has(c.name) && !(c.name === "chmod" && /^=[rwxXstugo]*$/.test(c.words[0])) && !c.inTest && !/^["']/.test(c.name)) mistake(`To set a variable, write it without spaces around the =, like ${/^[A-Za-z_]\w*$/.test(c.name) ? c.name : "name"}=value. Here, ${c.name} is a command and = is given to it.`);
    if (c.name === "rm" || c.name === "shred") {
      if (has(c, "r", "--recursive") || has(c, "R")) {
        if (targets.some((t) => TOP.test(t))) danger("This deletes a whole system folder or your home folder, with everything in it. Don't run it.");
        else danger("Deletes folders with everything in them. There is no trash can: what is gone is gone.");
      } else if (c.words.some((w) => !isOption(w) && !isRedirection(w) && bare(w).includes("*")) && !has(c, "i") && !has(c, "I")) danger("Deletes every file that matches, without asking. Put ls in place of rm first to see which ones.");
      else if (c.name === "rm" && !has(c, "i", "--interactive") && !has(c, "I") && !plain.includes("--help")) {
        if (c.by?.command.name === "find" && /^-exec(dir)?$/.test(c.by.word)) danger("Deletes every file that find comes across, without asking. Run find without the -exec part first and read the list.");
        else if (c.by?.command.name === "xargs" && !c.by.command.words.some((w) => /^(-p|--interactive)$/.test(w))) danger("Deletes every file in the list that comes through the pipe, without asking. Run it without the xargs part first and read the list.");
      }
      const variable = targets.map((t) => /^\$\{?(\w+)\}?\//.exec(t)).find((m) => m && !["HOME", "PWD", "TMPDIR"].includes(m[1]));
      if (variable) danger(`If the variable ${variable[1]} is empty, the path starts at / and the wrong things are deleted. \${${variable[1]}:?} stops the command in that case.`);
    }
    if (c.name === "find" && plain.includes("-delete")) {
      danger("Deletes everything it finds. Run it without -delete first and read the list.");
      const first = plain.findIndex((w) => /^-(name|iname|type|mtime|mmin|size|path|empty|user|newer|regex|perm)$/.test(w));
      if (first > plain.indexOf("-delete")) danger("-delete comes before the tests, so it deletes everything in the folder. Put it at the end.");
    }
    if (c.name === "dd" && plain.some((w) => w.startsWith("of=") && DISK.test(w.slice(3)))) danger("Writes over a whole disk. Everything on it is lost. Check its name with lsblk twice.");
    if ((c.name === "cp" && DISK.test(targets.at(-1) ?? "") && targets.length > 1) || (c.name === "tee" && targets.some((t) => DISK.test(t))) || c.name === "blkdiscard" || (c.name === "badblocks" && has(c, "w"))) danger("Writes over a whole disk. Everything on it is lost. Check its name with lsblk twice.");
    // fdisk -l and wipefs without -a only show what is there, and mkfs.ext4 -n what it would do.
    const shows = plain.some((w) => /^(--help|--version|-V)$/.test(w)) || (/^(mke2fs|mkfs\.ext[234])$/.test(c.name) && plain.includes("-n"));
    if (shows) {
      // It changes nothing.
    } else if (/^(mkfs|mke2fs$)/.test(c.name) || (c.name === "sgdisk" && !plain.some((w) => /^(-[piLEFDOv]|--(print|info|list-types|end-of-largest|first-in-largest|first-aligned-in-largest|display-alignment|print-mbr|verify|backup))(=|$)/.test(w))) || (c.name === "mkswap" && targets.some((t) => DISK.test(t))) || (c.name === "cryptsetup" && targets[0] === "luksFormat") || (c.name === "wipefs" && (has(c, "a", "--all") || has(c, "o", "--offset"))) || (/^([cs]?fdisk|gdisk|parted)$/.test(c.name) && !has(c, "l", "--list") && !plain.includes("print") && !(c.name === "sfdisk" && has(c, "d", "--dump")))) danger("Erases or divides a disk. Check its name with lsblk twice.");
    if (!shows && /^(lv|vg)remove$/.test(c.name)) danger(`Deletes ${c.name === "lvremove" ? "a logical volume" : "a volume group with all its volumes"} and everything on it. Check the name with lvs first.`);
    if (/^(zpool|zfs)$/.test(c.name) && targets[0] === "destroy" && !(c.name === "zfs" && has(c, "n"))) danger(`Deletes ${c.name === "zpool" ? "the whole pool" : "this part of the pool"} with everything in it.`);
    if (c.name === "mdadm" && (has(c, "C", "--create") || plain.includes("--zero-superblock"))) danger("What is on these disks is lost. Check their names with lsblk twice.");
    if (plain.some((w) => DISK.test(redirectTarget(w) ?? "") || (c.name === "shred" && DISK.test(w)))) danger("Writes over a whole disk. Everything on it is lost.");
    if (c.name === "mv" && targets.at(-1) === "/dev/null") danger("Moving a file to /dev/null doesn't throw it away: as root, it breaks /dev/null. Use rm to delete a file.");
    if (c.name === "chmod") {
      if (targets.some((t) => /^0?777$|^a[+=]rwx$|^o[+=]r?w/.test(t))) danger("Every user of the machine may change this afterwards. That is almost never what a problem with permissions needs.");
    }
    if ((c.name === "chmod" || c.name === "chown") && has(c, "R", "--recursive") && targets.slice(1).some((t) => TOP.test(t))) danger("Changes the owner or permissions of a whole system folder. Afterwards you may not be able to log in any more.");
    if (c.name === "kill" && (plain.includes("-9") || plain.includes("-KILL") || plain.includes("-SIGKILL"))) danger("With -9, the program can't save its work or clean up. Try kill without -9 first.");
    const off = /^(shutdown|poweroff|halt)$/.test(c.name) ? !has(c, "r", "--reboot") && !has(c, "c") && !has(c, "k") && !plain.includes("--show") && !(c.name !== "shutdown" && has(c, "w", "--wtmp-only")) : c.name === "systemctl" ? /^(poweroff|halt)$/.test(targets[0] ?? "") : /^(init|telinit)$/.test(c.name) && targets[0] === "0";
    if (off) danger("Turns the machine off. A server that you only reach over the network can't be switched on again from there. To restart it, use reboot.");
    if ((c.name === "userdel" && has(c, "r", "--remove")) || (c.name === "deluser" && plain.includes("--remove-home"))) danger("Deletes the user's home folder too, with everything in it.");
    if (c.name === "deluser" && plain.includes("--remove-all-files")) danger("Deletes all files of the user, wherever they are.");
    if (/^ip6?tables$/.test(c.name)) firewall(plain);
    if (c.name === "ufw" && targets[0] === "enable" && !plain.includes("--dry-run")) danger("If you are logged in with ssh, run ufw allow ssh first. Otherwise you lock yourself out.");
    if (c.name === "ufw" && targets[0] === "reset" && !plain.includes("--dry-run")) danger("Switches the firewall off and deletes all its rules. A copy of them stays in /etc/ufw.");
    if (c.name === "nft" && targets[0] === "flush" && targets[1] === "table") danger("Deletes all rules of this table.");
    if (c.name === "nft" && targets[0] === "flush" && targets[1] === "ruleset") danger("Deletes all rules of the firewall, also those that other programs need, such as Docker. After that, nothing is refused any more.");
    if (/^(docker|podman|docker-compose)$/.test(c.name)) containers(c, targets);
    if (c.name === "kubectl" && targets.includes("delete") && !plain.some((w) => /^--dry-run/.test(w))) {
      const what = targets[targets.indexOf("delete") + 1] ?? "";
      if (/^(ns|namespaces?)(\/|$)/.test(what)) danger("Deletes the namespace with everything that runs and is stored in it.");
      else if (plain.includes("--all") || plain.includes("--all=true")) danger(`Deletes all of them, not only one: kubectl get ${what || "…"} shows which ones.`);
    }
    if (c.name === "redis-cli" && targets.some((t) => /^flush(all|db)$/i.test(t))) danger("Deletes everything in this database at once.");
    if (/^(psql|mysql|mariadb|sqlite3)$/.test(c.name)) {
      if (plain.some((w) => /\b(DROP\s+(DATABASE|SCHEMA|TABLE)|TRUNCATE)\b/i.test(w))) danger("Deletes a whole table or database. Without a copy, nothing of it comes back.");
      else if (plain.some((w) => /\bDELETE\s+FROM\s+[\w.`]+\s*(;|$)/i.test(w))) danger("Without WHERE, DELETE deletes every row of the table.");
    }
    if (c.name === "dropdb" || (c.name === "mysqladmin" && targets.includes("drop"))) danger("Deletes the whole database. Without a copy, nothing of it comes back.");
    if (c.name === "crontab" && has(c, "r")) danger("Deletes your whole crontab at once. (To edit it, use -e, right next to the r on the keyboard.)");
    if (c.name === "git") {
      const words = fromSubcommand(plain);
      const [sub] = words;
      const own = { ...c, words };
      const names = words.slice(1).filter((w) => !isOption(w) && !isRedirection(w));
      if (sub === "push" && !has(own, "n", "--dry-run") && (has(own, "f", "--force") || names.slice(1).some((w) => w.startsWith("+")))) danger("Overwrites the history on the server, also the work of others. --force-with-lease refuses if there is something new.");
      if (sub === "reset" && words.includes("--hard")) danger("Throws away all changes that aren't committed.");
      if ((sub === "checkout" && (words.includes("--") || names[0] === ".")) || (sub === "restore" && !(has(own, "S", "--staged") && !has(own, "W", "--worktree")))) danger("Throws away your changes in these files that aren't committed.");
      else if ((sub === "checkout" && has(own, "f", "--force")) || (sub === "switch" && (has(own, "f", "--force") || words.includes("--discard-changes")))) danger("Throws away all changes that aren't committed.");
      if (sub === "stash" && names[0] === "clear") danger("Throws away everything that you put aside.");
      if (sub === "clean" && has(own, "f", "--force") && !has(own, "n", "--dry-run") && !has(own, "i", "--interactive")) danger("Deletes all files that git doesn't know. Run it with -n first to see which ones.");
    }

    const downloads = (list: Command[]) => list.some((d) => DOWNLOADS.has(d.name));
    const program = SHELLS.has(c.name) ? programOf(c) : undefined;
    const piped = c.from && (DOWNLOADS.has(c.from.name) || (c.from.from && DOWNLOADS.has(c.from.from.name)));
    const fetched = (word: string | undefined) => word !== undefined && /(\$\(|<\(|`)[^]*\b(curl|wget)\b/.test(word);
    if (SHELLS.has(c.name) && downloads(c.inside) ? fetched(program ?? c.words.join(" ")) : (SHELLS.has(c.name) && piped && program === undefined) || (/^(eval|source|\.)$/.test(c.name) && downloads(c.inside))) {
      danger("Runs whatever that address sends, right now and without showing it to you. Save it to a file and read it first, unless you trust the site completely.");
    }
    // eval "$(ssh-agent)" and the like are the normal way to start those.
    const suffix = c.name === "sed" && plain.map((w) => /^-[a-zA-Z]*?i([Enrsez]+)$/.exec(w)).find((m) => m);
    if (suffix) mistake(`Everything after -i is the ending for a copy of the old file. This makes a copy called FILE${suffix[1]} and doesn't turn on -${suffix[1]}. Write -i as an option of its own.`);
    if (c.name === "eval" && c.inside.length === 0) danger("eval runs text as a command. If part of it comes from a file, a person or the internet, so can the command.");

    // sort list.txt > list.txt
    const out = c.words.map(redirectTarget).filter((w) => w !== undefined).map(unquoted);
    for (let from: Command | undefined = c; from; from = from.from) {
      const reads = ["cat", "sort", "uniq", "grep", "sed", "awk", "cut", "tr", "head", "tail", "jq", "tac", "nl", "column", "paste"].includes(from.name);
      // The pattern of grep or the script of sed isn't a file.
      const texts = from.name === "tr" ? 2 : ["grep", "sed", "awk", "jq"].includes(from.name) ? 1 : 0;
      let seen = 0;
      const files = from.words.filter((w) => isOption(w) || isRedirection(w) || seen++ >= texts);
      const same = reads && out.find((w) => files.some((o) => unquoted(o) === w || new RegExp(`^<\\s*${w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}$`).test(unquoted(o))));
      if (same) danger(`The shell empties ${same} before ${from.name} can read it. Write to another file, then use mv to replace the old one.`);
    }
    if (c.sudo) {
      const appends = c.words.some((w) => ROOTS.test(unquoted(/^(?:\d|&)?>>\s*(\S.*)$/.exec(w)?.[1] ?? "")));
      if (appends || c.words.some((w) => ROOTS.test(unquoted(/^(?:\d|&)?>\|?\s*([^>&\s].*)$/.exec(w)?.[1] ?? "")))) mistake(`sudo doesn't apply to the redirection: your own shell opens the file, without root's permissions. Use … | sudo tee ${appends ? "-a " : ""}FILE instead.`);
    }
  };
  commandsIn(parts).forEach(check);
  if (/\bfor\s+\w+\s+in\s+(\$\(\s*(ls|find)\b|`\s*(ls|find)\b)/.test(code)) mistake("The names are split at spaces, so a file called “my photo.jpg” becomes two. Let the shell find the files: for f in *.jpg.");
  return [...found.values()];
}
