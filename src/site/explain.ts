// Explains a Bash command line part by part. It reads the line the way Bash
// does (words, quotes, operators, redirections, substitutions) and looks up
// commands and options in the reference pages (virtual:command-data). It never
// runs anything. What it doesn't know it says, rather than guessing.
import { OTHER_COMMANDS, RUNS_ANOTHER, SAME_AS, SEE } from "./explain-commands.ts";
import { TOOLS, type Tool } from "./explain-tools.ts";
import { describeChmod } from "./file-mode.ts";
import { regexUrl } from "./routes.ts";

export interface OptionInfo {
  flags: string[];
  arg?: string;
  /** Only for the option with something directly behind it: -psecret, but not -p. */
  attached?: boolean;
  text: string;
}
export interface CommandInfo {
  /** What the command does, in one sentence. */
  text: string;
  url: string;
  options: OptionInfo[];
}
export interface CommandData {
  commands: Record<string, CommandInfo>;
  /** Paths of the syntax pages that exist, e.g. "/syntax/pipe/". */
  pages: string[];
}

export interface ExplainedPart {
  /** The text exactly as in the line. All parts together are the whole line. */
  text: string;
  /** Without a note: spaces and line breaks. */
  note?: string;
  /** A page with more about it. */
  url?: string;
  /** What's inside a $( ), <( ) or the like. */
  inside?: ExplainedPart[];
  /** For the first part of each of these: where it begins in the text of the outer part. */
  at?: number;
  /** For the name of a command: the command, without its folder. */
  command?: string;
}

const KEYWORDS: Record<string, [note: string, page: string]> = {
  if: ["Starts a decision: runs the next command and looks at whether it succeeds.", "if"],
  then: ["What to do when the condition was true.", "if"],
  elif: ["Otherwise, if this next condition is true…", "if"],
  else: ["What to do when no condition was true.", "if"],
  fi: ["The end of the if.", "if"],
  while: ["Repeats as long as the next command succeeds.", "while-loop"],
  until: ["Repeats until the next command succeeds.", "while-loop"],
  do: ["The start of what is repeated.", "for-loop"],
  done: ["The end of the loop.", "for-loop"],
  esac: ["The end of the case.", "case"],
  "{": ["Starts a group: the commands up to } belong together.", "functions"],
  "}": ["The end of the group.", "functions"],
  "!": ["Turns success into failure and the other way round.", "exit-status"],
};

const TESTS: Record<string, string> = {
  "-e": "True if this exists (a file, folder or anything else).",
  "-f": "True if this is a regular file that exists.",
  "-d": "True if this is a folder that exists.",
  "-s": "True if this file exists and isn't empty.",
  "-r": "True if you may read this file.",
  "-w": "True if you may change this file.",
  "-x": "True if you may run this file (or enter this folder).",
  "-L": "True if this is a symbolic link.",
  "-h": "True if this is a symbolic link.",
  "-z": "True if this text is empty.",
  "-n": "True if this text is not empty.",
  "-v": "True if a variable with this name is set.",
  "-t": "True if this file descriptor is a terminal.",
  "-eq": "True if the two numbers are equal.",
  "-ne": "True if the two numbers are different.",
  "-lt": "True if the first number is less than the second.",
  "-le": "True if the first number is less than or equal to the second.",
  "-gt": "True if the first number is greater than the second.",
  "-ge": "True if the first number is greater than or equal to the second.",
  "-nt": "True if the first file is newer than the second.",
  "-ot": "True if the first file is older than the second.",
  "=": "True if the two texts are the same.",
  "==": "True if the two texts are the same (inside [[ ]], the right side may be a pattern).",
  "!=": "True if the two texts are different.",
  "=~": "True if the text matches the regular expression on the right.",
  "<": "True if the first text sorts before the second.",
  ">": "True if the first text sorts after the second.",
  "!": "Turns true into false and the other way round.",
  "&&": "Both sides must be true.",
  "||": "At least one side must be true.",
  "-a": "Both sides must be true (old style; two tests joined with && are clearer).",
  "-o": "At least one side must be true (old style; two tests joined with || are clearer).",
};

/** What the words after a command mean, when that depends on their position. */
const ROLES: Record<string, { args?: string[]; rest?: string; last?: string }> = {
  grep: { args: ["The pattern to look for."], rest: "Where to look." },
  sed: { args: ["The sed script: what to do with each line."], rest: "A file to read." },
  awk: { args: ["The awk program: what to do with each line."], rest: "A file to read." },
  jq: { args: ["The jq filter: what to take out of the JSON."], rest: "A file to read." },
  tr: { args: ["The characters to replace (or, with -d, to delete).", "The characters to put in their place."] },
  cp: { rest: "What to copy.", last: "Where the copy goes." },
  mv: { rest: "What to move or rename.", last: "The new place or name." },
  ln: { rest: "What the link points to.", last: "The name of the link." },
  rsync: { rest: "What to copy.", last: "Where the copy goes." },
  scp: { rest: "What to copy.", last: "Where the copy goes." },
  chmod: { args: ["The permissions to set."], rest: "What to change." },
  chown: { args: ["The new owner (and group, after the colon)."], rest: "What to change." },
  chgrp: { args: ["The new group."], rest: "What to change." },
  cd: { args: ["The folder to go to."] },
  mkdir: { rest: "The folder to create." },
  rm: { rest: "What to delete." },
  kill: { rest: "The process to signal." },
  ssh: { args: ["The machine to log in to (user@host, or just host)."] },
  echo: { rest: "Text to print." },
  printf: { args: ["The format: how to print the values after it."], rest: "A value to fill in." },
  find: { rest: "The folder to start from." },
  curl: { rest: "The address to request." },
  wget: { rest: "The address to download." },
  test: {},
  sleep: { args: ["How long to wait (in seconds, unless it ends in m, h or d)."] },
  timeout: { args: ["How long the command may run (in seconds, unless it ends in m, h or d)."] },
  man: { rest: "What to read about." },
  read: { rest: "The variable to put the text in." },
  export: { rest: "The variable that programs started from here will receive." },
  local: { rest: "A variable that only exists inside this function." },
  source: { args: ["The file to run in this same shell."], rest: "An argument for it." },
  ".": { args: ["The file to run in this same shell."], rest: "An argument for it." },
  exit: { args: ["The exit status: 0 means success, anything else failure."] },
  useradd: { rest: "The name of the new user." },
  crontab: { rest: "The file with the schedule." },
  seq: { rest: "Where to start, the step, and where to stop." },
  tee: { rest: "The file to write a copy to." },
  usermod: { rest: "The user to change." },
  userdel: { rest: "The user to delete." },
  groupadd: { rest: "The name of the new group." },
  passwd: { rest: "The user whose password changes." },
  su: { rest: "The user to become." },
  ping: { rest: "The machine to reach." },
  nc: { args: ["The machine to connect to.", "The port."] },
  dig: { rest: "The name to look up (or @ and the server to ask)." },
  mount: { args: ["The disk or partition. With --bind, --rbind or --make-rslave, a folder.", "The folder where its files appear."] },
  umount: { rest: "The disk, or the folder it is mounted on." },
  systemctl: { args: ["What to do, for example status, start, stop, restart or enable."], rest: "The service." },
  apt: { args: ["What to do, for example update, install, remove or search."], rest: "The package." },
  touch: { rest: "The file to create, or to give a new date." },
  tar: { rest: "What goes into the archive (or comes out of it)." },
  diff: { args: ["The first file.", "The second file."] },
  comm: { args: ["The first file.", "The second file."] },
  ps: {},
  xargs: {},
};

const FILE = { rest: "A file to read." };
for (const name of ["cat", "less", "more", "head", "tail", "sort", "wc", "cut", "nl", "tac", "rev", "paste", "column", "fold", "fmt", "strings", "xxd", "od", "sha256sum", "sha1sum", "md5sum", "zcat", "zgrep", "zless"]) ROLES[name] ??= FILE;
Object.assign(ROLES, {
  zgrep: ROLES.grep, egrep: ROLES.grep, fgrep: ROLES.grep,
  uniq: { args: ["The file to read.", "The file to write to."] },
  ls: { rest: "What to list." },
  du: { rest: "What to measure." },
  df: { rest: "Shows only the disk that this is on." },
  tree: { rest: "The folder to show." },
  stat: { rest: "What to describe." },
  file: { rest: "The file to look at." },
  rmdir: { rest: "The empty folder to delete." },
  nano: { rest: "The file to edit." },
  vi: { rest: "The file to edit." },
  vim: { rest: "The file to edit." },
  cmp: { args: ["The first file.", "The second file."] },
  join: { args: ["The first file.", "The second file."] },
  gzip: { rest: "The file to compress." },
  gunzip: { rest: "The file to unpack." },
  zip: { args: ["The archive to make."], rest: "What goes into it." },
  unzip: { args: ["The archive."], rest: "What to take out of it." },
  split: { args: ["The file to divide.", "The beginning of the names of the pieces."] },
  shred: { rest: "The file to destroy." },
  realpath: { rest: "The path to work out." },
  readlink: { rest: "The link to follow." },
  umask: { args: ["The permissions that new files don't get."] },
  history: { args: ["How many commands to show."] },
  shuf: FILE,
  base64: FILE,
  iconv: FILE,
  factor: { rest: "The number to split." },
  numfmt: { rest: "The number to write differently." },
  rename: { args: ["What to replace in the names.", "What to put in its place."], rest: "The file to rename." },
  flock: { args: ["The lock file: only one command at a time can hold it."] },
  patch: { args: ["The file to change.", "The file with the changes."] },
  printenv: { rest: "The variable to print." },
  let: { rest: "A calculation." },
  set: { rest: "A new argument: they become $1, $2 and so on." },
  namei: { rest: "The path to follow." },
  ip: { rest: "Part of the question or change." },
  basename: { args: ["The path.", "The ending to remove."] },
  dirname: { rest: "The path." },
  mktemp: { args: ["The pattern for the name; the X are replaced."] },
  install: { rest: "What to copy.", last: "Where the copy goes." },
  type: { rest: "The name to look up." },
  which: { rest: "The command to look for." },
  help: { rest: "The built-in command to explain." },
  apropos: { rest: "The word to look for." },
  alias: { rest: "The short name and what it stands for." },
  unalias: { rest: "The alias to remove." },
  unset: { rest: "What to remove." },
  readonly: { rest: "The variable that can't change any more." },
  declare: { rest: "The variable." },
  mapfile: { rest: "The array to fill." },
  readarray: { rest: "The array to fill." },
  shift: { args: ["How many arguments to drop."] },
  break: { args: ["How many loops to leave."] },
  continue: { args: ["How many loops to go on with."] },
  return: { args: ["The exit status of the function."] },
  trap: { args: ["What to do."], rest: "When to do it: a signal, or EXIT for the end of the script." },
  getopts: { args: ["The letters of the options; a colon after one means it takes a value.", "The variable for the letter found."] },
  shopt: { rest: "The option of Bash to change." },
  eval: { rest: "Part of the command to run." },
  expr: { rest: "Part of the calculation." },
  bc: FILE,
  wait: { rest: "The background job to wait for." },
  jobs: { rest: "The job to show." },
  fg: { args: ["The job to bring to the foreground."] },
  bg: { args: ["The job to let go on in the background."] },
  disown: { rest: "The job to let go." },
  pgrep: { args: ["The name (or part of it) to look for."] },
  pkill: { args: ["The name (or part of it) of the programs to signal."] },
  killall: { rest: "The name of the programs to stop." },
  pidof: { rest: "The name of the program." },
  id: { args: ["The user to show."] },
  groups: { args: ["The user to show."] },
  who: {},
  groupdel: { rest: "The group to delete." },
  "ssh-copy-id": { args: ["The machine that should accept your key (user@host)."] },
  sftp: { args: ["The machine to connect to (and the file or folder there)."] },
  "ssh-add": { rest: "The key to load." },
  service: { args: ["The service.", "What to do with it."] },
  dnf: { args: ["What to do, for example install, remove or search."], rest: "The package." },
  yum: { args: ["What to do, for example install, remove or search."], rest: "The package." },
  brew: { args: ["What to do, for example install, uninstall or search."], rest: "The package." },
  git: { args: ["What git should do."] },
  docker: { args: ["What docker should do."] },
  bash: { args: ["The script to run."], rest: "An argument for the script." },
  sh: { args: ["The script to run."], rest: "An argument for the script." },
  bats: { rest: "The file with tests." },
  shellcheck: { rest: "The script to check." },
  chsh: { rest: "The user to change." },
  logger: { rest: "The message to put in the log." },
  hostname: { args: ["The new name."] },
  pushd: { args: ["The folder to go to."] },
  cal: { rest: "The month or year to show." },
  tmux: { args: ["What tmux should do, for example new, ls or attach."], rest: "Part of what it should do." },
  tput: { args: ["What to ask for: bold, setaf (a colour), sgr0 (normal again), cols, lines…"], rest: "A value for it." },
  stty: { rest: "The setting to change (sane repairs all of them; size prints the size)." },
  chattr: { rest: "The file to protect or release." },
  lsattr: { rest: "The file or folder to look at." },
  chage: { rest: "The user." },
  vmstat: { args: ["A new line after this many seconds.", "How many lines."] },
  complete: { rest: "The command that gets this completion." },
  compgen: { args: ["The beginning of the word."] },
  lsof: { rest: "The file or folder: who has it open?" },
  truncate: { rest: "The file to cut or extend." },
  fallocate: { rest: "The file to reserve space for." },
  ulimit: { args: ["The new limit."] },
  bzip2: { rest: "The file to compress." },
  xz: { rest: "The file to compress." },
  zstd: { rest: "The file to compress." },
  bunzip2: { rest: "The file to unpack." },
  unxz: { rest: "The file to unpack." },
  bzcat: FILE, xzcat: FILE, zstdcat: FILE,
  xzgrep: ROLES.grep, bzgrep: ROLES.grep,
  script: { args: ["The file to record in."] },
  scriptreplay: { args: ["The file with the recording."] },
  mkfifo: { rest: "The name of the pipe." },
  dos2unix: { rest: "The file to change." },
  unix2dos: { rest: "The file to change." },
  ifconfig: { args: ["The network card."], rest: "What to change: up switches it on, down switches it off, and an address sets it." },
  at: { rest: "When to run it, such as 14:30, tomorrow or now + 5 minutes." },
  renice: { args: ["How nice: from -20 to 19."], rest: "The number of the process." },
  traceroute: { args: ["The machine to reach."] },
  getconf: { args: ["The limit or setting to print."], rest: "The place it applies to." },
  getent: { args: ["The list to look in: passwd (users), group, hosts and so on."], rest: "The name to look up." },
  shutdown: { args: ["When: now, +10 (in ten minutes) or a time such as 23:00."], rest: "The message for everybody who is logged in." },
  dpkg: { rest: "The package, or its .deb file." },
  ldd: { rest: "The program to look at." },
  locate: { rest: "The part of the name to look for." },
  nslookup: { args: ["The name or address to look up.", "The name server to ask."] },
  host: { args: ["The name or address to look up.", "The name server to ask."] },
  whois: { rest: "The name or address to look up." },
  nmap: { rest: "The machine or network to look at." },
  tcpdump: { rest: "The filter: which packets to show." },
  pv: { rest: "A file to read." },
  parallel: { rest: "One of the values for the command." },
  "apt-cache": { args: ["What to do, for example search, show or policy."], rest: "The package." },
  "apt-mark": { args: ["What to do, for example hold, unhold or showmanual."], rest: "The package." },
  "ssh-keyscan": { rest: "The server to ask." },
  telnet: { args: ["The machine to connect to.", "The port."] },
  sysctl: { rest: "The setting to show, or to change with NAME=VALUE." },
  adduser: { args: ["The new user. If a group follows, the user exists already and is added to it.", "The group."] },
  addgroup: { args: ["The new group. If two names follow on Alpine: the user to add to a group.", "The group."] },
  deluser: { args: ["The user to delete. If a group follows, the user is only taken out of it.", "The group."] },
  mkswap: { rest: "The file or partition to prepare." }, swapon: { rest: "The file or partition to use." }, swapoff: { rest: "The file or partition to give back." },
  taskset: { args: ["Which processors: a mask, or with -c a list of numbers."] },
  chrt: { args: ["How important it is: from 1 to 99, where 99 comes first. For -o, -b and -i, it must be 0."] },
  fuser: { rest: "The file, the folder, or a port such as 80/tcp." },
  "dpkg-deb": { args: ["The package, or with -b the folder.", "Where the result goes."] },
  init: { args: ["0 turns the machine off, 6 restarts it, 1 starts only what is needed for repairs."] },
  hyperfine: { rest: "A command to measure." },
  "dpkg-reconfigure": { rest: "The package." },
  "apt-key": { args: ["What to do: add, list or del."], rest: "The file with the key; a dash means the input." },
  mongosh: { args: ["The database, by its name or a whole address (mongodb://…)."] },
  chroot: { args: ["The folder that becomes /."] },
});

/** Options that no page lists: rare ones, and those of commands without a page. A word after the option is its value; see explain-tools.ts. */
const MORE_OPTIONS: Record<string, Record<string, string>> = {
  bash: {
    "-c COMMANDS": "Runs the commands in the next word instead of a script.", "-x": "Prints each command before it runs, to find mistakes.",
    "-n": "Only checks for syntax errors; nothing runs.", "-e": "Stops at the first command that fails.", "-u": "Treats unset variables as an error.",
    "-i": "Interactive: behaves as in a terminal, so ~/.bashrc is read.", "-l": "Starts as a login shell, so ~/.bash_profile or ~/.profile is read.",
    "-v": "Prints each line as it is read.", "-s": "Reads the commands from the input.",
    "-o SETTING": "Turns on the setting that follows, like set -o.", "--norc": "Doesn't read ~/.bashrc.", "--noprofile": "Doesn't read ~/.bash_profile or ~/.profile.",
  },
  declare: {
    "-a": "It's a list.", "-A": "It's a lookup table: names instead of numbers.", "-i": "It holds whole numbers.", "-r": "It can't be changed any more.", "-x": "Programs started from here receive it.",
    "-n": "The variable is another name for the one given.", "-g": "Also inside a function, it exists everywhere.", "-l": "Its text becomes small letters.", "-u": "Its text becomes capitals.",
    "-p": "Prints the variable as a command that would create it.", "-f": "Prints functions.", "-F": "Prints only the names of functions.",
  },
  shopt: { "-s": "Turns the option on.", "-u": "Turns the option off.", "-q": "Prints nothing; the exit status tells whether the option is on.", "-p": "Prints the settings as commands.", "-o": "Means the options of set -o." },
  readlink: { "-f": "Follows every link and prints the full path of what is at the end.", "-e": "Like -f, but fails if it doesn't exist." },
  unzip: { "-l": "Only lists what is inside.", "-d FOLDER": "Unpacks into this folder.", "-p": "Prints the file instead of saving it.", "-o": "Replaces existing files without asking.", "-q": "Reports nothing." },
  zip: { "-r": "Includes everything inside folders.", "-e": "Asks for a password to encrypt it.", "-q": "Reports nothing." },
  namei: { "-l": "Shows the permissions and owner of each part." },
  dirs: { "-v": "One folder per line, with its number.", "-c": "Empties the list." },
  renice: { "-n": "How nice the program should be: from -20 (first in line) to 19 (last).", "-p": "What follows are process IDs.", "-u": "What follows are users." },
  grep: {
    "--line-buffered": "Prints each line at once, also into a pipe.",
    "-NUM": "Also shows this many lines before and after each match.", "--color|--colour": "Marks what was found with a colour; =always also through a pipe.", "-x": "The whole line must match.", "-n": "Prints the line numbers.", "--exclude-dir NAME": "Leaves out folders with this name.", "-I": "Skips files that aren't text.",
    "-h": "Leaves out the file names.", "-H": "Prints the file name before each line.", "-m NUM": "Stops after this many matching lines.", "-a": "Treats every file as text.",
    "-s": "No messages about files that can't be read.", "-Z": "Ends each file name with a zero byte, for xargs -0.", "-f FILE": "Reads the patterns from a file, one per line.",
    "-b": "Prints the position of each match.", "-z": "Lines end with a zero byte.", "-P": "Perl-style regular expressions.",
  },
  ls: {
    "-Z": "Also prints the SELinux labels.",
    "-s": "Shows the space each file takes on the disk.", "-b": "Shows special characters in names as codes.", "-i": "Shows the number of each file (inode).", "-F": "Marks folders with / and programs with *.",
    "-g": "Like -l, without the owner.", "-o": "Like -l, without the group.", "-n": "Like -l, with numbers for the owner and group.", "-m": "Separates the names with commas.", "-U": "In the order of the disk, unsorted.",
    "-c": "Uses the time of the last change to the file's details.", "-u": "Uses the time the file was last read.", "-X": "Sorts by extension.", "-v": "Sorts numbers in names by value.",
    "--block-size SIZE": "The unit for sizes.",
  },
  find: { "-fstype TYPE": "On this kind of file system, such as ext4.", "-uid NUM": "That belong to the user with this number.", "-gid NUM": "That belong to the group with this number.", "-inum NUM": "With this number (inode).", "-links NUM": "With this many names (hard links).", "-lname PATTERN": "Links that point to something like this.", "-iregex PATTERN": "Like -regex, but upper and lower case are the same.", "-regextype TYPE": "How the regular expression is written, such as posix-extended.", "-xtype TYPE": "Like -type, but for a link, what it points to. -xtype l finds broken links.", "-xdev|-mount": "Stays on the same file system.", "-daystart": "Counts days from midnight.", "-ls": "Prints details, like ls -l.", "-fprint FILE": "Writes the names to this file.", "-nouser": "Whose owner no longer exists.", "-nogroup": "Whose group no longer exists.", "-newerct TIME": "Whose contents or details changed after this time. touch can't set that time back, as it can with the one that -newermt looks at.", "-newerat TIME": "That were read after this time.", "-cnewer FILE": "Whose contents or details changed after this file did.", "-samefile FILE": "The same file under other names.", "-regex PATTERN": "Whose whole path matches this regular expression.", "-quit": "Stops the search." },
  lsof: { "-d LIST": "Only these file descriptors." },
  tar: { "-I|--use-compress-program PROGRAM": "Compresses with this program, such as zstd.", "-u|--update": "Adds only files that are newer than those in the archive.", "-A|--concatenate": "Adds the contents of other archives.", "-m|--touch": "The files get the time of now, not the stored one.", "-P|--absolute-names": "Keeps the / at the start of names.", "-h|--dereference": "Packs the files that links point to, not the links.", "-k|--keep-old-files": "Doesn't replace files that are there already.", "-O|--to-stdout": "Prints the files instead of saving them.", "-T|--files-from FILE": "Packs what is listed in this file.", "-S|--sparse": "Saves space where files have long stretches of zeros.", "-W|--verify": "Reads the archive again and compares." },
  scp: { "-3": "Copies between two other machines, through this one.", "-4": "Only over IPv4.", "-6": "Only over IPv6.", "-C": "Compresses what is sent, for slow connections.", "-l LIMIT": "No faster than this many kilobits a second.", "-O": "Uses the old protocol, for servers without SFTP.", "-J HOST": "Goes through this machine.", "-F FILE": "Reads the settings from this file instead of ~/.ssh/config.", "-o SETTING": "A setting, as in ~/.ssh/config.", "-q": "Without the progress.", "-v": "Reports every step, to find a problem." },
  ps: { "-Z": "Also prints the SELinux labels.", "-aux": "Works like aux without a dash: every process on the system, with its user." },
  nc: { "-4": "Only over IPv4.", "-6": "Only over IPv6.", "-u": "UDP instead of TCP.", "-k": "Goes on waiting after a connection has ended.", "-n": "Looks up no names.", "-p PORT": "The port on this side.", "-q SECONDS": "Ends this long after the input has ended.", "-U": "A socket on this machine instead of a port.", "-N": "Ends the connection when the input has ended." },
  dig: { "-4": "Only over IPv4.", "-6": "Only over IPv6.", "-t KIND": "Asks for this kind of entry, such as MX (mail) or TXT.", "-p PORT": "The port of the name server.", "-f FILE": "Asks for all names listed in this file." },
  ping: { "-4": "Only over IPv4.", "-6": "Only over IPv6." },
  split: { "-NUM": "This many lines for each piece." },
  fold: { "-NUM": "This many characters for each line." },
  fmt: { "-NUM": "At most this many characters for each line." },
  awk: { "-i|--include FILE": "Loads this first. With inplace, the files themselves are changed (gawk)." },
  ulimit: { "-S": "The limit that the user may raise again.", "-H": "The limit that only root can raise.", "-a": "All limits.", "-n": "How many files may be open at once.", "-s": "The size of the stack.", "-u": "How many processes one user may have." },
  mount: { "--rbind": "Makes a folder appear in a second place, with everything that is mounted in it.", "--make-rslave": "What is unmounted there stays mounted here.", "--bind": "Makes a folder appear in a second place.", "-a": "Mounts everything listed in /etc/fstab." },
  sftp: { "-q": "Reports only errors.", "-b FILE": "Runs the commands in this file.", "-P PORT": "The port of the server.", "-i FILE": "Uses this private key." },
  hash: { "-r": "Forgets all remembered places." },
  lsattr: { "-a": "Shows hidden files too.", "-d": "Shows the folder itself, not what's in it.", "-R": "Also in the folders inside." },
  compgen: { "-W LIST": "Prints the words of this list that fit.", "-X PATTERN": "Leaves out what matches this pattern (with a ! in front: everything else).", "-G PATTERN": "Prints the names that match this pattern.", "-f": "Prints names of files.", "-d": "Prints names of folders.", "-c": "Prints names of commands.", "-A KIND": "Prints names of this kind, for example function or variable.", "-v": "Prints names of variables.", "-u": "Prints names of users.", "-a": "Prints names of aliases.", "-b": "Prints names of built-ins." },
  pidof: { "-x": "Finds scripts too.", "-s": "Prints only one number." },
  scriptreplay: { "-T FILE": "The file with the times.", "-t FILE": "The file with the times.", "-d NUM": "This many times faster.", "-m SECONDS": "No pause is longer than this." },
  fallocate: { "-l SIZE": "How much space.", "-d": "Gives back the parts that contain only zeros." },
  xzgrep: { "-c": "Counts the lines instead of printing them.", "-i": "Ignores upper and lower case." },
  "ssh-add": { "-l": "Lists the keys that are loaded.", "-D": "Forgets all keys.", "-d": "Forgets this key.", "-t SECONDS": "Forgets the key after this time.", "-q": "Reports nothing." },
  wget: {
    "-nH|--no-host-directories": "Without a folder named after the server.", "--cut-dirs NUM": "Leaves out this many folders of the address.", "-nd|--no-directories": "Puts all files into one folder.", "-R|--reject LIST": "Doesn't keep files with these names or endings.", "-A|--accept LIST": "Only keeps files with these names or endings.", "-m|--mirror": "Copies a whole website, and later only what has changed.",
    "-E|--adjust-extension": "Adds .html to the names of pages.", "-H|--span-hosts": "Also follows links to other servers.", "-D|--domains LIST": "Only follows links to these servers.", "-X|--exclude-directories LIST": "Leaves out these folders.", "-N|--timestamping": "Only downloads what is newer than your copy.", "-nv|--no-verbose": "Prints only one line for each file.", "-v|--verbose": "Reports everything. That's usual.", "-a|--append-output FILE": "Adds wget's own messages to this file.",
    "-t|--tries NUM": "Tries this many times; 0 means without end.", "-w|--wait SECONDS": "Waits this long between two downloads.", "--random-wait": "Sometimes waits longer, sometimes shorter.", "--retry-connrefused": "Also tries again if the server refuses.", "--limit-rate SPEED": "No faster than this, such as 500k a second.", "--progress HOW": "How to show the progress, such as dot or bar.", "--show-progress": "Shows the progress, also with -q or -nv.",
    "--user USER": "The user name for the website.", "--password PASSWORD": "The password. It stays in the history; --ask-password is safer.", "--ask-password": "Asks for the password.", "--post-data TEXT": "Sends this to the server, like a form.", "--post-file FILE": "Sends this file to the server.", "--method NAME": "The kind of request, such as PUT.", "--body-data TEXT": "Sends this with it.", "--referer URL": "Says that you come from this page.", "--content-disposition": "Uses the name that the server suggests.", "--load-cookies FILE": "Sends the cookies in this file.", "--save-cookies FILE": "Stores the cookies in this file.", "--keep-session-cookies": "Also those that a browser would soon forget.", "-e|--execute SETTING": "Uses this setting, such as robots=off to ignore what a website asks of such programs.", "-4": "Only over IPv4.", "-6": "Only over IPv6.",
    "--http-user USER": "The user name for the website.", "--http-password PASSWORD": "The password. It stays in the history.", "--ftp-user USER": "The user name for an FTP server.", "--ftp-password PASSWORD": "The password. It stays in the history.", "--max-redirect NUM": "Follows this many redirections to other addresses.", "--compression HOW": "auto accepts compressed answers.", "--certificate FILE": "Shows the server this certificate of yours.", "--private-key FILE": "The key that belongs to it.", "-K|--backup-converted": "Keeps the pages as they were, before -k changed them.",
  },
  ss: { "-w": "Shows raw sockets.", "-x": "Shows sockets on this machine (Unix).", "-e": "Shows more details.", "-m": "Shows how much memory they use.", "-i": "Shows details of TCP.", "-o": "Shows timers.", "-r": "Prints names instead of addresses.", "-K": "Closes the connections that fit, by force.", "-A KINDS": "Only these kinds, such as tcp,udp.", "-f KIND": "Only this kind, such as inet (IPv4) or unix.", "-Z": "Shows the SELinux marks of the programs.", "-O": "One line for each." },
  ssh: { "-4": "Only over IPv4.", "-6": "Only over IPv6.", "-X": "Shows the windows of programs there on your screen.", "-Y": "Shows the windows of programs there on your screen, and trusts these programs.", "-x": "Shows no windows of programs there.", "-C": "Compresses what is sent, for slow connections.", "-c METHOD": "How to encrypt.", "-S FILE": "The socket of a shared connection.", "-M": "Shares this connection with later ones.", "-O WHAT": "Tells a shared connection what to do: check, stop or exit.", "-a": "Doesn't lend your keys to that machine.", "-b ADDRESS": "Uses this address of your machine.", "-V": "Prints the version and stops.", "-W HOST:PORT": "Connects the input and output with this address, as seen from there.", "-s": "Asks for a subsystem of the server, such as sftp.", "-F FILE": "Reads the settings from this file instead of ~/.ssh/config.", "-G": "Only prints the settings that apply to this server." },
  apt: { "--no-install-recommends": "Leaves out packages that are only recommended.", "--update|-U": "Loads the lists of packages first, like apt update.", "-S|--snapshot TIME": "Takes the packages as they were at this time, such as 20260301T000000Z.", "--install-suggests": "Also installs packages that are only suggested.", "-q": "Fewer messages.", "-qq": "Only prints errors.", "--purge": "Removes the settings too.", "--only-upgrade": "Only updates packages that are installed already.", "--no-upgrade": "Leaves packages alone that are installed already.", "--fix-broken": "Repairs packages that are only half installed.", "-f": "Repairs packages that are only half installed.", "-m|--fix-missing|--ignore-missing": "Goes on if a package can't be downloaded.", "--reinstall": "Installs the package again.", "-s": "Only shows what would happen.", "-d|--download-only": "Only downloads the packages.", "-t|--target-release|--default-release NAME": "Takes the packages from this release, such as bookworm-backports.", "-o|--option NAME=VALUE": "Uses this setting only for this command.", "--auto-remove|--autoremove": "Also removes packages that were only needed by these.", "--allow-downgrades": "Also goes back to an older version.", "--allow-unauthenticated": "Also installs packages that nobody has signed. That is dangerous.", "--print-uris": "Only prints the addresses of the packages.", "--force-yes": "Goes on even when that is dangerous. Outdated.", "--assume-yes": "Answers yes to all questions, for scripts.", "--assume-no": "Answers no to all questions, which only shows the plan.", "-V|--verbose-versions": "With the full versions." },
  ionice: { "-c|--class CLASS": "The class: 3 only uses the disk when nobody else does.", "-n|--classdata LEVEL": "The level in the class: from 0 (first) to 7 (last).", "-p|--pid PID": "Changes this running process.", "-t|--ignore": "Runs the command also if that fails." },
  taskset: { "-c|--cpu-list": "The processors are a list, such as 0,2.", "-p|--pid": "Works on a program that is running: its process ID comes last.", "-a|--all-tasks": "All parts of the program." },
  chrt: { "-f|--fifo": "Runs until it is finished or waits by itself.", "-r|--rr": "Takes turns with others that are equally important. That's what it does without an option.", "-o|--other": "Like a normal program.", "-b|--batch": "For long work that nobody waits for.", "-i|--idle": "Only runs when nothing else does.", "-p|--pid": "Works on a program that is running: its process ID comes last.", "-m|--max": "Shows the possible numbers." },
  stdbuf: { "-o MODE": "How output is collected: L for line by line, 0 for not at all.", "-e MODE": "How error messages are collected: L for line by line, 0 for not at all.", "-i MODE": "How the input is collected: 0 for not at all." },
  parallel: { "-j|--jobs NUM": "How many run at the same time.", "-k|--keep-order": "Prints the results in the order of the input.", "--bar": "Shows how far it is.", "--eta": "Shows when it will be done.", "--progress": "Shows how many are running.", "--dry-run|--dryrun": "Only prints the commands.", "-a|--arg-file FILE": "Reads the values from this file.", "-n|--max-args NUM": "Gives each command this many values.", "-N NUM": "Gives each command this many values: {1}, {2} …", "-m": "Gives each command as many values as possible.", "-X": "Gives each command as many values as possible.", "-0|--null": "The values end with a zero byte, as from find -print0.", "-C|--colsep PATTERN": "Cuts each line into columns here: {1}, {2} …", "--header HOW": "With :, the first line has the names of the columns.", "--joblog FILE": "Writes down when each one ran and how it ended.", "--resume": "Skips what is in that file already.", "--halt WHEN": "When to stop, such as now,fail=1 at the first error.", "--retries NUM": "Tries again this many times after an error.", "--timeout SECONDS": "Ends each one after this time.", "--delay SECONDS": "Waits this long between two starts.", "--results FOLDER": "Stores each output in a file of this folder.", "-S|--sshlogin MACHINES": "Runs them on these machines, over SSH.", "--tag": "With the value in front of each line.", "--line-buffer|--lb": "Mixes the output, line by line, as it comes.", "-u|--ungroup": "Mixes the output as it comes.", "--pipe": "Divides the input among several commands.", "--block SIZE": "In pieces of this size.", "-I TEXT": "This stands for the value, instead of {}.", "-v|--verbose": "Also prints the commands.", "--will-cite": "Leaves out the note for scientists." },
  entr: { "-r": "Stops the program first if it is still running.", "-c": "Clears the screen each time.", "-s LINE": "Gives what follows to the shell as a command line.", "-d": "Ends when a new file appears in one of the folders, so that a loop can start again with it.", "-p": "Waits for the first change before it runs the command.", "-n": "Doesn't use the keyboard, for scripts.", "-z": "Ends after the command has run once.", "-a": "Also counts changes while the command is running." },
  fuser: { "-k|--kill": "Ends these programs, without asking.", "-i|--interactive": "With -k: asks first.", "-v|--verbose": "Shows the users and the names of the programs.", "-u|--user": "Shows the users.", "-n|--namespace KIND": "What to look for: file, tcp or udp.", "-m|--mount": "Everything on the same file system, for example on this USB stick.", "-TERM": "With -k: asks them to end, instead of ending them at once.", "-s|--silent": "Prints nothing; the exit status is the answer.", "-4": "Only IPv4.", "-6": "Only IPv6." },
  nginx: { "-t": "Only checks the configuration.", "-s SIGNAL": "Tells the running nginx what to do: reload, stop or quit.", "-T": "Checks the configuration and prints all of it.", "-c FILE": "Reads this configuration instead of the usual one.", "-g SETTINGS": "Adds these settings; daemon off; keeps it in the foreground, for containers.", "-p FOLDER": "Looks for its files in this folder.", "-q": "With -t: only prints errors.", "-v": "Prints the version and stops.", "-V": "Prints the version and how nginx was built." },
  sysctl: { "-w|--write": "Changes a setting until the next start.", "-p|--load FILE": "Reads the settings from the file that follows, or from /etc/sysctl.conf.", "--system": "Reads all files in which the system keeps settings, such as those in /etc/sysctl.d.", "-a|--all": "Shows all settings.", "-n|--values": "Prints only the value.", "-q|--quiet": "Doesn't print what it changes.", "-e|--ignore": "Doesn't mind settings that don't exist." },
  swapon: { "--show": "Shows what is used as swap.", "-s|--summary": "Shows what is used as swap. Older than --show.", "-a|--all": "Starts using everything that /etc/fstab lists as swap.", "-p|--priority NUM": "Swap with a higher number is used first.", "-v|--verbose": "Reports what it does." },
  swapoff: { "-a|--all": "Gives back everything that is used as swap.", "-v|--verbose": "Reports what it does." },
  "ssh-keyscan": { "-H": "Hides the names of the servers in the output.", "-t KIND": "Only keys of this kind, such as ed25519.", "-p PORT": "The port of the server.", "-f FILE": "Asks all servers listed in this file.", "-T SECONDS": "Waits this long for an answer.", "-4": "Only over IPv4.", "-6": "Only over IPv6." },
  adduser: { "--disabled-password": "Without a password: logging in only works with a key.", "--disabled-login": "The user can't log in.", "--gecos|--comment TEXT": "The full name and other details, so that it doesn't ask for them.", "--system": "A user for a service, not for a person.", "--group": "Also creates a group with the same name.", "--ingroup GROUP": "The main group.", "--home FOLDER": "The home folder.", "--no-create-home": "Doesn't create the home folder.", "--shell PROGRAM": "The shell.", "--uid NUM": "The number of the user.", "--gid NUM": "The number of the main group.", "--quiet": "Reports less.", "-D": "Without a password (Alpine).", "-S": "A user for a service, not for a person (Alpine).", "-G GROUP": "The group (Alpine).", "-H": "Doesn't create the home folder (Alpine).", "-h FOLDER": "The home folder (Alpine).", "-s PROGRAM": "The shell.", "-u NUM": "The number of the user.", "-g TEXT": "The full name (Alpine).", "-m": "Creates the home folder (Fedora, where adduser is another name for useradd)." },
  deluser: { "--remove-home": "Deletes the home folder too.", "--remove-all-files": "Deletes all files of the user, wherever they are.", "--backup": "Packs the files into an archive first.", "--backup-to FOLDER": "Puts that archive here.", "--system": "Only if it is a user for a service.", "--group": "Deletes a group instead.", "--quiet": "Reports less." },
  addgroup: { "--gid|-g NUM": "The number of the group.", "--system|-S": "A group for a service, not for people." },
  poweroff: { "-f|--force": "Doesn't wait until all services have ended.", "-p|--poweroff": "Also switches the power off.", "--halt": "Stops the system, but leaves the power on.", "--reboot": "Restarts the machine instead.", "-w|--wtmp-only": "Only notes it in the log; the machine stays on.", "--no-wall": "Doesn't tell the people who are logged in." },
  host: { "-t KIND": "Asks for this kind of entry, such as MX (mail) or TXT." },
  // Commands that run another command.
  doas: { "-u USER": "Runs the command as this user, not as root.", "-s": "Starts a shell.", "-n": "Fails instead of asking for a password." },
  sshpass: { "-p PASSWORD": "The password. It stays in the history, and others may see it.", "-f FILE": "Reads the password from this file.", "-e": "Takes the password from the variable SSHPASS." },
  cpulimit: { "-l|--limit NUM": "How much it may use: 50 is half a processor.", "-p|--pid PID": "This running process.", "-e|--exe NAME": "The program with this name.", "-b|--background": "Goes on in the background.", "-m|--monitor-forks|-i|--include-children": "Also the programs that it starts." },
  unbuffer: { "-p": "It stands in the middle of a pipe, so it reads its input." },
  caffeinate: { "-i": "It doesn't fall asleep, even if nobody uses it.", "-d": "The screen stays on too.", "-s": "As long as it is plugged in.", "-t SECONDS": "For this long.", "-w PID": "Until this process ends." },
  "systemd-cat": { "-t|--identifier NAME": "The name in the journal.", "-p|--priority LEVEL": "How important the lines are, such as info or err." },
  "systemd-run": { "--user": "With your own services instead of the system's.", "--scope": "Runs it right here, not in the background, but as a group that systemd knows.", "-u|--unit NAME": "The name of the service.", "-p|--property NAME=VALUE": "A setting for the service, such as MemoryMax=500M.", "-t|--pty": "Shows its output here and lets you type into it.", "-P|--pipe": "Connects it with the pipe.", "--wait": "Waits until it is finished.", "-G|--collect": "Forgets the service afterwards, even if it failed.", "--on-calendar TIME": "Runs it at this time, such as daily or 03:00.", "--on-active TIME": "Runs it after this time, such as 2h.", "--uid USER": "As this user.", "--gid GROUP": "As this group.", "-E|--setenv NAME=VALUE": "Sets an environment variable for it.", "--working-directory FOLDER": "Starts in this folder.", "-d|--same-dir": "Starts in the current folder.", "-r|--remain-after-exit": "The service stays in the list afterwards.", "-q|--quiet": "Reports less.", "--description TEXT": "A description." },
  unshare: { "-m|--mount": "With its own view of what is mounted.", "-n|--net": "With a network of its own, without a connection.", "-p|--pid": "With process numbers of its own.", "-f|--fork": "Starts the command as a new process. -p needs that.", "--mount-proc": "Shows only its own processes in /proc.", "-u|--uts": "With a machine name of its own.", "-i|--ipc": "Without shared memory.", "-U|--user": "With users of its own.", "-r|--map-root-user": "Inside, you are root; outside, you stay who you are.", "-C|--cgroup": "With its own view of the limits.", "-R|--root FOLDER": "This folder becomes /.", "-w|--wd FOLDER": "Starts in this folder." },
  nsenter: { "-t|--target PID": "The process whose surroundings it enters.", "-a|--all": "Enters all of them.", "-m|--mount": "Sees its files.", "-n|--net": "Uses its network.", "-p|--pid": "Sees its processes.", "-u|--uts": "Has its machine name.", "-i|--ipc": "Uses its shared memory.", "-U|--user": "Has its users.", "-C|--cgroup": "Has its limits.", "-r|--root": "Has its /.", "-w|--wd": "Starts in its current folder." },
  ltrace: { "-c": "Only counts, and prints a table at the end.", "-e FILTER": "Only these functions.", "-f": "Also the programs that it starts.", "-p PID": "Watches this running process.", "-o FILE": "Writes to this file.", "-S": "Also shows what it asks of the kernel.", "-s NUM": "Prints this much of each text.", "-t": "With the time.", "-T": "Shows how long each call took." },
  valgrind: { "--leak-check": "How closely to look for memory that is never given back.", "--show-leak-kinds": "Which kinds of it to show.", "--track-origins": "With =yes, also says where a wrong value came from.", "--tool": "What to measure; memcheck looks for memory mistakes.", "--log-file": "Writes to this file.", "-s": "With a summary of the mistakes." },
  firejail: { "--net": "Its network; none means no network.", "--private": "With an empty home folder, or with this one.", "--noprofile": "Without the rules that exist for this program.", "--quiet": "Reports nothing.", "--list": "Lists what is running like this." },
  "yum-config-manager": { "--add-repo URL": "Adds this one.", "--enable NAME": "Switches this one on.", "--disable NAME": "Switches this one off." },
  "dpkg-deb": { "-b|--build": "Makes a package out of a folder.", "--root-owner-group": "All files in it belong to root.", "-c|--contents": "Lists the files in a package.", "-I|--info": "Prints what the package says about itself.", "-x|--extract": "Unpacks the files into a folder.", "-R|--raw-extract": "Unpacks the files, and what the package says about itself." },
  prlimit: { "-p|--pid PID": "This running process.", "--nofile|-n": "How many files may be open at once.", "--as|-v": "How much memory it may use.", "--cpu|-t": "How many seconds of processor time." },
  hyperfine: { "-w|--warmup NUM": "Runs each command this often first, without measuring.", "-r|--runs NUM": "Measures exactly this many times.", "-m|--min-runs NUM": "Measures at least this many times.", "-p|--prepare LINE": "Runs this before each measurement.", "-s|--setup LINE": "Runs this once before.", "-c|--cleanup LINE": "Runs this once afterwards.", "-N": "Without a shell, for very short commands.", "-i|--ignore-failure": "Goes on even if a command fails.", "-L|--parameter-list NAME VALUES": "Runs the command with each of these values in place of {NAME}.", "--export-json FILE": "Also writes the results to this file, as JSON.", "--export-markdown FILE": "Also writes the results to this file, as a table.", "--show-output": "Shows what the commands print." },
  sudo: { "-U USER": "With -l: what this user may do." },
  sort: { "-C": "Only checks whether the lines are in order; the exit status is the answer." },
  tail: { "-z": "Lines end with a zero byte." },
  head: { "-z": "Lines end with a zero byte." },
  date: { "-f FILE": "Reads the dates from a file, one per line." },
  local: { "-n": "The variable is another name for the one given.", "-r": "It can't be changed any more.", "-a": "It's a list.", "-A": "It's a lookup table.", "-i": "It holds whole numbers." },
  readonly: { "-p": "Lists all of them.", "-a": "It's a list.", "-A": "It's a lookup table.", "-f": "What follows are functions." },
  rsync: { "-r|--recursive": "With everything inside folders.", "-l|--links": "Copies links as links.", "-p|--perms": "Keeps the permissions.", "-t|--times": "Keeps the times.", "-g|--group": "Keeps the group.", "-o|--owner": "Keeps the owner, if you are root.", "-D": "With device files and other special files.", "-H|--hard-links": "Keeps hard links.", "-A|--acls": "Keeps the additional permissions (ACL).", "-X|--xattrs": "Keeps additional details about files (extended attributes).", "-x|--one-file-system": "Stays on the same file system.", "-u|--update": "Skips files that are newer there.", "-c|--checksum": "Compares the contents, not only size and time.", "-S|--sparse": "Saves space where files have long stretches of zeros.", "-W|--whole-file": "Copies whole files, not only what changed in them.", "-L|--copy-links": "Copies the files that links point to.", "-R|--relative": "Keeps the whole path of the names.", "-b|--backup": "Keeps a copy of what it replaces or deletes.", "--backup-dir FOLDER": "Puts these copies here.", "-q|--quiet": "Reports only errors.", "-4": "Only over IPv4.", "-6": "Only over IPv6.", "--files-from FILE": "Copies what is listed in this file.", "--exclude-from FILE": "Leaves out what is listed in this file.", "--chown USER:GROUP": "What the copies belong to.", "--chmod MODE": "The permissions of the copies.", "--bwlimit SPEED": "No faster than this.", "--numeric-ids": "Keeps the numbers of users and groups, not their names.", "--inplace": "Writes into the existing files.", "--delete-after": "Deletes there what is gone here, after copying.", "--delete-excluded": "Also deletes there what is left out.", "--rsync-path COMMAND": "What to start there, such as sudo rsync.", "--max-size SIZE": "Skips larger files.", "--include PATTERN": "Copies what matches this, although a later --exclude would leave it out.", "-m": "Leaves out folders in which nothing is copied.", "--ignore-existing": "Skips files that are already there.", "--remove-source-files": "Deletes each file here once it is copied.", "--link-dest FOLDER": "Files that are the same in this older copy become hard links to it and take no space." },
  umount: { "-R": "Also what is mounted inside it." },
  reboot: { "-f|--force": "At once, without ending the services first. What isn't saved is lost.", "-w": "Only writes it into the log." },
  journalctl: { "--user": "Only the messages of your own services. Without sudo.", "-1": "With -b: the messages from before the last restart." },
  pgrep: { "-g": "Only processes of this group." },
  nslookup: { "-type TYPE": "Which kind of entry to ask for, such as MX for mail or TXT.", "-debug": "Prints the whole answer." },
  curl: { "--mail-from ADDRESS": "Who sends the mail.", "--mail-rcpt ADDRESS": "Who gets the mail.", "--crlf": "Ends each line as mail servers want it.", "--retry-connrefused": "With --retry: also tries again if nobody is listening yet.", "-4|--ipv4": "Only over IPv4.", "-6|--ipv6": "Only over IPv6.", "-x|--proxy ADDRESS": "Goes through this proxy.", "-T|--upload-file FILE": "Uploads this file.", "-c|--cookie-jar FILE": "Stores the cookies in this file.", "-b|--cookie DATA": "Sends these cookies, or those in this file.", "--data-binary DATA": "Sends this exactly as it is. An @ in front means a file.", "--data-raw DATA": "Sends this, also if it starts with an @.", "--json DATA": "Sends this as JSON.", "-F|--form NAME=VALUE": "Sends a form. An @ in front of the value means a file.", "--cacert FILE": "Accepts certificates that are signed by this one.", "-E|--cert FILE": "Shows the server this certificate of yours.", "--key FILE": "The key that belongs to it.", "--resolve HOST:PORT:ADDRESS": "Uses this address for the name, without looking it up.", "-#|--progress-bar": "Shows the progress as a simple bar.", "-k|--insecure": "Accepts any certificate. Then nobody checks who answers.", "-A|--user-agent TEXT": "Says that it is this browser or program.", "-e|--referer ADDRESS": "Says that you come from this page.", "-m|--max-time SECONDS": "Gives up after this time.", "--connect-timeout SECONDS": "Gives up if there is no connection after this time.", "--retry NUM": "Tries again this often.", "-C|--continue-at POSITION": "Goes on with a download. A dash works out where.", "-w|--write-out FORMAT": "Prints this afterwards, such as %{http_code}.", "-N|--no-buffer": "Prints everything as soon as it comes.", "-r|--range FROM-TO": "Only this part, in bytes.", "-R|--remote-time": "The file gets the time it has on the server.", "-J|--remote-header-name": "With -O: uses the name that the server suggests.", "-K|--config FILE": "Reads options from this file.", "-n|--netrc": "Takes the password from ~/.netrc.", "-Z|--parallel": "Several downloads at the same time.", "--http1.1": "Speaks this version of HTTP.", "--http2": "Speaks this version of HTTP, if the server can.", "--compressed": "Asks for a compressed answer, and unpacks it.", "--fail-with-body": "Counts an error from the server as a failure, and still prints the answer.", "-G": "Puts the data into the address, behind a ?.", "--data-urlencode DATA": "Data to send; special characters are written as %20 and the like." },
};
MORE_OPTIONS.sh = MORE_OPTIONS.bash;
MORE_OPTIONS.zgrep = MORE_OPTIONS.grep;
MORE_OPTIONS.typeset = MORE_OPTIONS.declare;
MORE_OPTIONS.halt = MORE_OPTIONS.poweroff;

function moreOptions(name: string): OptionInfo[] {
  return Object.hasOwn(MORE_OPTIONS, name) ? optionList(MORE_OPTIONS[name]) : [];
}

/**
 * "With push, replace what is there; with clean, really delete." after git push: "Replace what is there."
 * Nothing if all of it is about other words: after git tag, that text says nothing about -f.
 */
function onlyFor(sub: string | undefined, text: string): string | undefined {
  if (!sub) return text;
  const parts = text.split(/(?:; |\. )(?=with )/i).map((part) => /^with ((?:[\w.-]+, )+[\w.-]+ (?:and|or) [\w.-]+|[\w.-]+(?: (?:and|or) [\w.-]+)?), (.*)$/i.exec(part));
  const own = parts.find((m) => m?.[1].split(/, | (?:and|or) /).includes(sub));
  if (own) return sentence(capital(own[2]));
  return parts.every((m) => m && !m[1].startsWith("-")) ? undefined : text;
}

function optionList(options: Record<string, string> = {}): OptionInfo[] {
  return Object.entries(options).map(([key, text]) => {
    const attached = /^(-\w)\[\w+\]$/.exec(key);
    if (attached) return { flags: [attached[1]], attached: true, text };
    const [flags, ...arg] = key.split(" ");
    return { flags: flags.split("|"), arg: arg.join(" ") || undefined, text };
  });
}

/** Options whose value may be left out: it must be written with a =, so the next word isn't it. */
const ONLY_WITH_EQUALS = new Set(["ls --color", "cp --backup", "cp --preserve", "cp --update", "mv --backup", "mv --update", "df --output", "mktemp --tmpdir", "xargs --max-lines"]);

/** What the words like "if=disk.img" of dd mean. */
const DD: Record<string, string> = {
  oflag: "How to write; sync waits until each block is really on the disk.",
  iflag: "How to read; fullblock waits for complete blocks.",
  if: "The file or disk to read from.", of: "The file or disk to write to. What was there is overwritten.", bs: "How much to copy at a time.",
  count: "How many blocks to copy.", skip: "How many blocks of the input to skip first.", seek: "How many blocks of the output to skip first.",
  status: "How much to report while copying.", conv: "How to treat the data on the way.",
};

/** Commands that run another command: how many words come before it. */
const WRAPPERS: Record<string, number> = {
  sudo: 0, xargs: 0, nohup: 0, nice: 0, env: 0, exec: 0, command: 0, builtin: 0, time: 0, watch: 0, timeout: 1, setsid: 0, flock: 1, strace: 0, ssh: 1,
  ...RUNS_ANOTHER,
};

/** Their long options have a single dash, too: -strict isn't -s with a value. */
const ONE_DASH = new Set(["find", "openssl", "ffmpeg", "ffprobe", "ffplay", "sqlite3"]);

/** They give one quoted word such as 'ls -l | wc -l' to the shell, as a whole command line. */
const TAKES_LINES = new Set(["watch", "parallel", "hyperfine", "tmux", "ssh"]);
/** The same with a word after the option -c. */
const LINE_AFTER_C = new Set(["bash", "sh", "dash", "ash", "zsh", "ksh", "su", "runuser", "flock"]);

/** What a - alone means, where it isn't the input. */
const DASH: Record<string, string> = {
  cd: "The folder you were in before.",
  su: "A fresh login: with the other user's settings and in their home folder.",
};

/** What a - means as the value of an option that wants a file. */
function dashAfter(c: Command, flag: string, arg = ""): string | undefined {
  const out = "Stands for the output: it goes to the terminal or into the pipe, not into a file.";
  const into = "Stands for the input: what comes through the pipe, or from the keyboard.";
  if (c.name === "tar" && (flag === "-f" || flag === "--file")) return ["-c", "--create"].some((o) => c.seen.has(o)) ? out : into;
  if (!/FILE|ARCHIVE|SCRIPT/.test(arg)) return undefined;
  return /^(-o|-O|--output|--output-document|--out|-out)$/.test(flag) ? out : into;
}

/** A command line in quotes that another shell runs. In double quotes, this shell comes first. */
function quotedLine(word: string): { text: string; note: string } | undefined {
  const m = /^'([^']+)'$/.exec(word) ?? /^"((?:[^"\\]|\\[\s\S])+)"$/.exec(word);
  // "$1", "$(ssh-agent)": the line itself comes from somewhere else.
  if (!m || /^"\$(\w+|[@*]|\{[^{}]*\}|\([^()]*\))"$/.test(word)) return undefined;
  const first = word[0] === '"' && /(^|[^\\])(\\\\)*(\$[\w({@*#?!]|`)/.test(m[1]);
  return {
    text: word[0] === "'" ? m[1] : m[1].replace(/\\(["\\$`])/g, "$1"),
    note: `A whole command line, for the shell.${first ? " In double quotes, this shell puts in the values after each $ before the command starts. Single quotes leave that to the other one." : ""}`,
  };
}

/** Built into Bash or too small for a page of their own. More, which the site itself doesn't use, are in explain-commands.ts. */
export const SMALL_COMMANDS: Record<string, string> = {
  true: "Does nothing, successfully.",
  false: "Does nothing, and reports failure.",
  ":": "Does nothing, successfully.",
  bash: "Starts Bash: runs a script, or a new shell.",
  sh: "Starts the system's basic shell (often not Bash): runs a script, or a new shell.",
  break: "Leaves the loop.",
  continue: "Goes straight to the next round of the loop.",
  return: "Leaves the function; the number is its exit status.",
  shift: "Drops the first argument, so that $2 becomes $1.",
  unset: "Removes a variable or function.",
  set: "Changes how the shell behaves, or replaces the arguments.",
  shopt: "Turns optional behaviour of Bash on (-s) or off (-u).",
  declare: "Declares a variable, for example an array (-a), a lookup table (-A) or a number (-i).",
  typeset: "The same as declare.",
  readonly: "Makes a variable that can't be changed any more.",
  local: "Makes a variable that only exists inside this function.",
  let: "Calculates with whole numbers.",
  eval: "Joins its arguments and runs them as a command. Dangerous with text from elsewhere.",
  readlink: "Prints where a symbolic link points.",
  getent: "Looks something up in the system's lists of users, groups or machines.",
  namei: "Follows a path step by step, to see where permission is missing.",
  zip: "Packs files into a .zip archive.",
  unzip: "Unpacks a .zip archive.",
  gunzip: "Unpacks a .gz file.",
  zcat: "Prints what is inside a .gz file.",
  zgrep: "Searches inside .gz files, like grep.",
  zless: "Shows a .gz file page by page, like less.",
  bg: "Lets a paused job go on in the background.",
  fg: "Brings a job back to the foreground.",
  disown: "Lets a background job go on when you close the terminal.",
  suspend: "Pauses this shell.",
  renice: "Changes the priority of a program that is running.",
  pushd: "Goes to a folder and remembers where you came from.",
  popd: "Goes back to the folder you were in before the last pushd.",
  dirs: "Shows the folders that pushd remembers.",
  unalias: "Removes an alias.",
  ulimit: "Shows or sets limits for the programs started here.",
  hash: "Shows where Bash remembers to have found commands.",
  tty: "Prints the name of this terminal.",
  printenv: "Prints environment variables.",
  bind: "Shows or changes what keys do at the prompt.",
  nproc: "Prints how many processors there are.",
  groupdel: "Deletes a group.",
  uname: "Prints which system this is.",
  hostname: "Prints the name of this machine.",
  arch: "Prints the type of processor.",
  tput: "Asks the terminal for colours, its size and more.",
  stty: "Shows or changes the settings of the terminal.",
  reset: "Repairs a terminal that shows strange characters.",
  logout: "Leaves a login shell.",
  egrep: "The same as grep -E.",
  fgrep: "The same as grep -F.",
  vim: "A text editor with modes, the bigger brother of vi. :q! leaves it without saving.",
  emacs: "A text editor. Ctrl+X and then Ctrl+C leaves it.",
  git: "Keeps the history of a project (version control).",
  gh: "Works with GitHub from the terminal.",
  docker: "Runs programs in containers.",
  kubectl: "Manages programs on a Kubernetes cluster.",
  make: "Runs the steps described in a Makefile.",
  python: "Runs a Python program.",
  python3: "Runs a Python program.",
  pip: "Installs Python packages.",
  node: "Runs a JavaScript program.",
  npm: "Installs JavaScript packages and runs the scripts of a project.",
  npx: "Runs a program from a JavaScript package.",
  perl: "Runs a Perl program.",
  java: "Runs a Java program.",
  gcc: "Compiles C programs.",
  psql: "Talks to a PostgreSQL database.",
  mysql: "Talks to a MySQL database.",
  sqlite3: "Works with an SQLite database.",
  openssl: "Works with certificates, keys and encryption.",
  gpg: "Encrypts and signs files.",
  "ssh-copy-id": "Puts your public key on another machine, so that you can log in with it.",
  "ssh-add": "Loads a private key, so that its passphrase is asked only once.",
  "ssh-agent": "Keeps your private keys in memory for a while.",
  service: "Starts, stops or asks about a service (older than systemctl).",
  dpkg: "Installs and lists .deb packages.",
  dnf: "Installs and updates packages on Fedora and Red Hat.",
  pacman: "Installs and updates packages on Arch Linux.",
  apk: "Installs and updates packages on Alpine Linux.",
  brew: "Installs and updates packages on macOS.",
  snap: "Installs and updates snap packages.",
  reboot: "Restarts the machine.",
  shutdown: "Turns the machine off or restarts it.",
  dmesg: "Prints the messages of the kernel.",
  htop: "Shows running programs, like top, with colours and a mouse.",
  tmux: "Keeps terminals open, also when the connection breaks.",
  screen: "Keeps terminals open, also when the connection breaks.",
  chsh: "Changes the shell you get when you log in.",
  chroot: "Runs a command with another folder as /.",
  logger: "Writes a message to the system's log.",
  iptables: "Shows or changes the rules of the firewall.",
  ufw: "Manages the firewall on Ubuntu.",
  ifconfig: "Shows the network connections (older than ip).",
  netstat: "Shows network connections (older than ss).",
  traceroute: "Shows the way to another machine.",
  nslookup: "Looks up the address of a name.",
  host: "Looks up the address of a name.",
  bats: "Runs tests written for Bash.",
  cal: "Prints a calendar.",
  factor: "Splits numbers into prime factors.",
  umount: "Detaches a disk or partition from its folder.",
  ".": "Runs a file in this same shell, like source.",
  lsattr: "Shows the special marks of files, such as i (can't be changed).",
  compgen: "Prints the completions that would fit, as Tab would offer them.",
  complete: "Tells Bash what Tab should offer behind a command.",
  pidof: "Prints the process IDs of a program.",
  scriptreplay: "Plays a recording made with script.",
  fallocate: "Reserves space on the disk for a file.",
  bunzip2: "Unpacks a .bz2 file.",
  bzcat: "Prints what is inside a .bz2 file.",
  unxz: "Unpacks a .xz file.",
  xzcat: "Prints what is inside a .xz file.",
  xzgrep: "Searches inside .xz files, like grep.",
  zstdcat: "Prints what is inside a .zst file.",
  unzstd: "Unpacks a .zst file.",
  unix2dos: "Changes the ends of the lines to those of Windows.",
  getconf: "Prints a limit or setting of the system.",
  crond: "The program that starts the jobs of cron.",
  yes: "Prints y (or its argument) over and over, to answer questions.",
};

const VARIABLES: Record<string, string> = {
  "?": "the exit status of the last command",
  "@": "all arguments, each as its own word",
  "*": "all arguments",
  "#": "the number of arguments",
  $: "the process ID of this shell",
  "!": "the process ID of the last command started in the background",
  "0": "the name the script was started with",
  "-": "the options set in this shell",
  _: "the last argument of the previous command",
  HOME: "your home folder",
  PATH: "the folders the shell looks for commands in",
  PWD: "the current folder",
  OLDPWD: "the previous folder",
  USER: "your user name",
  SHELL: "your login shell",
  RANDOM: "a random number from 0 to 32767",
  SECONDS: "how many seconds this shell has been running",
  IFS: "the characters that separate words",
  LINENO: "the current line number",
};

/** What the letter in ${name@Q} does. */
const CHANGED: Record<string, string> = {
  Q: ", with quotes around it, so that Bash can read it again", U: " in capitals", u: " with a capital first letter", L: " in small letters", E: ", with codes such as \\n turned into what they stand for",
  P: ", with the codes of a prompt such as \\w filled in", A: ", written as the command that would set it", a: ": only what kind of variable it is", K: ", with keys and values", k: ", with keys and values",
};

/** What a table says about a word from the line. A command may be called "constructor", like something that every object has. */
const lookUp = <T>(table: Record<string, T>, word: string): T | undefined => (Object.hasOwn(table, word) ? table[word] : undefined);

/** A prompt that was copied along: $, % (on a Mac), ada@web:~$ or [root@web ~]#. A # alone starts a comment. */
const PROMPT = /^(?:[$%]|(?:[\w.-]+@[\w.-]+:[^\n$#]{0,80}|\[[\w.-]+@[\w.-]+ [^\]\n]{1,80}\])[$#])[ \t]+(?=\S)/;

const isSpace = (c: string | undefined) => c === " " || c === "\t";
const isWordEnd = (c: string | undefined) => c === undefined || /[\s;&|<>()]/.test(c);

/** Names a value in a sentence without repeating a long one. */
const short = (s: string) => (s.length > 40 ? `${s.slice(0, 37)}…` : s);

function describeVariable(expression: string): string {
  let m = /^\$\{?([A-Za-z_]\w*|[0-9]+|[?@*#$!_-])\}?$/.exec(expression);
  if (m) {
    const name = m[1];
    const known = lookUp(VARIABLES, name);
    if (known) return known;
    if (/^\d+$/.test(name)) return `argument number ${name}`;
    return `the value of the variable ${name}`;
  }
  m = /^\$\{#([A-Za-z_]\w*)(\[[@*]\])?\}$/.exec(expression);
  if (m) return m[2] ? `how many elements the array ${m[1]} has` : `the length of ${m[1]}`;
  m = /^\$\{!([A-Za-z_]\w*)\[[@*]\]\}$/.exec(expression);
  if (m) return `all indexes (or keys) of the array ${m[1]}`;
  m = /^\$\{!(\d+)\}$/.exec(expression);
  if (m) return `the value of the variable whose name is in argument number ${m[1]}`;
  m = /^\$\{!([A-Za-z_]\w*)([*@]?)\}$/.exec(expression);
  if (m) return m[2] ? `the names of all variables that start with ${m[1]}` : `the value of the variable whose name is in ${m[1]}`;
  m = /^\$\{([A-Za-z_]\w*)\[([^\]]*)\]\}$/.exec(expression);
  if (m) return m[2] === "@" || m[2] === "*" ? `all elements of the array ${m[1]}` : `the element ${m[2]} of the array ${m[1]}`;
  m = /^\$\{([A-Za-z_]\w*|[0-9]+|[@*])(\[[^\]]*\])?(:?[-=?+]|%%?|##?|\/\/?|\^\^?|,,?|:)([\s\S]*)\}$/.exec(expression);
  if (m) {
    const [, name, index, op, rest] = m;
    const args = name === "@" || name === "*";
    const v = args ? "all arguments" : /^\d+$/.test(name) ? `argument number ${name}` : name;
    switch (op) {
      case ":-": case "-": return `the value of ${v}, or “${rest}” if it's ${op === "-" ? "not set" : "empty or not set"}`;
      case ":=": case "=": return `the value of ${v}; if it's ${op === "=" ? "not set" : "empty or not set"}, it's set to “${rest}” first`;
      case ":?": case "?": return `the value of ${v}; if it's ${op === "?" ? "not set" : "empty or not set"}, the script stops with the message “${rest}”`;
      case ":+": case "+": return `“${rest}” if ${v} has a value, otherwise nothing`;
      case "%": return `the value of ${v} without the shortest ending that matches ${rest}`;
      case "%%": return `the value of ${v} without the longest ending that matches ${rest}`;
      case "#": return `the value of ${v} without the shortest beginning that matches ${rest}`;
      case "##": return `the value of ${v} without the longest beginning that matches ${rest}`;
      case "/": case "//": {
        // The first / without a backslash divides them; # and % tie the pattern to one end.
        const cut = /^(?:\\[\s\S]|[^\\/])*/.exec(rest)![0].length;
        const end = op === "/" ? /^[#%]/.exec(rest)?.[0] : undefined;
        const from = rest.slice(end ? 1 : 0, cut).replace(/\\(.)/g, "$1");
        const to = rest.slice(cut + 1);
        const which = end === "#" ? `“${from}” at the start` : end === "%" ? `“${from}” at the end` : `${op === "//" ? "every" : "the first"} “${from}”`;
        return `the value of ${v} with ${which} ${to ? `replaced by “${to}”` : "removed"}`;
      }
      case "^^": return `the value of ${v} in capitals`;
      case "^": return `the value of ${v} with a capital first letter`;
      case ",,": return `the value of ${v} in small letters`;
      case ",": return `the value of ${v} with a small first letter`;
      case ":": {
        const [start, length] = rest.split(":").map((x) => x.trim());
        const items = args ? "arguments" : /^\[[@*]\]$/.test(index ?? "") ? "elements" : "characters";
        const many = (n: string) => `${n} ${n === "1" ? items.slice(0, -1) : items}`;
        const from = start || "0";
        const back = /^-\s*(\w+)$/.exec(from)?.[1];
        const where = back ? (length === undefined ? `the last ${many(back)}` : `starting ${many(back)} before the end`) : `from ${args ? `argument ${from}` : `position ${from}`} on`;
        const limit = length === undefined ? "" : length.startsWith("-") ? `, without the last ${many(length.slice(1).trim())}` : `, but only ${many(length)}`;
        return `part of ${v}: ${where}${limit}${args || back ? "" : " (counting from 0)"}`;
      }
    }
  }
  m = /^\$\{([A-Za-z_]\w*)\[(.*)\]\}$/.exec(expression);
  if (m) return `the element ${m[2]} of the array ${m[1]}`;
  m = /^\$\{([A-Za-z_]\w*|[0-9]+|[@*])(?:\[[^\]]*\])?@([QUuLEPAaKk])\}$/.exec(expression);
  if (m) return `the value of ${m[1]}${CHANGED[m[2]]}`;
  if (/^\$\{(\$|[A-Za-z_]\w*[\s.])/.test(expression)) return "an error, because no variable can have such a name. For the output of a command, write $(…)";
  return "a value (how it's changed on the way isn't in our reference)";
}

/** For the pattern of grep and the s/…/…/ of sed: the page that shows what it finds. Nothing for plain text, and for what the shell still changes. */
function patternUrl(c: Command, word: string): string | undefined {
  const quoted = /^'([^']*)'$/.exec(word)?.[1] ?? /^"([^"$`\\]*)"$/.exec(word)?.[1] ?? /^[\w.^$-]+$/.exec(word)?.[0];
  if (quoted === undefined || quoted.startsWith("$")) return undefined;
  const has = (...flags: string[]) => flags.some((f) => c.seen.has(f));
  const ignoreCase = has("-i", "--ignore-case");
  if (["grep", "egrep", "zgrep"].includes(c.name)) {
    if (has("-F", "-P", "-e", "-f", "--fixed-strings", "--perl-regexp", "--regexp", "--file") || !/[\\^$.*[+?|({]/.test(quoted)) return undefined;
    return regexUrl({ re: quoted, basic: c.name !== "egrep" && !has("-E", "--extended-regexp"), ignoreCase });
  }
  if (c.name !== "sed" || has("-e", "-f", "--expression", "--file")) return undefined;
  const m = /^s([/|#,:@])((?:\\.|(?!\1)[^\\])+)\1((?:\\.|(?!\1)[^\\])*)\1[gpIi0-9]*$/.exec(quoted);
  if (!m || (m[1] !== "/" && quoted.includes(`\\${m[1]}`))) return undefined;
  const [re, replacement] = [m[2], m[3]].map((part) => part.replaceAll("\\/", "/"));
  return regexUrl({ re, basic: !has("-E", "-r", "--regexp-extended"), ignoreCase: /[Ii]/.test(quoted.slice(quoted.lastIndexOf(m[1]))), replacement });
}

const IN_CONTAINER = "the program in the container";

/** ps aux: letters without a dash. */
function describePs(letters: string): string {
  const has = (l: string) => letters.includes(l);
  const which = has("a") && has("x") ? "Every process on the system (a and x)" : has("a") ? "The processes of all users that belong to a terminal (a)" : has("x") ? "All your processes, also those without a terminal (x)" : "";
  const details: Record<string, string> = {
    u: "with its user (u)", j: "with the numbers of its parent and its group (j)", l: "with its parent and priority (l)", f: "drawn as a tree (f)", e: "with its variables (e)",
    w: has("w") && /w.*w/.test(letters) ? "with the whole command line (ww)" : "with more of the command line (w)", h: "without the headings (h)", r: "only if it's running right now (r)", c: "with only the name of the program (c)",
  };
  const list = Object.keys(details).filter(has).map((l) => details[l]);
  return `${capital([which, ...list].filter(Boolean).join(", "))}. An old spelling without a dash.`;
}

interface Command {
  name: string;
  /** The name in the line, if that is another one: gsed for sed. */
  shown: string;
  info?: CommandInfo;
  /** Words so far that aren't options. */
  positional: number;
  /** An option that still needs its argument. */
  pending?: OptionInfo & { flag: string };
  noMoreOptions: boolean;
  /** Started by its path, like ./backup.sh. */
  script?: boolean;
  /** Options seen, e.g. "-e". */
  seen: Set<string>;
  /** Words before the command that this one runs; undefined: it runs none. */
  runsAfter?: number;
  /** For tools such as git and docker: what is known about the words so far, the last one last. */
  tools: Tool[];
  /** The word that says what to do: commit in git commit. */
  sub?: string;
  /** How many words that aren't options came before the arguments of the last tool. */
  toolAt: number;
  /** The find that runs this command, until \\; or +. */
  outer?: Command;
  /** An option that we don't know: the next word may be its value. */
  unsure?: string;
  /** docker run --entrypoint: the program that gets the words after the image. */
  entry?: string;
}

class Reader {
  private i = 0;
  private src: string;
  private data: CommandData;
  private parts: ExplainedPart[] = [];
  private command?: Command;
  /** Here-documents whose text starts on the next line. */
  private heredocs: Array<{ end: string; tabs: boolean; raw: boolean }> = [];
  /** Functions and aliases that the text itself defines. */
  private own: Map<string, "function" | "alias">;
  /** Open `case` statements; true: a pattern comes next. */
  private cases: boolean[] = [];

  constructor(src: string, data: CommandData, own = new Map<string, "function" | "alias">()) {
    this.src = src;
    this.data = data;
    this.own = own;
    for (const m of src.matchAll(/(?:^|[;&|({\n]|\s)(?:function\s+)?([A-Za-z_][\w.:-]*)\s*\(\s*\)/g)) own.set(m[1], "function");
    for (const m of src.matchAll(/\balias\s+([\w.-]+)=/g)) own.set(m[1], "alias");
  }

  read(): ExplainedPart[] {
    while (this.i < this.src.length) this.next();
    return this.parts;
  }

  private page(slug: string): string | undefined {
    const url = `/syntax/${slug}/`;
    return this.data.pages.includes(url) ? url : undefined;
  }

  private push(length: number, note?: string, url?: string, inside?: ExplainedPart[]): void {
    this.parts.push({ text: this.src.slice(this.i, this.i + length), note, url, inside });
    this.i += length;
  }

  private nested(text: string, at: number): ExplainedPart[] {
    const parts = new Reader(text, this.data, this.own).read();
    if (parts.length > 0) parts[0].at = at;
    return parts;
  }

  /** The end of the word that starts at `from`. */
  private wordEnd(from: number): number {
    const s = this.src;
    let i = from;
    while (i < s.length) {
      const c = s[i];
      if (c === "\\") i += 2;
      else if (c === "'") i = this.after("'", i + 1);
      else if (c === "$" && s[i + 1] === "'") {
        i += 2;
        while (i < s.length && s[i] !== "'") i += s[i] === "\\" ? 2 : 1;
        i++;
      } else if (c === '"') i = this.quoteEnd(i);
      else if (c === "`") i = this.after("`", i + 1);
      else if (c === "$" && (s[i + 1] === "(" || s[i + 1] === "{")) i = this.groupEnd(i + 1);
      else if ((c === "<" || c === ">") && s[i + 1] === "(" && i === from) i = this.groupEnd(i + 1);
      else if (c === "(" && /^[A-Za-z_]\w*(\[[^\]]*\])?\+?=$/.test(s.slice(from, i))) i = this.groupEnd(i);
      else if (c === "(" && i > from && /[?*+@!]/.test(s[i - 1])) i = this.groupEnd(i); // extglob
      else if (isWordEnd(c)) break;
      else i++;
    }
    return Math.min(i, s.length);
  }

  private after(ch: string, from: number): number {
    const i = this.src.indexOf(ch, from);
    return i < 0 ? this.src.length : i + 1;
  }

  private quoteEnd(open: number): number {
    const s = this.src;
    let i = open + 1;
    while (i < s.length && s[i] !== '"') {
      if (s[i] === "\\") i += 2;
      else if (s[i] === "$" && (s[i + 1] === "(" || s[i + 1] === "{")) i = this.groupEnd(i + 1);
      else i++;
    }
    return Math.min(i + 1, s.length);
  }

  /** The end of the ( ) or { } that opens at `open`, with quotes and nesting. */
  private groupEnd(open: number): number {
    const s = this.src;
    const start = s[open];
    const close = start === "(" ? ")" : "}";
    const commands = start === "(" && s[open + 1] !== "("; // not a calculation
    const docs: string[] = [];
    /** Open case statements, by the depth they started at: there, a ) ends a pattern. */
    const cases: number[] = [];
    let depth = 0;
    let i = open;
    while (i < s.length) {
      const c = s[i];
      if (c === "\\") { i += 2; continue; }
      // Comments and here-documents may contain quotes and parentheses that count for nothing.
      if (commands && c === "#" && /\s/.test(s[i - 1])) {
        while (i < s.length && s[i] !== "\n") i++;
        continue;
      }
      if (s.startsWith("<<<", i)) { i += 3; continue; }
      const doc = commands && c === "<" ? /^<<-?[ \t]*(\\?[\w.-]+|'[^'\n]+'|"[^"\n]+")/.exec(s.slice(i, i + 200)) : null;
      if (doc) {
        docs.push(doc[1].replace(/^\\|['"]/g, ""));
        i += doc[0].length;
        continue;
      }
      if (c === "\n" && docs.length > 0) {
        for (const end of docs.splice(0)) {
          const rest = s.slice(i);
          const at = rest.split("\n").slice(1).findIndex((l) => l.replace(/^\t+/, "") === end);
          if (at >= 0) i += rest.split("\n").slice(0, at + 2).join("\n").length;
        }
        if (s[i] === "\n") i++;
        continue;
      }
      if (c === "'" ) { i = this.after("'", i + 1); continue; }
      if (c === '"') { i = this.quoteEnd(i); continue; }
      if (commands && /[ce]/.test(c) && isWordEnd(s[i - 1])) {
        if (cases.length > 0 && /^esac(?!\w)/.test(s.slice(i, i + 5))) cases.pop();
        else if (/^case[ \t]+[^\n]+?[ \t\n]in\s/.test(s.slice(i, i + 300)) && /(^|[;&|({\n!]|\b(do|then|else|elif|if|while|until))\s*$/.test(s.slice(Math.max(open + 1, i - 20), i))) cases.push(depth);
      }
      if (c === close && depth === cases.at(-1)) { i++; continue; }
      if (c === start) depth++;
      if (c === close && --depth === 0) return i + 1;
      i++;
    }
    return s.length;
  }

  private next(): void {
    const s = this.src;
    const c = s[this.i];
    if (isSpace(c)) {
      let n = 1;
      while (isSpace(s[this.i + n])) n++;
      return this.push(n);
    }
    if (c === "\\" && s[this.i + 1] === "\n") return this.push(2, "The command goes on on the next line.");
    if (c === "\n") return this.newline();
    const prompt = !this.command && (this.i === 0 || s[this.i - 1] === "\n") ? PROMPT.exec(s.slice(this.i, this.i + 200)) : null;
    if (prompt) return this.push(prompt[0].length, "The prompt. The terminal shows it; it isn't part of the command, so leave it out.");
    if (c === "#" && (this.i === 0 || isWordEnd(s[this.i - 1]))) {
      const end = s.indexOf("\n", this.i);
      const text = s.slice(this.i, end < 0 ? s.length : end);
      return this.push(text.length, text.startsWith("#!") ? "Says which program runs this script." : "A comment: Bash ignores it.", this.page(text.startsWith("#!") ? "shebang" : "comments"));
    }
    if (this.cases[this.cases.length - 1] && !this.command) {
      if (/^esac\b/.test(s.slice(this.i))) {
        this.cases.pop();
        return this.push(4, ...this.keyword("esac"));
      }
      return this.casePattern();
    }
    if (this.redirection()) return;
    if (this.operator()) return;
    this.word();
  }

  private keyword(word: string): [string, string | undefined] {
    const [note, slug] = KEYWORDS[word];
    return [note, this.page(slug)];
  }

  private newline(): void {
    this.push(1);
    this.command = undefined;
    const docs = this.heredocs;
    this.heredocs = [];
    for (const doc of docs) {
      const lines = this.src.slice(this.i).split("\n");
      const at = lines.findIndex((l) => (doc.tabs ? l.replace(/^\t+/, "") : l) === doc.end);
      const body = at < 0 ? lines : lines.slice(0, at);
      if (body.length > 0) {
        this.push(Math.min(body.join("\n").length + (at < 0 ? 0 : 1), this.src.length - this.i), `The text itself${doc.raw ? ", taken literally" : "; $variables and $(commands) in it are filled in"}.`, this.page("here-document"));
      }
      if (at >= 0) this.push(lines[at].length, "The end of the text.", this.page("here-document"));
    }
  }

  private casePattern(): void {
    const m = /^\(?((?:\\[\s\S]|'[^']*'|"[^"]*"|[^)\\'"])*)\)/.exec(this.src.slice(this.i));
    if (!m) return this.word();
    const pattern = m[1].trim();
    this.cases[this.cases.length - 1] = false;
    this.push(m[0].length, pattern === "*" ? "In every other case:" : `When it matches ${pattern.replaceAll("\\\n", " ").split("|").map((p) => p.trim()).join(" or ")}:`, this.page("case"));
  }

  /** > file, 2>&1, < file, <<EOF and so on. */
  private redirection(): boolean {
    const rest = this.src.slice(this.i);
    const m = /^(\d*|\{[A-Za-z_]\w*\}(?=[<>]))(&>>|&>|<<<|<<-|<<|<>|>>|>\||>&|<&|>|<)/.exec(rest);
    if (!m || /^[<>]\(/.test(rest) || (m[1] && !isWordEnd(this.src[this.i - 1]) && this.i > 0)) return false;
    const [op, fd, kind] = m;
    let at = this.i + op.length;
    while (isSpace(this.src[at])) at++;
    const end = this.wordEnd(at);
    const target = this.src.slice(at, end);
    const length = end - this.i;
    const from = fd === "2" ? "error messages" : fd === "" || fd === "1" ? "the output" : `file descriptor ${fd}`;
    const errors = fd === "2";
    if (fd.startsWith("{")) {
      const name = fd.slice(1, -1);
      this.push(length, target === "-" ? `Closes the file whose number is in the variable ${name}.` : `Opens ${target ? short(target) : "a file"} for ${kind === "<" ? "reading" : kind === "<>" ? "reading and writing" : "writing"} and puts the number that Bash gives it into the variable ${name}.${kind === ">" ? " What was in the file is replaced." : ""}`, this.page(kind.startsWith("<") ? "redirect-input" : "redirect-output"));
      return true;
    }
    if (kind === "<<" || kind === "<<-") {
      const word = target.replace(/^\\/, "").replace(/^(["'])(.*)\1$/, "$2");
      const raw = word !== target;
      this.heredocs.push({ end: word, tabs: kind === "<<-", raw });
      this.push(length, `A here-document: the lines below, up to a line with only ${word}, are the command's input.${kind === "<<-" ? " Tabs at the start of lines are removed." : ""}`, this.page("here-document"));
      return true;
    }
    if (kind === "<<<" || /^[<>]\(/.test(target)) {
      if (kind === "<<<") this.push(op.length, "A here-string: gives the text after it to the command as its input.", this.page("here-string"));
      else this.push(op.length, kind === "<" ? "Reads the input from what follows." : `Sends ${from} to what follows.`, this.page(kind === "<" ? "redirect-input" : "redirect-output"));
      if (at > this.i) this.push(at - this.i);
      // Explained here, because it isn't an argument of the command.
      if (target) this.push(target.length, this.describeWord(target, false) || `The text ${short(target)}.`, undefined, this.substitutions(target));
      return true;
    }
    const outPage = this.page(errors || kind.startsWith("&") ? "redirect-errors" : "redirect-output");
    if (kind === "<&") {
      const input = fd === "" || fd === "0";
      const of = /^\d+$/.test(target) ? (target === "0" ? "the input" : `file descriptor ${target}`) : `the open file whose number is in ${target.replace(/"/g, "")}`;
      this.push(length, target === "-" ? `Closes ${input ? "the input" : `file descriptor ${fd}`}.` : input ? `Reads the input from ${of}.` : `Makes file descriptor ${fd} a second name for ${of}.`, this.page("redirect-input"));
      return true;
    }
    if (kind === ">&") {
      if (/^\d$/.test(target)) {
        const to = target === "1" ? "the same place as the output" : target === "2" ? "where the error messages go" : `file descriptor ${target}`;
        this.push(length, `Sends ${from} to ${to}.`, this.page("redirect-errors"));
      } else if (/^"?\$\{?\w+\}?"?$/.test(target)) this.push(length, `Sends ${from} to the open file whose number is in ${target.replace(/"/g, "")}.`, this.page("redirect-output"));
      else if (target === "-") this.push(length, `Closes ${fd ? from : "the output"}.`);
      else this.push(length, `Writes the output and the error messages to ${target}.`, outPage);
      return true;
    }
    if (kind === "<" || kind === "<>") {
      const file = target ? short(target) : "a file";
      const own = fd !== "" && fd !== "0"; // read -u 3 or <&3 reads from it
      this.push(length, kind === "<" && !own ? `Reads the input from ${file} instead of the keyboard.` : `Opens ${file} for reading${kind === "<>" ? " and writing" : ""}${own ? ` as file descriptor ${fd}` : ", as the input"}.`, this.page("redirect-input"));
      return true;
    }
    const what = kind.startsWith("&") ? "the output and the error messages" : from;
    if (target === "/dev/null") this.push(length, `Throws ${what} away.`, this.page("dev-null") ?? outPage);
    else if (kind.endsWith(">>")) this.push(length, `Adds ${what} to the end of ${short(target) || "a file"}.`, outPage);
    else this.push(length, `Writes ${what} to ${short(target) || "a file"}. What was in the file is replaced.`, outPage);
    return true;
  }

  private operator(): boolean {
    const rest = this.src.slice(this.i);
    if (/^\(\(/.test(rest) && !this.command) {
      const end = this.groupEnd(this.i);
      this.push(end - this.i, "A calculation with whole numbers. It counts as true when the result isn't 0.", this.page("arithmetic"));
      this.command = { name: "((", shown: "((", positional: 0, noMoreOptions: true, seen: new Set(), tools: [], toolAt: 0 };
      return true;
    }
    const m = /^(;;&|;;|;&|&&|\|\||\|&|\||&|;|\(|\))/.exec(rest);
    if (!m) return false;
    const op = m[1];
    const notes: Record<string, [string, string]> = {
      ";;": ["The end of this case.", "case"],
      ";&": ["Goes on with the commands of the next case.", "case"],
      ";;&": ["Goes on looking for other cases that match.", "case"],
      "&&": ["And: runs the next command only if this one succeeded.", "and-or"],
      "||": ["Or: runs the next command only if this one failed.", "and-or"],
      "|": ["A pipe: the output of the command on the left becomes the input of the one on the right.", "pipe"],
      "|&": ["A pipe that also passes on the error messages.", "pipe"],
      "&": ["Runs the command before it in the background: the shell doesn't wait for it.", "background"],
      ";": ["The end of this command; the next one runs after it, whatever happened.", "semicolon"],
      "(": ["Starts a subshell: the commands up to ) run in a separate copy of the shell.", "subshell"],
      ")": ["The end of the subshell.", "subshell"],
    };
    if (op.startsWith(";;") || op === ";&") this.cases[this.cases.length - 1] = true;
    this.command = undefined;
    this.push(op.length, notes[op][0], this.page(notes[op][1]));
    return true;
  }

  private word(): void {
    const end = Math.max(this.wordEnd(this.i), this.i + 1);
    const word = this.src.slice(this.i, end);
    if (!this.command) return this.commandWord(word);
    this.argument(word);
  }

  private commandWord(word: string): void {
    const rest = this.src.slice(this.i);
    if (word === "[[" || word === "[") return this.test(word);
    if (/^[<>]\(/.test(word)) return this.push(word.length, this.describeWord(word), this.page("process-substitution"), this.substitutions(word));
    if (word === "for" || word === "select") return this.forLoop();
    if (word === "case") return this.caseStart();
    if (word === "function") {
      const m = /^function\s+([^\s({]+)\s*(\(\s*\))?/.exec(rest);
      if (m) return this.push(m[0].length, `Defines a function: from now on, ${m[1]} runs the commands in the braces.`, this.page("functions"));
    }
    const fn = /^([A-Za-z_][\w.:-]*)\s*\(\s*\)/.exec(rest);
    if (fn) return this.push(fn[0].length, `Defines a function: from now on, ${fn[1]} runs the commands in the braces.`, this.page("functions"));
    if (Object.hasOwn(KEYWORDS, word)) return this.push(word.length, ...this.keyword(word));
    const assignment = /^([A-Za-z_]\w*)(\[[^\]]*\])?(\+?=)([\s\S]*)$/.exec(word);
    if (assignment) return this.assignment(word, assignment);
    this.startCommand(word);
  }

  private assignment(word: string, [, name, index, op, value]: RegExpExecArray): void {
    // "NAME=value command" sets it for that command only.
    let at = this.i + word.length;
    for (;;) {
      while (isSpace(this.src[at])) at++;
      if (!/^[A-Za-z_]\w*(\[[^\]]*\])?\+?=/.test(this.src.slice(at, at + 200))) break;
      at = this.wordEnd(at);
    }
    const forOne = isSpace(this.src[this.i + word.length]) && !isWordEnd(this.src[at]) && this.src[at] !== "#";
    const target = index ? `the element ${index.slice(1, -1)} of ${name}` : `the variable ${name}`;
    let note: string;
    if (value.startsWith("(")) note = op === "+=" ? `Adds elements to the array ${name}.` : `Makes ${name} an array (a list) with these elements.`;
    else if (op === "+=") note = `Adds to the end of ${target}.`;
    else note = value === "" ? `Makes ${target} empty` : `Sets ${target}${forOne ? " for the next command only" : ""}`;
    if (!note.endsWith(".")) note += value && !/[$`]/.test(value) ? ` to ${short(value)}.` : ".";
    const first = /\$\(\(?|`/.exec(value)?.[0];
    if (first) note += first === "$((" ? " The value is the result of the calculation." : " The value is what the command inside prints.";
    this.push(word.length, note, this.page(value.startsWith("(") ? "arrays" : "variables"), this.substitutions(value));
  }

  private startCommand(word: string): void {
    const at = this.parts.length;
    this.explainCommandName(word);
    this.parts[at].command = this.command!.name;
  }

  private fresh(name: string, shown = name): Command {
    return { name, shown, info: lookUp(this.data.commands, name), positional: 0, noMoreOptions: false, seen: new Set(), runsAfter: lookUp(WRAPPERS, name), tools: Object.hasOwn(TOOLS, name) ? [TOOLS[name]] : [], toolAt: 0 };
  }

  private explainCommandName(word: string): void {
    const plain = word.replace(/^\\/, "").replace(/^(['"])(.*)\1$/, "$2");
    const shown = plain.replace(/^.*\/(?=[^/]+$)/, "");
    // A function of your own with that name comes first.
    const same = !this.own.has(shown) && Object.hasOwn(SAME_AS, shown) ? SAME_AS[shown] : undefined;
    const name = same?.[1] ?? shown;
    this.command = this.fresh(name, shown);
    const { info } = this.command;
    if (/[$`]/.test(word)) return this.push(word.length, `Runs the command that ${this.describeExpansions(word)} names.`, undefined, this.substitutions(word));
    this.command.script = plain.includes("/") && !/^\/(usr\/)?(local\/)?s?bin\//.test(plain);
    if (this.command.script) return this.push(word.length, `Runs the program or script ${plain}.`, this.page("shebang"));
    if (this.own.has(name)) return this.push(word.length, `Runs the ${this.own.get(name)} ${name}, which is defined here.`, this.page(this.own.get(name) === "function" ? "functions" : ""));
    if (/^!(!|-?\d+$|[\w./-]+$)/.test(word)) return this.push(word.length, word === "!!" ? "Runs the previous command again." : `Runs the last command from the history that starts with ${word.slice(1)} again.`);
    const see = [shown, name].filter((n) => Object.hasOwn(SEE, n)).map((n) => SEE[n])[0];
    if (same) return this.push(word.length, same[0], info?.url ?? see);
    if (info) return this.push(word.length, info.text, info.url);
    for (const list of [SMALL_COMMANDS, OTHER_COMMANDS]) if (Object.hasOwn(list, name)) return this.push(word.length, list[name], see);
    // /usr/local/bin/backup.sh: a place for system commands, but not one that we know.
    if (plain.includes("/")) {
      this.command.script = true;
      return this.push(word.length, `Runs the program or script ${plain}.`, this.page("shebang"));
    }
    this.push(word.length, `A command that isn't in our reference. Try man ${name}, ${name} --help or help ${name}.`);
  }

  private argument(word: string): void {
    const c = this.command!;
    const outer = /^(find|parallel|tmux)$/.test(c.name) && c.runsAfter !== undefined ? c : c.outer;
    const many = word === "+" && this.parts.filter((p) => p.note).at(-1)?.text === "{}";
    const semicolon = /^(\\;|';'|";")$/.test(word);
    const tmux = [c, outer].find((x) => x?.name === "tmux");
    if (tmux && semicolon) {
      this.command = { ...tmux, tools: tmux.tools.slice(0, 1), sub: undefined, unsure: undefined, positional: 0, toolAt: 0, runsAfter: undefined };
      return this.push(word.length, "The end of this command of tmux; another one follows.");
    }
    if (outer?.name === "parallel" && /^:::[:+]{0,2}$/.test(word)) {
      outer.runsAfter = undefined;
      outer.seen.add(word);
      this.command = outer; // what follows is for parallel again
      return this.push(word.length, word.startsWith("::::") ? "Files follow. Each line in them is a value for the command." : "The values for the command follow. It runs once for each.");
    }
    if (outer?.name === "find" && (many || semicolon)) {
      outer.runsAfter = undefined;
      this.command = outer; // what follows is for find again
      return this.push(word.length, many ? "The end of the command that find runs: each time with as many of the found names as possible." : `The end of the command that find runs (the ${word[0] === "\\" ? "backslash keeps" : "quotes keep"} it from the shell).`);
    }
    if (c.pending) {
      const { flag, arg, text } = c.pending;
      const line = (flag === "-c" || flag === "--command") && LINE_AFTER_C.has(c.name) ? quotedLine(word) : undefined;
      if (line) {
        c.pending = undefined;
        return this.push(word.length, line.note, undefined, this.nested(line.text, 1));
      }
      const stands = word === "-" ? dashAfter(c, flag, arg) : undefined;
      if (stands) {
        c.pending = undefined;
        return this.push(word.length, `${arg} for ${flag}: ${lower(stands)}`);
      }
      if (flag === "--entrypoint") c.entry = word.replace(/["']/g, "") || undefined;
      const second = /^(\S+) (\S+)$/.exec(arg ?? "");
      c.pending = second ? { ...c.pending, arg: second[2] } : undefined;
      if (second) return this.push(word.length, `${second[1]} for ${flag}: ${this.value(word, lower(text))}`, undefined, this.substitutions(word));
      return this.push(word.length, `${arg ?? "Value"} for ${flag}: ${this.value(word, lower(text))}`, undefined, this.substitutions(word));
    }
    if (c.name === "((") return this.push(word.length);
    // docker run IMAGE -v: from here on, everything is for the program in the container.
    if (/^(docker|podman|docker-compose)$/.test(c.name) && c.tools.length > 1 && c.runsAfter !== undefined && c.positional >= c.runsAfter && (c.entry || /^-./.test(word))) {
      const inside = c.entry && this.fresh(c.entry.replace(/^.*\//, ""));
      this.command = inside || { ...this.fresh(IN_CONTAINER), script: true };
      return this.argument(word);
    }
    if (c.name === "find") {
      const sign: Record<string, string> = {
        "!": "Not: turns the next test round.", "\\!": "Not: turns the next test round. The backslash keeps it from the shell.",
        "\\(": "Tests that belong together start here. The backslash keeps the parenthesis from the shell.", "\\)": "The end of the tests that belong together.",
      };
      if (Object.hasOwn(sign, word)) return this.push(word.length, sign[word]);
    }
    if (word === "{}") {
      c.positional++;
      return this.push(word.length, c.outer?.name === "parallel" ? "Stands for the value." : "Stands for what was found.");
    }
    if (word === "--" && !c.noMoreOptions) {
      // qpdf --pages a.pdf 1-3 -- b.pdf: there, options may still follow.
      const own = this.options(c).find((o) => o.flags.includes("--"));
      if (own) return this.push(word.length, own.text);
      c.noMoreOptions = true;
      return this.push(word.length, c.name === "git" ? "Files follow: names of files, even if a branch is called the same." : "The end of the options: what follows isn't an option, even if it starts with a dash.");
    }
    // '-gps*=': an option in quotes is one all the same.
    const inQuotes = c.noMoreOptions ? undefined : /^(['"])(-[^'"\s]+)\1$/.exec(word)?.[2];
    if (inQuotes && this.options(c).some((o) => o.flags.includes(inQuotes))) return this.option(inQuotes, word);
    // chmod -x file: permissions to take away, not an option.
    const permissions = c.name === "chmod" && c.positional === 0 && /^-[rwxXst]+$/.test(word);
    if (/^-./.test(word) && !c.noMoreOptions && !permissions && !/^-\d+$/.test(word)) return this.option(word);
    if (/^-\d+$/.test(word) && !c.noMoreOptions) {
      if (c.name === "head" || c.name === "tail") return this.push(word.length, `Short for -n ${word.slice(1)}: the number of lines.`);
      if (c.name === "nice") return this.push(word.length, "How nice the command should be: higher lets others go first.");
      if (c.name === "kill" && c.seen.size === 0) {
        c.seen.add(word);
        return this.push(word.length, `The signal to send, by number${word === "-9" ? ": 9 is KILL, which can't be refused" : ""}.`);
      }
      if (c.name === "kill") return this.push(word.length, word === "-1" ? "Every process that you may signal." : `The whole group of processes with the number ${word.slice(1)}.`);
      // A number below zero, not an option.
      if (!/^(printf|seq|expr|test|exit|return|echo|let|renice|set)$/.test(c.name) && !c.script && !this.own.has(c.name)) return this.option(word);
    }
    if (/^\+/.test(word) && c.info?.options.some((o) => o.flags.some((f) => f.startsWith("+")))) return this.option(word);
    const goTo = /^\+(\d*)(\/?)(.*)$/.exec(word);
    if (goTo && !c.noMoreOptions) {
      if (/^(vim?|view|nvim|nano|less|more|emacs)$/.test(c.name)) return this.push(word.length, goTo[2] ? `Goes to the first place with ${short(goTo[3])}.` : goTo[3] ? "A command for after opening the file." : goTo[1] ? `Goes to line ${goTo[1]}.` : "Goes to the last line.");
      if (c.name === "tail" && goTo[1]) return this.push(word.length, `An old spelling of -n ${word}: everything from line ${goTo[1]} on. Some systems take it for the name of a file.`);
    }
    // "tar czf": the first word is a bundle of options without a dash.
    if (c.name === "tar" && c.positional === 0 && c.seen.size === 0 && /^[A-Za-z]+$/.test(word)) return this.option(`-${word}`, word);
    if (c.name === "ps" && /^[auxefjlwhrc]+$/.test(word)) {
      c.positional++;
      return this.push(word.length, describePs(word));
    }
    if (c.runsAfter !== undefined && c.positional >= c.runsAfter && !this.isRunning(c)) {
      const line = TAKES_LINES.has(c.name) && /\s/.test(word) ? quotedLine(word) : undefined;
      if (line) {
        c.positional++;
        return this.push(word.length, line.note, undefined, this.nested(line.text, 1));
      }
      if (c.name === "screen" && word.startsWith("/dev/")) {
        c.runsAfter = undefined;
        c.positional++;
        c.seen.add("/dev");
        return this.push(word.length, "The device to talk to, for example a small computer on a USB cable.");
      }
      if (/^(env|sudo)$/.test(c.name) && /^[A-Za-z_]\w*=/.test(word)) return this.push(word.length, "Sets this variable for the command that follows.");
      if (c.name === "time" && (["{", "for", "select", "case", "[["].includes(word) || Object.hasOwn(KEYWORDS, word) || /^[A-Za-z_]\w*=/.test(word))) {
        this.command = undefined;
        return this.commandWord(word);
      }
      this.startCommand(word); // sudo, xargs, timeout 5 …
      this.command!.outer = outer;
      return;
    }
    // grep -r FOLDER -e PATTERN: also when the option comes after the word.
    if (c.positional === 0 && /^(e?grep|zgrep|sed)$/.test(c.name) && this.follows(/^(-[A-Za-z]*[ef]$|--(regexp|file|expression)(=|$))/)) c.seen.add("-e");
    const dd = c.name === "dd" && /^(\w+)=/.exec(word)?.[1];
    if (dd && Object.hasOwn(DD, dd)) return this.push(word.length, DD[dd]);
    if (c.name === "date" && /^["']?\+/.test(word)) return this.push(word.length, "How to print the date: % and a letter stand for a part of it, such as %Y for the year.", undefined, this.substitutions(word));
    // git commit, docker run: the first word says what to do.
    const subs = c.positional === c.toolAt ? c.tools.at(-1)?.subs : undefined;
    const flag = c.unsure;
    c.unsure = undefined;
    // cp -Z a b: the last word is no value, there must be something to work on.
    if (flag && !(subs && Object.hasOwn(subs, word)) && (!this.isLast(word) || c.name === "find" || !lookUp(ROLES, c.name))) {
      const role = c.name === "find" || subs || !lookUp(ROLES, c.name) ? "" : this.role(c, word);
      if (role) c.positional++;
      return this.push(word.length, this.value(word, `Perhaps the value of ${flag}, which we don't know.${role && !role.startsWith("The text ") ? ` Otherwise: ${lower(role).replace(/^A /, "a ")}` : ""}`), undefined, this.substitutions(word));
    }
    if (subs && Object.hasOwn(subs, word)) {
      const sub = subs[word];
      const tool = typeof sub === "string" ? { text: sub } : sub;
      c.tools.push(tool);
      c.sub ??= tool.as ?? word;
      c.toolAt = ++c.positional;
      if (tool.runsAfter !== undefined) c.runsAfter = c.positional + tool.runsAfter;
      return this.push(word.length, tool.text ?? "What to do.");
    }
    // ip … dev eth0: a word that works like an option.
    const key = [...c.tools].reverse().flatMap((t) => optionList(t.words)).find((o) => o.flags.includes(word));
    if (key) {
      c.positional++;
      if (key.arg) c.pending = { ...key, flag: word };
      return this.push(word.length, key.text);
    }
    if (c.positional === 0 && (c.name === "trap" || c.name === "eval")) {
      const special: Record<string, string> = { "''": "Nothing: the signals that follow are ignored.", '""': "Nothing: the signals that follow are ignored.", "-": "Back to what normally happens with these signals." };
      const line = quotedLine(word);
      if (line || (c.name === "trap" && Object.hasOwn(special, word))) {
        c.positional++;
        return this.push(word.length, line?.note ?? special[word], undefined, line && this.nested(line.text, 1));
      }
    }
    const role = this.role(c, word);
    const url = c.positional === 0 ? patternUrl(c, word) : undefined;
    c.positional++;
    this.push(word.length, role, url, this.substitutions(word));
  }

  /** Is this word the last one of its command? */
  private isLast(word: string): boolean {
    return /^([ \t]*($|[\n;&|<>)])|[ \t]+(#|\d+[<>]|\\;|';'|";"))/.test(this.src.slice(this.i + word.length));
  }

  /** Does the command have this option further on? */
  private follows(option: RegExp): boolean {
    let at = this.i;
    for (;;) {
      while (isSpace(this.src[at])) at++;
      const end = this.wordEnd(at);
      const word = this.src.slice(at, end);
      if (end === at || /^(--|\\;|';'|";"|\+)$/.test(word)) return false; // the last three end find -exec
      if (option.test(word)) return true;
      at = end;
    }
  }

  private role(c: Command, word: string): string {
    const roles = lookUp(ROLES, c.name);
    let role: string | undefined;
    const isLast = this.isLast(word);
    if (roles) {
      let index = c.positional;
      if (/^ch(mod|own|grp)$/.test(c.name) && c.seen.has("--reference")) index += 1;
      // grep -e PATTERN and -f FILE: every other word is a file. Same for sed and awk -f.
      if (["grep", "sed", "awk"].includes(c.name) && (c.seen.has("-e") || c.seen.has("-f"))) index += 1;
      // cp -t FOLDER: the folder came first. (For rsync, -t means something else.)
      const toFolder = c.name !== "rsync" && (c.seen.has("-t") || c.seen.has("--target-directory"));
      role = roles.args?.[index] ?? (roles.last && isLast && c.positional > 0 && !toFolder ? roles.last : roles.rest);
    }
    if (/^(gzip|bzip2|xz|zstd)$/.test(c.name) && ["-d", "--decompress", "--uncompress", "-t", "--test", "-l", "--list"].some((o) => c.seen.has(o))) role = "The compressed file.";
    if (c.name === "nc" && c.seen.has("-l")) role = /^\d+$/.test(word) ? "The port to listen on." : "The address to listen on.";
    if (c.name === "man" && !isLast && /^\d\w{0,3}$/.test(word)) role = "The section of the manual: 1 is for commands, 5 for files, 8 for the administration of the system.";
    if (c.name === "chmod" && c.positional === 0 && !c.seen.has("--reference")) role = `The permissions to set. ${describeChmod(word) ?? ""}`.trim();
    if (LINE_AFTER_C.has(c.name) && c.name.endsWith("sh") && c.seen.has("-c")) role = c.positional === 0 ? "The name for error messages: $0 in the command line before." : `The argument $${c.positional} in the command line before.`;
    if (this.isRunning(c) && isLast) role = "The process ID of the program.";
    if (c.name === "screen") role = c.positional > 0 && c.seen.has("/dev") ? "The speed of the connection." : c.seen.has("-X") || c.seen.has("-Q") ? "The command for the session." : "The session.";
    if (c.name === "parallel" && c.seen.has("::::")) role = "A file with values.";
    // The words after kubectl rollout status mean the same as those after kubectl rollout.
    const last = c.tools.at(-1);
    const tool = last?.args || last?.rest ? last : { rest: c.tools.slice(1).reverse().find((t) => t.rest)?.rest };
    // python3 -m json.tool file: the program is named already.
    const index = c.positional - c.toolAt + (/^python3?$/.test(c.name) && (c.seen.has("-m") || c.seen.has("-c")) ? 1 : 0);
    if (tool.args || tool.rest) role = tool.args?.[index] ?? (index > 0 && isLast ? tool.last : undefined) ?? tool.rest ?? "";
    else if (c.tools.length > 1) role = "";
    if (c.name === IN_CONTAINER) role = "An argument for the program in the container.";
    else if (!roles && (c.script || this.own.has(c.name))) role = `An argument for ${c.name}${c.positional < 9 ? `: there, it's $${c.positional + 1}` : ""}.`;
    if (word === "-") {
      if (Object.hasOwn(DASH, c.name)) return DASH[c.name];
      if (/^(ba|da|z|k|a)?sh$/.test(c.name) && c.seen.has("-s")) return "The end of the options: what follows is for the script.";
      if (c.name === "git" && /^(checkout|switch|merge)$/.test(c.sub ?? "")) return "The branch you were on before.";
      if (c.name === "docker" && c.sub === "build") return "The Dockerfile comes from the input. There are no other files then.";
      if (/\b(file|script|program)\b/i.test(role ?? "") && !/\bfolder\b/.test(role ?? "")) return `${role} The - stands for the input: what comes through the pipe, or from the keyboard.`;
    }
    // export NAME=value: like an assignment, the value isn't split.
    const assigned = /^(export|local|readonly|declare|typeset)$/.test(c.name) ? /^[A-Za-z_]\w*(?:\[[^\]]*\])?\+?=([\s\S]*)$/.exec(word)?.[1] : undefined;
    if (assigned?.startsWith("(")) return `${role ?? "The variable."} In parentheses: the elements of the list.`;
    return this.value(word, role, assigned === undefined);
  }

  /** What a word means: its role, and what the shell makes of it. */
  private value(word: string, role?: string, splits = true): string {
    const shell = this.describeWord(word, splits);
    if (!role) return shell || `The text ${short(word)}, given to the command.`;
    return shell ? `${role} ${shell}` : role;
  }

  /**
   * What quotes, variables and patterns in a word do; "" for ordinary text.
   * splits: false where Bash neither splits at spaces nor looks for file names: in [[ ]], after case, in assignments.
   */
  private describeWord(word: string, splits = true): string {
    if (/^'[^']*'$/.test(word)) return "In single quotes: the text is taken exactly as it is.";
    if (/^\$'/.test(word)) return "In $'…', codes such as \\n and \\t become a new line and a tab.";
    if (/^[<>]\(/.test(word)) return `A process substitution: the ${word[0] === "<" ? "output of the command inside, as if it was a file" : "command inside reads what is written to this “file”"}.`;
    const inDouble = /^"[\s\S]*"$/.test(word);
    if (/[$`]/.test(word.replace(/\\./g, ""))) {
      const what = this.describeExpansions(word);
      if (what.startsWith("an error")) return `${capital(what)}.`;
      if (inDouble) return /\$@|\$\{@|\$\{!?\w+\[@\]/.test(word) ? `${capital(what)}. In double quotes, each one stays a word of its own, also with spaces in it.` : `${capital(what)}, kept together by the double quotes.`;
      const risky = splits && !/\$\(\(|\$[#?$]|\$\{#/.test(word) && !/"/.test(word);
      return `${capital(what)}.${risky ? " Without quotes, it's split at spaces and * is expanded." : ""}`;
    }
    if (inDouble) return "In double quotes: one piece of text, spaces included.";
    const bare = word.replace(/\\./g, "").replace(/'[^']*'|"[^"]*"/g, "");
    if (splits && /\{[^{}]*(,|\.\.)[^{}]*\}/.test(bare)) return "Braces: Bash turns this into several words, one for each possibility.";
    if (/^~(\/|$)/.test(word)) return "~ is your home folder.";
    if (/^~[+-](\/|$)/.test(word)) return word[1] === "+" ? "~+ is the current folder." : "~- is the folder you were in before.";
    const user = /^~([A-Za-z_][\w.-]*)(\/|$)/.exec(word)?.[1];
    if (user) return `~${user} is the home folder of the user ${user}.`;
    if (splits && /[*?]|\[[^\]]+\]/.test(bare)) return `A pattern: Bash replaces it by all matching names${/\*/.test(bare) ? " (* stands for any text)" : ""}.`;
    if (/\\ /.test(word)) return "The backslash makes the space part of the name.";
    return "";
  }

  private describeExpansions(word: string): string {
    const found: string[] = [];
    let commands = false;
    for (let i = 0; i < word.length; i++) {
      if (word[i] === "\\") { i++; continue; }
      if (word[i] === "'" && !word.startsWith('"')) { i = word.indexOf("'", i + 1); if (i < 0) break; continue; }
      if (word[i] === "`") { commands = true; i = word.indexOf("`", i + 1); if (i < 0) break; continue; }
      if (word[i] !== "$") continue;
      const sub = new Reader(word.slice(i), this.data);
      if (word[i + 1] === "(") {
        const end = sub.groupEnd(1);
        if (word[i + 2] === "(") found.push("the result of the calculation");
        else commands = true;
        i += end - 1;
      } else if (word[i + 1] === "{") {
        const end = sub.groupEnd(1);
        found.push(describeVariable(word.slice(i, i + end)));
        i += end - 1;
      } else {
        const m = /^\$([A-Za-z_]\w*|[0-9?@*#$!_-])/.exec(word.slice(i));
        if (m) {
          found.push(describeVariable(m[0]));
          i += m[0].length - 1;
        }
      }
    }
    if (commands) found.push("the output of the command inside");
    return [...new Set(found)].join(", and ") || "the text";
  }

  /** The commands inside $( ), ` ` and <( ) in a word, explained. */
  private substitutions(word: string): ExplainedPart[] | undefined {
    const inside: ExplainedPart[] = [];
    let single = false;
    const double = word.startsWith('"');
    for (let i = 0; i < word.length; i++) {
      if (word[i] === "\\") { i++; continue; }
      if (word[i] === "'" && !double) { single = !single; continue; }
      if (single) continue;
      const opens = (word[i] === "$" || ((word[i] === "<" || word[i] === ">") && i === 0)) && word[i + 1] === "(";
      if (opens && word[i + 2] === "(" && word[i] === "$") {
        i += new Reader(word.slice(i), this.data).groupEnd(1) - 1;
      } else if (opens) {
        const end = i + new Reader(word.slice(i), this.data).groupEnd(1);
        inside.push(...this.nested(word.slice(i + 2, word[end - 1] === ")" ? end - 1 : end), i + 2));
        i = end - 1;
      } else if (word[i] === "`") {
        const end = word.indexOf("`", i + 1);
        inside.push(...this.nested(word.slice(i + 1, end < 0 ? word.length : end), i + 1));
        i = end < 0 ? word.length : end;
      }
    }
    return inside.some((p) => p.note) ? inside : undefined;
  }

  /** taskset -p 1234, screen -r work: the program runs already, so no command follows. */
  private isRunning(c: Command): boolean {
    if (c.name === "screen") return !["-m", "-dm", "-dmS"].some((o) => c.seen.has(o)) && [...c.seen].some((o) => /^-(r|R|x|d|D|dr|rd|dRR?|DRR?|X|Q)$/.test(o));
    return /^(taskset|chrt)$/.test(c.name) && (c.seen.has("-p") || c.seen.has("--pid"));
  }

  /** The options that are known here: those of the last word first (git commit), then those of the page. */
  private options(c: Command): OptionInfo[] {
    const known = c.tools.map((t) => optionList(t.options));
    const page = (c.info?.options ?? []).flatMap((o) => {
      if (c.name === "git" && c.sub && o.flags.includes("-C")) return [];
      const text = onlyFor(c.sub, o.text);
      return text ? [{ ...o, text }] : [];
    });
    // git -c NAME=VALUE commit: before the subcommand, "With switch, …" comes last.
    const later = page.filter((o) => !c.sub && Object.hasOwn(c.tools[0]?.subs ?? {}, /^With ([\w-]+)/.exec(o.text)?.[1] ?? ""));
    // git -C FOLDER commit, but git commit -C COMMIT: after the subcommand, the letters of git itself mean something else.
    const general = c.sub && /^(git|docker|podman)$/.test(c.name) ? [] : (known[0] ?? []);
    return [...known.slice(1).reverse().flat(), ...page.filter((o) => !later.includes(o)), ...moreOptions(c.name), ...general, ...later];
  }

  private option(word: string, written = word): void {
    const c = this.command!;
    // bash backup.sh -v: from here on, the options belong to the script.
    if (/^(bash|sh|zsh|dash|python3?|perl|ruby|node|php|npx)$/.test(c.name) && (c.positional > 0 || (c.name.startsWith("python") && c.seen.has("-m")))) return this.push(written.length, `An option for the ${c.name === "npx" ? "program" : "script"}: what it does depends on how that is written.`);
    const options = this.options(c);
    const find = (flag: string) => options.find((o) => !o.attached && (o.flags.includes(flag) || (/^-\d+$/.test(flag) && o.flags.includes("-NUM"))));
    const page = c.info?.url && `${c.info.url}#options`;
    const eq = word.indexOf("=");
    // --type=x, and nslookup -type=x if we know that one. The = belongs to the value in cut -d=.
    const flag = eq > 0 && (word.startsWith("--") || (eq > 2 && find(word.slice(0, eq))?.arg)) ? word.slice(0, eq) : word;
    c.seen.add(flag);
    if (flag === "--entrypoint" && flag !== word) c.entry = word.slice(eq + 1).replace(/["']/g, "") || undefined;
    if (c.script || this.own.has(c.name)) c.positional++; // there, it counts as well: $1
    const exact = find(flag);
    if (exact) {
      if (flag !== word) return this.push(written.length, `${exact.text} Here: ${short(word.slice(eq + 1))}.`, page);
      if (c.name === "find" ? /^-(exec|execdir|ok|okdir)$/.test(word) : /^fd(find)?$/.test(c.name) && /^(-[xX]|--exec(-batch)?)$/.test(word)) {
        c.runsAfter = 0; // the next word is a command
        c.positional = 0;
        c.noMoreOptions = false;
      } else if (exact.arg && !ONLY_WITH_EQUALS.has(`${c.name} ${flag}`)) c.pending = { ...exact, flag };
      return this.push(written.length, exact.text, page);
    }
    // sed -i.bak, -Ei.bak: whatever follows the i belongs to it.
    const inPlace = c.name === "sed" ? /^-([a-zA-Z]*?)i(.+)$/.exec(word) : null;
    if (inPlace) {
      const others = [...inPlace[1]].map((l) => `-${l}: ${sentence(find(`-${l}`)?.text ?? "another option.")} `).join("");
      return this.push(written.length, `${others}-i: Changes the file itself, and keeps a copy of the old one with ${short(inPlace[2])} at the end of its name.`, page);
    }
    // Several one-letter options together (-la), the last one perhaps with its value (-n5).
    if (!word.startsWith("--") && options.length > 0 && !ONE_DASH.has(c.name)) {
      const notes: string[] = [];
      // tar -xmf: one letter that we don't know doesn't hide the others.
      const letters = [...word.slice(1)];
      const mostly = /^-[A-Za-z]+$/.test(word) && letters.filter((l) => find(`-${l}`)).length * 2 > letters.length;
      let i = 1;
      for (; i < word.length; i++) {
        const value = word.slice(i + 1);
        const o = (value && options.find((x) => x.attached && x.flags.includes(`-${word[i]}`))) || find(`-${word[i]}`);
        if (!o && !mostly) break;
        c.seen.add(`-${word[i]}`);
        if (!o) {
          notes.push(`-${word[i]}: Isn't in our reference.`);
          if (value === "") c.unsure = `-${word[i]}`;
          continue;
        }
        if (o.arg || o.attached) {
          // "tar xfz a.tgz": without a dash, the value is always the next word.
          if (value === "" || written !== word) c.pending = { ...o, flag: `-${word[i]}` };
          else {
            notes.push(`-${word[i]}: ${sentence(o.text)} Here: ${short(value)}.`);
            i = word.length;
            break;
          }
        }
        notes.push(`-${word[i]}: ${sentence(o.text)}`);
      }
      if (i >= word.length) return this.push(written.length, notes.length === 1 ? notes[0].replace(/^-\w: /, "") : notes.join(" "), page);
    }
    if (word === "--help") return this.push(written.length, "Prints a short help text and stops.");
    if (word === "--version") return this.push(written.length, "Prints the version and stops.");
    if (this.own.has(c.name)) return this.push(written.length, `An option for ${c.name}: what it does depends on how that is written.`);
    if (c.script) return this.push(written.length, `An option for ${c.name}: what it does depends on that program.`);
    const where = Object.hasOwn(this.data.commands, c.name) ? "that isn't in our reference" : "";
    if (flag === word && /[A-Za-z]/.test(word) && options.length > 0) c.unsure = word;
    this.push(written.length, `An option of ${c.shown}${where ? ` ${where}` : ""}. Look for it in man ${c.shown}.`, c.info?.url);
  }

  private test(open: string): void {
    const close = open === "[[" ? "]]" : "]";
    this.push(open.length, open === "[[" ? "Starts a test: succeeds if what's between [[ and ]] is true." : "Starts a test: succeeds if what's between [ and ] is true.", this.page("test"));
    while (this.i < this.src.length) {
      const c = this.src[this.i];
      if (isSpace(c) || c === "\n") {
        this.push(1);
        continue;
      }
      if (open === "[[" && /^(&&|\|\|)/.test(this.src.slice(this.i))) {
        this.push(2, TESTS[this.src.slice(this.i, this.i + 2)]);
        continue;
      }
      if (open === "[[" && (c === "(" || c === ")")) {
        this.push(1, "Groups a part of the test.");
        continue;
      }
      if (open === "[[" && (c === "<" || c === ">")) {
        this.push(1, TESTS[c]);
        continue;
      }
      if (open === "[" && isWordEnd(c)) break; // "[ a > b ]" is a redirection
      // A regular expression may contain ( ) and |.
      const before = this.parts.filter((p) => p.note).at(-1)?.text;
      const afterRegex = before === "=~";
      const compared = before === "=" || before === "==" || before === "!=";
      const end = afterRegex ? this.i + /^\S+/.exec(this.src.slice(this.i))![0].length : this.wordEnd(this.i);
      const word = this.src.slice(this.i, Math.max(end, this.i + 1));
      if (word === close) {
        this.command = { name: "[", shown: "[", positional: 0, noMoreOptions: true, seen: new Set(), tools: [], toolAt: 0 };
        return this.push(word.length, "The end of the test.", this.page("test"));
      }
      if (Object.hasOwn(TESTS, word) && !compared) this.push(word.length, TESTS[word], this.page("test"));
      else if (afterRegex) this.push(word.length, "The regular expression.");
      else if (open === "[[" && compared && /[*?]|\[[^\]]+\]/.test(word.replace(/\\.|'[^']*'|"(?:\\.|[^"\\])*"|\$\{[^}]*\}|\$[*?]/g, ""))) this.push(word.length, "A pattern that the text is compared with: * stands for any text, ? for one character, [ ] for one of those inside.", undefined, this.substitutions(word));
      else this.push(word.length, this.describeWord(word, open === "[") || `The text ${short(word)}.`, undefined, this.substitutions(word));
    }
  }

  private forLoop(): void {
    const url = this.page("for-loop");
    const rest = this.src.slice(this.i);
    const c = /^for\s*\(\(/.exec(rest);
    if (c) {
      this.push(3, "Repeats what's between do and done.", url);
      while (isSpace(this.src[this.i])) this.push(1);
      const end = this.groupEnd(this.i);
      return this.push(end - this.i, "Counts: first the start, then as long as the middle part is true, and the last part after each round.", url);
    }
    const m = /^(for|select)(\s+)([A-Za-z_]\w*)/.exec(rest);
    if (!m) return this.startCommand("for");
    this.push(m[0].length, m[1] === "for" ? `Repeats what's between do and done. Each time, ${m[3]} has the next value.` : `Shows a menu; ${m[3]} gets the chosen value.`, url);
    const inPart = /^(\s+)in\b/.exec(this.src.slice(this.i));
    if (!inPart) return;
    this.push(inPart[1].length);
    this.push(2, "The values to go through:", url);
    while (this.i < this.src.length && !/[;\n&|]/.test(this.src[this.i])) {
      if (isSpace(this.src[this.i])) {
        this.push(1);
        continue;
      }
      const end = Math.max(this.wordEnd(this.i), this.i + 1);
      const word = this.src.slice(this.i, end);
      this.push(word.length, this.describeWord(word) || `The value ${short(word)}.`, undefined, this.substitutions(word));
    }
  }

  private caseStart(): void {
    const url = this.page("case");
    this.push(4, "Compares a value with patterns, and runs the commands of the first that matches.", url);
    while (isSpace(this.src[this.i])) this.push(1);
    const end = this.wordEnd(this.i);
    const word = this.src.slice(this.i, end);
    if (word) this.push(word.length, this.describeWord(word, false) || `The text ${short(word)}.`, undefined, this.substitutions(word));
    const m = /^(\s+)in\b/.exec(this.src.slice(this.i));
    if (!m) return;
    this.push(m[1].length);
    this.push(2, "The patterns:", url);
    this.cases.push(true);
  }
}

const capital = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);
const lower = (s: string) => sentence(s).replace(/^[A-Z](?=[a-z])/, (c) => c.toLowerCase());
const sentence = (s: string) => (/[.!?…]$/.test(s) ? s : `${s}.`);

export function explainCommand(line: string, data: CommandData): ExplainedPart[] {
  return new Reader(line, data).read();
}
