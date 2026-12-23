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
  mount: { args: ["The disk or partition.", "The folder where its files appear."] },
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
  parallel: { rest: "The command to run, or behind ::: one of the values for it." },
  "apt-cache": { args: ["What to do, for example search, show or policy."], rest: "The package." },
  "apt-mark": { args: ["What to do, for example hold, unhold or showmanual."], rest: "The package." },
  "ssh-keyscan": { rest: "The server to ask." },
  telnet: { args: ["The machine to connect to.", "The port."] },
  sysctl: { rest: "The setting to show, or to change with NAME=VALUE." },
  adduser: { rest: "The name of the new user (and a group: then the user is added to it)." },
  deluser: { rest: "The user to delete." },
  mkswap: { rest: "The file or partition to prepare." }, swapon: { rest: "The file or partition to use." }, swapoff: { rest: "The file or partition to give back." },
  taskset: { args: ["Which processors: a mask, or with -c a list of numbers."] },
  chroot: { args: ["The folder that becomes /."] },
});

/** Options that no page lists: rare ones, and those of commands without a page. A word after the option is its value. */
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
    "-x": "The whole line must match.", "-n": "Prints the line numbers.", "--exclude-dir NAME": "Leaves out folders with this name.", "-I": "Skips files that aren't text.",
    "-h": "Leaves out the file names.", "-H": "Prints the file name before each line.", "-m NUM": "Stops after this many matching lines.", "-a": "Treats every file as text.",
    "-s": "No messages about files that can't be read.", "-Z": "Ends each file name with a zero byte, for xargs -0.", "-f FILE": "Reads the patterns from a file, one per line.",
    "-b": "Prints the position of each match.", "-z": "Lines end with a zero byte.", "-P": "Perl-style regular expressions.",
  },
  ls: {
    "-s": "Shows the space each file takes on the disk.", "-b": "Shows special characters in names as codes.", "-i": "Shows the number of each file (inode).", "-F": "Marks folders with / and programs with *.",
    "-g": "Like -l, without the owner.", "-o": "Like -l, without the group.", "-n": "Like -l, with numbers for the owner and group.", "-m": "Separates the names with commas.", "-U": "In the order of the disk, unsorted.",
    "-c": "Uses the time of the last change to the file's details.", "-u": "Uses the time the file was last read.", "-X": "Sorts by extension.", "-v": "Sorts numbers in names by value.",
    "--block-size SIZE": "The unit for sizes.",
  },
  find: { "-nouser": "Whose owner no longer exists.", "-nogroup": "Whose group no longer exists.", "-cnewer FILE": "Whose contents or details changed after this file did.", "-samefile FILE": "The same file under other names.", "-regex PATTERN": "Whose whole path matches this regular expression.", "-quit": "Stops the search." },
  lsof: { "-d LIST": "Only these file descriptors." },
  ulimit: { "-S": "The limit that the user may raise again.", "-H": "The limit that only root can raise.", "-a": "All limits.", "-n": "How many files may be open at once.", "-s": "The size of the stack.", "-u": "How many processes one user may have." },
  mount: { "--bind": "Makes a folder appear in a second place.", "-a": "Mounts everything listed in /etc/fstab." },
  sftp: { "-q": "Reports only errors.", "-b FILE": "Runs the commands in this file.", "-P PORT": "The port of the server.", "-i FILE": "Uses this private key." },
  hash: { "-r": "Forgets all remembered places." },
  lsattr: { "-a": "Shows hidden files too.", "-d": "Shows the folder itself, not what's in it.", "-R": "Also in the folders inside." },
  compgen: { "-W LIST": "Prints the words of this list that fit.", "-X PATTERN": "Leaves out what matches this pattern (with a ! in front: everything else).", "-G PATTERN": "Prints the names that match this pattern.", "-f": "Prints names of files.", "-d": "Prints names of folders.", "-c": "Prints names of commands.", "-A KIND": "Prints names of this kind, for example function or variable.", "-v": "Prints names of variables.", "-u": "Prints names of users.", "-a": "Prints names of aliases.", "-b": "Prints names of built-ins." },
  pidof: { "-x": "Finds scripts too.", "-s": "Prints only one number." },
  scriptreplay: { "-T FILE": "The file with the times.", "-t FILE": "The file with the times.", "-d NUM": "This many times faster.", "-m SECONDS": "No pause is longer than this." },
  fallocate: { "-l SIZE": "How much space.", "-d": "Gives back the parts that contain only zeros." },
  xzgrep: { "-c": "Counts the lines instead of printing them.", "-i": "Ignores upper and lower case." },
  "ssh-add": { "-l": "Lists the keys that are loaded.", "-D": "Forgets all keys.", "-d": "Forgets this key.", "-t SECONDS": "Forgets the key after this time.", "-q": "Reports nothing." },
  wget: { "-nH": "Without a folder named after the server.", "--cut-dirs NUM": "Leaves out this many folders of the address.", "-R LIST": "Doesn't keep files with these names or endings.", "-A LIST": "Only keeps files with these names or endings.", "-k": "Changes the links so that they work here.", "-p": "Also fetches the pictures and styles of a page.", "-m": "Copies a whole website, and later only what has changed." },
  ss: { "-w": "Shows raw sockets.", "-x": "Shows sockets on this machine (Unix).", "-e": "Shows more details.", "-m": "Shows how much memory they use.", "-i": "Shows details of TCP.", "-o": "Shows timers.", "-r": "Prints names instead of addresses." },
  ssh: { "-s": "Asks for a subsystem of the server, such as sftp.", "-F FILE": "Reads the settings from this file instead of ~/.ssh/config.", "-G": "Only prints the settings that apply to this server." },
  apt: { "--no-install-recommends": "Leaves out packages that are only recommended.", "-q": "Fewer messages.", "-qq": "Only prints errors.", "--purge": "Removes the settings too.", "--only-upgrade": "Only updates packages that are installed already.", "--fix-broken": "Repairs packages that are only half installed.", "-f": "Repairs packages that are only half installed.", "--reinstall": "Installs the package again.", "-s": "Only shows what would happen.", "-d": "Only downloads the packages." },
  ionice: { "-c CLASS": "The class: 3 only uses the disk when nobody else does.", "-n LEVEL": "The level in the class: from 0 (first) to 7 (last).", "-p PID": "Changes this running process." },
  taskset: { "-c": "What follows is a list of processors, such as 0,2.", "-p": "Works on a running process." },
  stdbuf: { "-o MODE": "How output is collected: L for line by line, 0 for not at all.", "-e MODE": "How error messages are collected: L for line by line, 0 for not at all.", "-i MODE": "How the input is collected: 0 for not at all." },
  parallel: { "-j NUM": "How many run at the same time.", "-k": "Prints the results in the order of the input.", "--bar": "Shows how far it is.", "--dry-run": "Only prints the commands." },
  entr: { "-r": "Stops the program first if it is still running.", "-c": "Clears the screen each time.", "-s": "What follows is a line for the shell.", "-d": "Also notices new files in the folders." },
  cat: { "-e": "Shows the end of each line as $, and special characters as codes.", "-t": "Shows tabs as ^I, and special characters as codes." },
  fuser: { "-k": "Ends these programs, without asking.", "-v": "Shows who they belong to.", "-n KIND": "What to look for: file, tcp or udp.", "-m": "Everything on the same file system." },
  nginx: { "-t": "Only checks the configuration.", "-s SIGNAL": "Tells the running nginx what to do: reload, stop or quit.", "-T": "Checks the configuration and prints all of it." },
  sysctl: { "-w": "Changes a setting until the next start.", "-p": "Reads the settings from /etc/sysctl.conf.", "-a": "Shows all settings." },
  swapon: { "--show": "Shows what is used as swap.", "-a": "Starts using everything that /etc/fstab lists as swap." },
  swapoff: { "-a": "Gives back everything that is used as swap." },
  "ssh-keyscan": { "-H": "Hides the names of the servers in the output.", "-t KIND": "Only keys of this kind, such as ed25519.", "-p PORT": "The port of the server." },
  sudo: { "-U USER": "With -l: what this user may do." },
  sort: { "-C": "Only checks whether the lines are in order; the exit status is the answer." },
  tail: { "-z": "Lines end with a zero byte." },
  head: { "-z": "Lines end with a zero byte." },
  date: { "-f FILE": "Reads the dates from a file, one per line." },
  local: { "-n": "The variable is another name for the one given.", "-r": "It can't be changed any more.", "-a": "It's a list.", "-A": "It's a lookup table.", "-i": "It holds whole numbers." },
  readonly: { "-p": "Lists all of them.", "-a": "It's a list.", "-A": "It's a lookup table.", "-f": "What follows are functions." },
  rsync: { "--include PATTERN": "Copies what matches this, although a later --exclude would leave it out.", "-m": "Leaves out folders in which nothing is copied.", "--ignore-existing": "Skips files that are already there.", "--remove-source-files": "Deletes each file here once it is copied.", "--link-dest FOLDER": "Files that are the same in this older copy become hard links to it and take no space." },
  curl: { "--fail-with-body": "Counts an error from the server as a failure, and still prints the answer.", "-G": "Puts the data into the address, behind a ?.", "--data-urlencode DATA": "Data to send; special characters are written as %20 and the like." },
};
MORE_OPTIONS.sh = MORE_OPTIONS.bash;
MORE_OPTIONS.zgrep = MORE_OPTIONS.grep;
MORE_OPTIONS.typeset = MORE_OPTIONS.declare;

function moreOptions(name: string): OptionInfo[] {
  return Object.hasOwn(MORE_OPTIONS, name) ? optionList(MORE_OPTIONS[name]) : [];
}

/** "With push, replace what is there; with clean, really delete." after git push: "Replace what is there." */
function onlyFor(sub: string | undefined, text: string): string {
  if (!sub) return text;
  for (const part of text.split(/(?:; |\. )(?=with )/i)) {
    const m = /^with ([^,]+), (.*)$/i.exec(part);
    if (m && m[1].split(/ (?:and|or) /).includes(sub)) return sentence(capital(m[2]));
  }
  return text;
}

function optionList(options: Record<string, string> = {}): OptionInfo[] {
  return Object.entries(options).map(([key, text]) => {
    const [flag, arg] = key.split(" ");
    return { flags: [flag], arg, text };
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
  sudo: 0, xargs: 0, nohup: 0, nice: 0, env: 0, exec: 0, command: 0, builtin: 0, time: 0, watch: 0, timeout: 1, setsid: 0, flock: 1, strace: 0,
  ...RUNS_ANOTHER,
};

/** Built into Bash or too small for a page of their own. More, which the site itself doesn't use, are in explain-commands.ts. */
const SMALL_COMMANDS: Record<string, string> = {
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
  clear: "Clears the terminal.",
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

const isSpace = (c: string | undefined) => c === " " || c === "\t";
const isWordEnd = (c: string | undefined) => c === undefined || /[\s;&|<>()]/.test(c);

/** Names a value in a sentence without repeating a long one. */
const short = (s: string) => (s.length > 40 ? `${s.slice(0, 37)}…` : s);

function describeVariable(expression: string): string {
  let m = /^\$\{?([A-Za-z_]\w*|[0-9]+|[?@*#$!_-])\}?$/.exec(expression);
  if (m) {
    const name = m[1];
    if (VARIABLES[name]) return VARIABLES[name];
    if (/^\d+$/.test(name)) return `argument number ${name}`;
    return `the value of the variable ${name}`;
  }
  m = /^\$\{#([A-Za-z_]\w*)(\[[@*]\])?\}$/.exec(expression);
  if (m) return m[2] ? `how many elements the array ${m[1]} has` : `the length of ${m[1]}`;
  m = /^\$\{!([A-Za-z_]\w*)\[[@*]\]\}$/.exec(expression);
  if (m) return `all indexes (or keys) of the array ${m[1]}`;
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
  return "the value of a variable, changed on the way";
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
    for (const m of src.matchAll(/(?:^|[;&|({\n]|\s)(?:function\s+)?([A-Za-z_][\w-]*)\s*\(\s*\)/g)) own.set(m[1], "function");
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

  private nested(text: string): ExplainedPart[] {
    return new Reader(text, this.data, this.own).read();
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
      else if (c === "(" && /[A-Za-z_\]]\+?=$/.test(s.slice(from, i))) i = this.groupEnd(i);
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
      this.push(length, target === "-" ? `Closes the file whose number is in the variable ${name}.` : `Opens ${target ? short(target) : "a file"} for ${kind === "<" ? "reading" : "writing"} and puts the number that Bash gives it into the variable ${name}.${kind === ">" ? " What was in the file is replaced." : ""}`, this.page(kind.startsWith("<") ? "redirect-input" : "redirect-output"));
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
    if (kind === ">&" || kind === "<&") {
      if (/^\d$/.test(target)) {
        const to = target === "1" ? "the same place as the output" : target === "2" ? "where the error messages go" : `file descriptor ${target}`;
        this.push(length, `Sends ${from} to ${to}.`, this.page("redirect-errors"));
      } else if (/^"?\$\{?\w+\}?"?$/.test(target)) this.push(length, `Sends ${from} to the open file whose number is in ${target.replace(/"/g, "")}.`, this.page("redirect-output"));
      else if (target === "-") this.push(length, `Closes ${fd ? from : "the output"}.`);
      else this.push(length, `Writes the output and the error messages to ${target}.`, outPage);
      return true;
    }
    if (kind === "<" || kind === "<>") {
      this.push(length, `Reads the input from ${target ? short(target) : "a file"} instead of the keyboard.`, this.page("redirect-input"));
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
    const fn = /^([A-Za-z_][\w-]*)\s*\(\s*\)/.exec(rest);
    if (fn) return this.push(fn[0].length, `Defines a function: from now on, ${fn[1]} runs the commands in the braces.`, this.page("functions"));
    if (KEYWORDS[word]) return this.push(word.length, ...this.keyword(word));
    const assignment = /^([A-Za-z_]\w*)(\[[^\]]*\])?(\+?=)([\s\S]*)$/.exec(word);
    if (assignment) return this.assignment(word, assignment);
    this.startCommand(word);
  }

  private assignment(word: string, [, name, index, op, value]: RegExpExecArray): void {
    // "NAME=value command" sets it for that command only.
    const after = this.src.slice(this.i + word.length);
    const forOne = /^[ \t]+[^\s;&|<>()#]/.test(after) && !/^[ \t]+[A-Za-z_]\w*\+?=/.test(after);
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

  private explainCommandName(word: string): void {
    const plain = word.replace(/^\\/, "").replace(/^(['"])(.*)\1$/, "$2");
    const shown = plain.replace(/^.*\/(?=[^/]+$)/, "");
    // A function of your own with that name comes first.
    const same = !this.own.has(shown) && Object.hasOwn(SAME_AS, shown) ? SAME_AS[shown] : undefined;
    const name = same?.[1] ?? shown;
    const info = this.data.commands[name];
    this.command = { name, shown, info, positional: 0, noMoreOptions: false, seen: new Set(), runsAfter: WRAPPERS[name], tools: Object.hasOwn(TOOLS, name) ? [TOOLS[name]] : [], toolAt: 0 };
    if (/[$`]/.test(word)) return this.push(word.length, `Runs the command that ${this.describeExpansions(word)} names.`, undefined, this.substitutions(word));
    this.command.script = plain.includes("/") && !/^\/(usr\/)?(local\/)?s?bin\//.test(plain);
    if (this.command.script) return this.push(word.length, `Runs the program or script ${plain}.`, this.page("shebang"));
    if (this.own.has(name)) return this.push(word.length, `Runs the ${this.own.get(name)} ${name}, which is defined here.`, this.page(this.own.get(name) === "function" ? "functions" : ""));
    if (/^!(!|-?\d+$|[\w./-]+$)/.test(word)) return this.push(word.length, word === "!!" ? "Runs the previous command again." : `Runs the last command from the history that starts with ${word.slice(1)} again.`);
    const see = [shown, name].filter((n) => Object.hasOwn(SEE, n)).map((n) => SEE[n])[0];
    if (same) return this.push(word.length, same[0], info?.url ?? see);
    if (info) return this.push(word.length, info.text, info.url);
    for (const list of [SMALL_COMMANDS, OTHER_COMMANDS]) if (Object.hasOwn(list, name)) return this.push(word.length, list[name], see);
    this.push(word.length, `A command that isn't in our reference. Try man ${name}, ${name} --help or help ${name}.`);
  }

  private argument(word: string): void {
    const c = this.command!;
    const outer = c.name === "find" && c.runsAfter !== undefined ? c : c.outer;
    const many = word === "+" && this.parts.filter((p) => p.note).at(-1)?.text === "{}";
    if (outer && (many || /^(\\;|';'|";")$/.test(word))) {
      outer.runsAfter = undefined;
      this.command = outer; // what follows is for find again
      return this.push(word.length, many ? "The end of the command that find runs: each time with as many of the found names as possible." : `The end of the command that find runs (the ${word[0] === "\\" ? "backslash keeps" : "quotes keep"} it from the shell).`);
    }
    if (c.pending) {
      const { flag, arg, text } = c.pending;
      const second = /^(\S+) (\S+)$/.exec(arg ?? "");
      c.pending = second ? { ...c.pending, arg: second[2] } : undefined;
      if (second) return this.push(word.length, `${second[1]} for ${flag}: ${this.value(word, lower(text))}`, undefined, this.substitutions(word));
      return this.push(word.length, `${arg ?? "Value"} for ${flag}: ${this.value(word, lower(text))}`, undefined, this.substitutions(word));
    }
    if (c.name === "((") return this.push(word.length);
    if (c.name === "find") {
      const sign: Record<string, string> = {
        "!": "Not: turns the next test round.", "\\!": "Not: turns the next test round. The backslash keeps it from the shell.",
        "\\(": "Tests that belong together start here. The backslash keeps the parenthesis from the shell.", "\\)": "The end of the tests that belong together.",
      };
      if (Object.hasOwn(sign, word)) return this.push(word.length, sign[word]);
    }
    if (word === "{}") {
      c.positional++;
      return this.push(word.length, "Stands for what was found.");
    }
    if (word === "--" && !c.noMoreOptions) {
      c.noMoreOptions = true;
      return this.push(word.length, "The end of the options: what follows isn't an option, even if it starts with a dash.");
    }
    // chmod -x file: permissions to take away, not an option.
    const permissions = c.name === "chmod" && c.positional === 0 && /^-[rwxXst]+$/.test(word);
    if (/^-./.test(word) && !c.noMoreOptions && !permissions && !/^-\d+$/.test(word)) return this.option(word);
    if (/^-\d+$/.test(word) && !c.noMoreOptions) {
      if (c.name === "head" || c.name === "tail") return this.push(word.length, `Short for -n ${word.slice(1)}: the number of lines.`);
      if (c.name === "kill") return this.push(word.length, `The signal to send, by number${word === "-9" ? ": 9 is KILL, which can't be refused" : ""}.`);
      if (/^(printf|seq|expr|test|\w+\.sh)$/.test(c.name) || !c.info?.options.some((o) => o.flags.some((f) => /^-\d/.test(f) || f === "-NUM"))) {
        c.positional++;
        return this.push(word.length, c.name === "nice" ? "How nice the command should be: higher lets others go first." : this.value(word, this.role(c, word)));
      }
      return this.option(word);
    }
    if (/^\+/.test(word) && c.info?.options.some((o) => o.flags.some((f) => f.startsWith("+")))) return this.option(word);
    // "tar czf": the first word is a bundle of options without a dash.
    if (c.name === "tar" && c.positional === 0 && c.seen.size === 0 && /^[A-Za-z]+$/.test(word)) return this.option(`-${word}`, word);
    if (c.name === "ps" && /^[auxef]+$/.test(word)) {
      c.positional++;
      return this.push(word.length, "Every process on the system (a and x), with its user (u). An old spelling without a dash.");
    }
    if (c.runsAfter !== undefined && c.positional >= c.runsAfter) {
      if (c.name === "env" && /^[A-Za-z_]\w*=/.test(word)) return this.push(word.length, "Sets this variable for the command that follows.");
      if (c.name === "time" && (["{", "for", "select", "case", "[["].includes(word) || Object.hasOwn(KEYWORDS, word))) {
        this.command = undefined;
        return this.commandWord(word);
      }
      this.startCommand(word); // sudo, xargs, timeout 5 …
      this.command!.outer = outer;
      return;
    }
    const dd = c.name === "dd" && /^(\w+)=/.exec(word)?.[1];
    if (dd && Object.hasOwn(DD, dd)) return this.push(word.length, DD[dd]);
    if (c.name === "date" && /^["']?\+/.test(word)) return this.push(word.length, "How to print the date: % and a letter stand for a part of it, such as %Y for the year.", undefined, this.substitutions(word));
    // git commit, docker run: the first word says what to do.
    const subs = c.positional === c.toolAt ? c.tools.at(-1)?.subs : undefined;
    if (subs && Object.hasOwn(subs, word)) {
      const sub = subs[word];
      const tool = typeof sub === "string" ? { text: sub } : sub;
      c.tools.push(tool);
      c.sub ??= word;
      c.toolAt = ++c.positional;
      if (tool.runsAfter !== undefined) c.runsAfter = c.positional + tool.runsAfter;
      return this.push(word.length, tool.text ?? "What to do.");
    }
    const role = this.role(c, word);
    const url = c.positional === 0 ? patternUrl(c, word) : undefined;
    c.positional++;
    this.push(word.length, role, url, this.substitutions(word));
  }

  private role(c: Command, word: string): string {
    const roles = ROLES[c.name];
    let role: string | undefined;
    if (roles) {
      let index = c.positional;
      // grep -e PATTERN and -f FILE: every other word is a file. Same for sed and awk -f.
      if (["grep", "sed", "awk"].includes(c.name) && (c.seen.has("-e") || c.seen.has("-f"))) index += 1;
      const isLast = /^([ \t]*($|[\n;&|<>)])|[ \t]+(#|\d+[<>]|\\;|';'|";"))/.test(this.src.slice(this.i + word.length));
      // cp -t FOLDER: the folder came first. (For rsync, -t means something else.)
      const toFolder = c.name !== "rsync" && (c.seen.has("-t") || c.seen.has("--target-directory"));
      role = roles.args?.[index] ?? (roles.last && isLast && c.positional > 0 && !toFolder ? roles.last : roles.rest);
    }
    if (c.name === "chmod" && c.positional === 0 && !c.seen.has("--reference")) role = `The permissions to set. ${describeChmod(word) ?? ""}`.trim();
    if (c.name === "ssh" && c.positional > 0) role = "The command to run on the other machine.";
    const tool = c.tools.at(-1);
    // python3 -m json.tool file: the program is named already.
    const index = c.positional - c.toolAt + (/^python3?$/.test(c.name) && (c.seen.has("-m") || c.seen.has("-c")) ? 1 : 0);
    if (tool && (tool.args || tool.rest)) role = tool.args?.[index] ?? tool.rest ?? "";
    else if (c.tools.length > 1) role = "";
    if (!roles && (c.script || this.own.has(c.name))) role = `An argument for ${c.name}${c.positional < 9 ? `: there, it's $${c.positional + 1}` : ""}.`;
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
      if (inDouble) return /\$@|\$\{@|\$\{!?\w+\[@\]/.test(word) ? `${capital(what)}. In double quotes, each one stays a word of its own, also with spaces in it.` : `${capital(what)}, kept together by the double quotes.`;
      const risky = splits && !/\$\(\(|\$[#?$]|\$\{#/.test(word) && !/"/.test(word);
      return `${capital(what)}.${risky ? " Without quotes, it's split at spaces and * is expanded." : ""}`;
    }
    if (inDouble) return "In double quotes: one piece of text, spaces included.";
    const bare = word.replace(/\\./g, "").replace(/'[^']*'|"[^"]*"/g, "");
    if (splits && /\{[^{}]*(,|\.\.)[^{}]*\}/.test(bare)) return "Braces: Bash turns this into several words, one for each possibility.";
    if (/^~/.test(word)) return "~ is your home folder.";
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
        inside.push(...this.nested(word.slice(i + 2, word[end - 1] === ")" ? end - 1 : end)));
        i = end - 1;
      } else if (word[i] === "`") {
        const end = word.indexOf("`", i + 1);
        inside.push(...this.nested(word.slice(i + 1, end < 0 ? word.length : end)));
        i = end < 0 ? word.length : end;
      }
    }
    return inside.some((p) => p.note) ? inside : undefined;
  }

  private option(word: string, written = word): void {
    const c = this.command!;
    // bash backup.sh -v: from here on, the options belong to the script.
    if (/^(bash|sh|zsh|dash|python3?|perl|ruby|node|php)$/.test(c.name) && (c.positional > 0 || (c.name.startsWith("python") && c.seen.has("-m")))) return this.push(written.length, "An option for the script: what it does depends on how that is written.");
    const known = c.tools.map((t) => optionList(t.options));
    const options = [...known.slice(1).reverse().flat(), ...(c.info?.options ?? []).map((o) => ({ ...o, text: onlyFor(c.sub, o.text) })), ...moreOptions(c.name), ...(known[0] ?? [])];
    const find = (flag: string) => options.find((o) => o.flags.includes(flag));
    const page = c.info?.url && `${c.info.url}#options`;
    const eq = word.indexOf("=");
    const flag = word.startsWith("--") && eq > 0 ? word.slice(0, eq) : word;
    c.seen.add(flag);
    const exact = find(flag);
    if (exact) {
      if (flag !== word) return this.push(written.length, `${exact.text} Here: ${short(word.slice(eq + 1))}.`, page);
      if (c.name === "find" && /^-(exec|execdir|ok|okdir)$/.test(word)) {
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
    if (!word.startsWith("--") && options.length > 0) {
      const notes: string[] = [];
      let i = 1;
      for (; i < word.length; i++) {
        const o = find(`-${word[i]}`);
        if (!o) break;
        c.seen.add(`-${word[i]}`);
        const value = word.slice(i + 1);
        if (o.arg) {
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
