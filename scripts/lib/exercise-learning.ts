// Explicit teaching links: a course concept is not always a command name
// ("dd" means a vi editing command here, for example). Keep these mappings
// deliberate rather than guessing from words in a challenge or its solution.
import type { ExerciseLearning, LearningResource } from "../../src/content/learning.ts";
import type { LoadedChallenge, LoadedPractice } from "./challenges.ts";
import type { LoadedDoc } from "./docs.ts";

const CONCEPT_DOCS: Record<string, readonly string[]> = {
  prompt: ["guides/terminal-shell-bash"],
  pwd: ["commands/pwd"],
  ls: ["commands/ls"],
  cd: ["commands/cd"],
  "relative path": ["commands/cd"],
  "..": ["commands/cd"],
  "~": ["commands/cd"],
  "absolute path": ["commands/cd", "guides/linux-folders"],
  cat: ["commands/cat"],
  "Ctrl+C": ["guides/keyboard-shortcuts"],
  less: ["commands/less"],
  "--help": ["guides/get-help"],
  mkdir: ["commands/mkdir"],
  cp: ["commands/cp"],
  quoting: ["syntax/quoting", "guides/quoting"],
  nano: ["commands/nano"],
  rm: ["commands/rm"],
  mv: ["commands/mv"],
  "*": ["syntax/glob"],
  find: ["commands/find", "guides/find-step-by-step"],
  head: ["commands/head"],
  tail: ["commands/tail"],
  grep: ["commands/grep"],
  wc: ["commands/wc"],
  "|": ["syntax/pipe"],
  ">": ["syntax/redirect-output"],
  echo: ["commands/echo"],
  ">>": ["syntax/redirect-output"],
  sort: ["commands/sort"],
  uniq: ["commands/uniq"],
  "sort -nr": ["commands/sort"],
  permissions: ["guides/permissions"],
  "ls -l": ["commands/ls", "guides/permissions"],
  "./": ["guides/your-first-script", "guides/where-commands-come-from"],
  chmod: ["commands/chmod"],
  diff: ["commands/diff"],
  "tail -n +": ["commands/tail"],
  cut: ["commands/cut"],
  "grep -F": ["commands/grep"],
  "^ $": ["guides/regular-expressions", "commands/grep"],
  "grep -v": ["commands/grep"],
  tr: ["commands/tr"],
  "sed s": ["commands/sed", "guides/sed-step-by-step"],
  "sort -k": ["commands/sort"],
  "sort -u": ["commands/sort"],
  "grep -E": ["commands/grep", "guides/regular-expressions"],
  "2>": ["syntax/redirect-errors"],
  "/dev/null": ["syntax/dev-null"],
  "2>&1": ["syntax/redirect-errors"],
  "<": ["syntax/redirect-input"],
  tee: ["commands/tee"],
  "<<": ["syntax/here-document"],
  "<<<": ["syntax/here-string"],
  "<( )": ["syntax/process-substitution"],
  "{ }": ["syntax/command-group"],
  ";": ["syntax/semicolon"],
  variables: ["syntax/variables"],
  "quoted variables": ["syntax/quoting", "syntax/word-splitting"],
  "$( )": ["syntax/command-substitution"],
  "$(( ))": ["syntax/arithmetic"],
  export: ["commands/export", "syntax/environment-variables"],
  "{ , }": ["syntax/brace-expansion"],
  "? [ ]": ["syntax/glob"],
  type: ["commands/type"],
  PATH: ["syntax/environment-variables", "guides/where-commands-come-from"],
  alias: ["commands/alias"],
  ".bashrc": ["guides/startup-files"],
  history: ["commands/history"],
  man: ["commands/man"],
  "#!": ["syntax/shebang", "guides/your-first-script"],
  "$1": ["syntax/positional-parameters"],
  "$@": ["syntax/positional-parameters"],
  "$#": ["syntax/positional-parameters"],
  "$?": ["syntax/exit-status"],
  "&&": ["syntax/and-or"],
  "||": ["syntax/and-or"],
  if: ["syntax/if"],
  elif: ["syntax/if"],
  else: ["syntax/if"],
  "[ ]": ["syntax/test", "syntax/file-tests"],
  "[[ ]]": ["syntax/compare-strings", "syntax/test"],
  "(( ))": ["syntax/arithmetic", "syntax/compare-numbers"],
  exit: ["commands/exit", "syntax/exit-status"],
  ">&2": ["syntax/redirect-errors"],
  read: ["commands/read"],
  case: ["syntax/case"],
  for: ["syntax/for-loop"],
  "for over files": ["syntax/for-loop", "guides/safe-loops-over-files"],
  "for (( ))": ["syntax/for-loop"],
  while: ["syntax/while-loop"],
  "while read": ["syntax/read-lines"],
  continue: ["syntax/break-continue"],
  break: ["syntax/break-continue"],
  "${ %}": ["syntax/parameter-expansion", "syntax/string-operations"],
  functions: ["syntax/functions"],
  local: ["syntax/local-variables", "syntax/functions"],
  return: ["syntax/functions"],
  "done >": ["syntax/for-loop", "syntax/redirect-output"],
  "${ :-}": ["syntax/default-values"],
  "${ ##}": ["syntax/parameter-expansion", "syntax/string-operations"],
  "${ //}": ["syntax/string-operations"],
  "${#}": ["syntax/string-operations"],
  "${ ^^}": ["syntax/string-operations"],
  printf: ["commands/printf"],
  bc: ["commands/bc", "howto/calculate-with-decimals"],
  arrays: ["syntax/arrays"],
  "+=": ["syntax/arrays"],
  mapfile: ["commands/mapfile", "syntax/arrays"],
  IFS: ["syntax/read-lines", "commands/read", "syntax/word-splitting"],
  "declare -A": ["syntax/associative-arrays"],
  "|| exit": ["syntax/and-or", "commands/exit"],
  "set -e": ["syntax/strict-mode", "guides/strict-mode"],
  "set -u": ["syntax/strict-mode", "guides/strict-mode"],
  pipefail: ["syntax/strict-mode", "guides/strict-mode"],
  mktemp: ["commands/mktemp"],
  trap: ["syntax/trap", "commands/trap"],
  "usage message": ["guides/command-line-options", "howto/check-the-arguments"],
  getopts: ["syntax/getopts", "commands/getopts"],
  "--": ["guides/command-line-options", "guides/filenames-with-spaces"],
  "bash -x": ["syntax/debugging", "guides/debug-a-script"],
  "bash -n": ["syntax/debugging", "guides/debug-a-script"],
  "mkdir -p": ["commands/mkdir"],
  "grep -q": ["commands/grep"],
  flock: ["commands/flock"],
  source: ["commands/source", "guides/test-your-scripts"],
  "find -type": ["commands/find", "guides/find-step-by-step"],
  "find -size": ["commands/find", "guides/find-step-by-step"],
  "find -mtime": ["commands/find", "howto/files-changed-recently"],
  "find !": ["commands/find", "guides/find-step-by-step"],
  "grep -r": ["commands/grep"],
  "find -exec": ["commands/find", "guides/find-step-by-step"],
  "find -delete": ["commands/find", "howto/delete-old-files"],
  xargs: ["commands/xargs"],
  "xargs -0": ["commands/xargs", "guides/safe-loops-over-files"],
  "read -d": ["commands/read", "guides/safe-loops-over-files"],
  shopt: ["syntax/shopt", "syntax/glob"],
  "[0-9]": ["guides/regular-expressions"],
  quantifiers: ["guides/regular-expressions"],
  "grep -o": ["commands/grep"],
  "grep -w": ["commands/grep"],
  "sed -i": ["commands/sed", "guides/sed-step-by-step"],
  "sed addresses": ["commands/sed", "guides/sed-step-by-step"],
  groups: ["guides/regular-expressions", "guides/sed-step-by-step"],
  awk: ["commands/awk", "guides/awk-step-by-step"],
  "awk -F": ["commands/awk", "guides/awk-step-by-step"],
  END: ["commands/awk", "guides/awk-step-by-step"],
  "awk arrays": ["guides/awk-step-by-step"],
  BEGIN: ["commands/awk", "guides/awk-step-by-step"],
  "awk -v": ["commands/awk", "howto/variable-in-sed-or-awk"],
  ps: ["commands/ps"],
  pgrep: ["commands/pgrep"],
  kill: ["commands/kill", "guides/processes-and-signals"],
  "kill -KILL": ["commands/kill", "guides/processes-and-signals"],
  "&": ["syntax/background"],
  jobs: ["commands/jobs"],
  "Ctrl+Z": ["commands/jobs", "guides/keyboard-shortcuts"],
  bg: ["commands/jobs"],
  fg: ["commands/jobs"],
  wait: ["commands/wait"],
  nohup: ["commands/nohup"],
  top: ["commands/top"],
  timeout: ["commands/timeout"],
  "trap signals": ["syntax/trap", "guides/processes-and-signals"],
  lsof: ["commands/lsof"],
  "chmod octal": ["commands/chmod", "guides/permissions"],
  "folder permissions": ["guides/permissions"],
  id: ["commands/id"],
  sudo: ["commands/sudo"],
  chown: ["commands/chown"],
  "/etc/passwd": ["howto/list-all-users", "commands/getent"],
  useradd: ["commands/useradd"],
  usermod: ["commands/usermod"],
  umask: ["commands/umask"],
  setgid: ["guides/permissions", "guides/share-folders"],
  "sudo -u": ["commands/sudo"],
  "ln -s": ["commands/ln"],
  readlink: ["commands/ln", "commands/realpath"],
  ln: ["commands/ln"],
  inode: ["commands/ln", "commands/stat"],
  df: ["commands/df"],
  du: ["commands/du"],
  "sort -h": ["commands/sort"],
  "tar -c": ["commands/tar"],
  "tar -x": ["commands/tar"],
  gzip: ["commands/gzip"],
  sha256sum: ["commands/sha256sum"],
  rsync: ["commands/rsync"],
  ":q!": ["commands/vi", "guides/vim-basics"],
  ":wq": ["commands/vi", "guides/vim-basics"],
  dd: ["commands/vi", "guides/vim-basics"],
  ":%s": ["commands/vi", "guides/vim-basics"],
  "file system layout": ["guides/linux-folders"],
  "tail -f": ["commands/tail", "guides/read-logs"],
  date: ["commands/date", "guides/dates-and-times"],
  crontab: ["commands/crontab", "guides/cron"],
  "cron environment": ["guides/cron", "syntax/environment-variables"],
  ss: ["commands/ss", "guides/networking-basics"],
  curl: ["commands/curl"],
  "curl -w": ["commands/curl", "howto/is-the-website-up"],
  "/etc/hosts": ["guides/networking-basics", "commands/getent"],
  jq: ["commands/jq", "guides/jq-step-by-step"],
  "jq select": ["commands/jq", "guides/jq-step-by-step"],
  "ssh-keygen": ["commands/ssh-keygen", "guides/ssh-keys"],
  ssh: ["commands/ssh", "guides/ssh-keys"],
  scp: ["commands/scp"],
  ".ssh/config": ["commands/ssh", "howto/shortcuts-for-ssh"],
};

/** Practice has no ordered prerequisites, so its starting points are curated. */
const PRACTICE_DOCS: Record<string, readonly string[]> = {
  "args-parser": ["guides/command-line-options", "syntax/positional-parameters", "syntax/case", "commands/shift", "syntax/arrays"],
  "average-per-shop": ["commands/awk", "guides/awk-step-by-step", "commands/sort"],
  "backup-is-empty": ["guides/debug-a-script", "commands/tar", "guides/backups", "syntax/and-or"],
  "backup-with-date": ["commands/cp", "commands/date", "syntax/command-substitution", "syntax/file-tests", "syntax/positional-parameters"],
  "between-two-marks": ["commands/awk", "commands/sed", "howto/text-between-two-marks"],
  "big-and-old": ["commands/find", "guides/find-step-by-step", "commands/sort"],
  "busiest-hour": ["commands/cut", "commands/sort", "commands/uniq", "commands/head", "syntax/pipe"],
  caesar: ["commands/tr", "syntax/string-operations", "syntax/positional-parameters", "syntax/if"],
  "cannot-write-together": ["guides/permissions", "guides/share-folders", "commands/chgrp", "commands/chmod", "commands/id"],
  "change-it-everywhere": ["commands/find", "commands/sed", "howto/replace-text-in-many-files", "guides/regular-expressions"],
  "cheapest-per-category": ["commands/jq", "guides/jq-step-by-step", "guides/read-csv-and-json"],
  "command-vanished": ["guides/where-commands-come-from", "syntax/environment-variables", "guides/startup-files"],
  "count-by-extension": ["syntax/for-loop", "syntax/string-operations", "syntax/case", "commands/sort", "commands/uniq"],
  "cron-never-runs": ["guides/cron", "commands/crontab", "syntax/environment-variables", "guides/debug-a-script"],
  "csv-column": ["guides/read-csv-and-json", "commands/read", "syntax/arrays", "commands/cut", "syntax/positional-parameters"],
  "csv-to-table": ["commands/column", "syntax/redirect-output"],
  "dates-turned-round": ["commands/sed", "guides/sed-step-by-step", "guides/regular-expressions"],
  "days-between": ["commands/date", "syntax/arithmetic", "syntax/command-substitution", "howto/days-between-two-dates"],
  "deleted-but-full": ["guides/disk-full", "commands/df", "commands/du", "commands/lsof"],
  "disk-alarm": ["commands/df", "howto/check-disk-space-in-a-script", "syntax/if", "syntax/exit-status"],
  "disk-is-full": ["guides/disk-full", "commands/df", "commands/du", "commands/ls", "commands/sort"],
  "emails-in-a-mess": ["commands/grep", "guides/regular-expressions", "commands/tr", "commands/sort"],
  "empty-folders": ["commands/find", "guides/find-step-by-step"],
  "endless-loop": ["guides/debug-a-script", "commands/ps", "commands/pkill", "syntax/for-loop", "syntax/break-continue"],
  "find-the-setting": ["commands/grep", "howto/find-files-with-a-text"],
  fizzbuzz: ["syntax/for-loop", "syntax/if", "syntax/arithmetic", "syntax/positional-parameters"],
  "flatten-the-folders": ["commands/find", "commands/cp", "syntax/string-operations", "syntax/read-lines", "guides/safe-loops-over-files"],
  "folders-for-the-year": ["commands/mkdir", "syntax/brace-expansion"],
  "hidden-config": ["commands/ls", "commands/cp", "guides/dotfiles"],
  "in-both-lists": ["commands/comm", "commands/sort", "syntax/process-substitution"],
  "intact-or-not": ["commands/sha256sum"],
  "key-refused": ["guides/ssh-keys", "commands/ssh", "guides/permissions", "howto/shortcuts-for-ssh"],
  "last-word": ["commands/awk", "guides/awk-step-by-step", "syntax/redirect-output"],
  "leap-year": ["syntax/arithmetic", "syntax/if", "syntax/regex-match", "syntax/exit-status"],
  "lines-in-total": ["commands/tail", "commands/wc", "syntax/glob", "syntax/pipe"],
  "log-rotation-broke": ["guides/read-logs", "commands/lsof", "commands/logrotate", "guides/processes-and-signals"],
  "longest-line": ["commands/awk", "guides/awk-step-by-step", "commands/sort"],
  "lost-changes": ["guides/debug-a-script", "commands/crontab", "commands/grep", "commands/sed"],
  "lower-case-names": ["syntax/string-operations", "syntax/for-loop", "commands/mv", "syntax/file-tests", "guides/safe-loops-over-files"],
  "mask-the-cards": ["commands/sed", "guides/regular-expressions", "guides/sed-step-by-step"],
  "merge-configs": ["syntax/associative-arrays", "syntax/arrays", "syntax/read-lines", "syntax/string-operations"],
  "middle-of-the-file": ["commands/sed", "commands/head", "commands/tail", "howto/show-line-number-n"],
  "missing-number": ["commands/cut", "commands/sort", "commands/comm", "commands/seq", "syntax/process-substitution"],
  "most-common-word": ["commands/tr", "commands/sort", "commands/uniq", "commands/head", "syntax/pipe"],
  "newest-file": ["commands/ls", "commands/head", "howto/newest-file"],
  "no-blank-lines": ["commands/grep", "commands/sed", "guides/regular-expressions"],
  "no-comments": ["commands/grep", "commands/sed", "guides/regular-expressions"],
  "one-file-from-the-archive": ["commands/tar", "guides/backups"],
  "only-in-the-first": ["commands/comm", "commands/sort", "syntax/process-substitution"],
  "only-the-pictures": ["syntax/glob", "commands/mv", "guides/filenames-with-spaces"],
  "orders-from-json": ["commands/jq", "guides/jq-step-by-step", "guides/read-csv-and-json"],
  "pack-without-cache": ["commands/tar", "guides/backups"],
  palindrome: ["syntax/string-operations", "commands/rev", "syntax/compare-strings", "syntax/command-substitution"],
  "password-check": ["commands/read", "syntax/string-operations", "syntax/compare-strings", "syntax/glob", "syntax/exit-status"],
  "port-already-taken": ["guides/website-is-down", "commands/ss", "commands/pgrep", "commands/pkill", "commands/curl"],
  "readable-by-everyone": ["commands/find", "commands/chmod", "guides/permissions"],
  "rename-photos": ["guides/safe-loops-over-files", "commands/find", "commands/date", "commands/mv", "syntax/associative-arrays", "commands/printf"],
  "report-is-wrong": ["commands/awk", "howto/variable-in-sed-or-awk", "guides/quoting", "guides/debug-a-script"],
  retry: ["syntax/for-loop", "syntax/exit-status", "syntax/positional-parameters", "commands/shift", "commands/sleep", "howto/try-again-when-it-fails"],
  "roman-numerals": ["syntax/arrays", "syntax/for-loop", "syntax/while-loop", "syntax/arithmetic", "syntax/regex-match"],
  "same-content": ["commands/find", "commands/sha256sum", "commands/sort", "commands/uniq", "howto/find-duplicate-files"],
  "script-wont-start": ["syntax/shebang", "commands/chmod", "guides/debug-a-script", "howto/windows-line-endings"],
  "site-says-forbidden": ["guides/website-is-down", "guides/permissions", "commands/curl", "commands/tail", "commands/chmod"],
  "skipped-files": ["guides/safe-loops-over-files", "guides/quoting", "syntax/glob", "commands/mv"],
  "slowest-requests": ["commands/sort", "commands/head", "syntax/pipe", "syntax/redirect-output"],
  "spaces-to-dashes": ["syntax/string-operations", "syntax/for-loop", "commands/mv", "guides/filenames-with-spaces"],
  "status-codes": ["commands/awk", "commands/sort", "commands/uniq", "syntax/pipe"],
  "sum-a-column": ["commands/awk", "guides/awk-step-by-step", "howto/sum-a-column"],
  "swap-the-columns": ["commands/sed", "guides/sed-step-by-step", "commands/awk", "guides/regular-expressions"],
  temperature: ["commands/bc", "commands/printf", "syntax/string-operations", "syntax/case", "syntax/regex-match"],
  "tic-tac-toe": ["syntax/arrays", "syntax/functions", "syntax/for-loop", "syntax/read-lines", "syntax/if"],
  "tidy-downloads": ["syntax/for-loop", "syntax/case", "syntax/file-tests", "commands/mkdir", "commands/mv", "guides/safe-loops-over-files"],
  "unique-in-order": ["commands/awk", "guides/awk-step-by-step"],
  "users-report": ["howto/list-all-users", "syntax/read-lines", "syntax/case", "commands/sort"],
  "wait-for-port": ["commands/nc", "syntax/while-loop", "commands/sleep", "syntax/special-variables", "howto/wait-until-a-port-answers"],
  "who-owns-what": ["commands/find", "commands/chown", "commands/sudo", "guides/permissions"],
  "wordcount-table": ["commands/grep", "commands/tr", "commands/sort", "commands/uniq", "syntax/positional-parameters", "syntax/pipe"],
  "wrong-host": ["guides/networking-basics", "commands/getent", "commands/curl", "guides/website-is-down"],
};

/** Focused starting points for challenges that bring earlier ideas together. */
const CHALLENGE_DOCS: Record<string, readonly string[]> = {
  "desk-ready": ["guides/first-ten-commands"],
  "incident-handover": ["guides/read-logs"],
  "clean-handover": ["guides/which-text-tool"],
  "filter-the-errors": ["guides/output-errors-and-pipes"],
  "quiet-night-job": ["guides/output-errors-and-pipes"],
  "desk-setup": ["guides/startup-files"],
  "release-check": ["guides/your-first-script"],
  "tidy-the-inbox": ["guides/safe-loops-over-files"],
  "stock-report": ["syntax/associative-arrays", "guides/read-csv-and-json"],
  "trustworthy-backup": ["guides/backups", "guides/strict-mode"],
  "photo-archive": ["guides/find-step-by-step", "guides/safe-loops-over-files"],
  "traffic-report": ["guides/awk-step-by-step", "guides/read-logs"],
  "runaway-service": ["guides/processes-and-signals"],
  "shared-project": ["guides/permissions", "guides/share-folders"],
  "disk-full": ["guides/disk-full"],
  "fix-the-config": ["guides/vim-basics"],
  "go-live": ["guides/ssh-keys", "guides/host-a-website"],
  "guess-the-number": ["syntax/while-loop", "syntax/compare-numbers"],
  "todo-list": ["guides/command-line-options", "syntax/read-lines"],
  "log-report": ["guides/awk-step-by-step", "syntax/getopts"],
  "rotate-the-backups": ["guides/backups", "syntax/trap"],
  "is-the-site-up": ["howto/is-the-website-up", "guides/cron"],
  "invoice-run": ["guides/read-csv-and-json", "syntax/string-operations"],
  "deploy-and-roll-back": ["commands/ln", "commands/cp", "syntax/functions"],
  "a-test-runner": ["guides/test-your-scripts"],
};

// These pages link to exercises as suggestions of what to try next, rather
// than teaching a skill needed by that exercise. They remain in the site's
// guides and in the existing post-solve links, but aren't prerequisites.
const BROAD_BACKLINKS = new Set([
  "guides/for-teachers", "guides/install-linux", "guides/learning-plan",
  "guides/open-a-terminal", "guides/what-is-linux", "guides/interview-questions",
  "guides/linux-certifications", "guides/project-ideas", "guides/bash-or-python",
  "howto/convert-pictures",
]);

const keyOf = (doc: LoadedDoc): string => `${doc.kind}/${doc.slug}`;
const isChallenge = (e: LoadedChallenge | LoadedPractice): e is LoadedChallenge => "module" in e.meta;

/** New ideas first, then prerequisites and the site's existing related pages. */
export function exerciseLearning(e: LoadedChallenge | LoadedPractice, docs: LoadedDoc[]): ExerciseLearning {
  const byKey = new Map(docs.map((doc) => [keyOf(doc), doc]));
  const seen = new Set<string>();
  const resources = (keys: readonly string[]): LearningResource[] => keys.flatMap((key) => {
    const doc = byKey.get(key);
    if (!doc || seen.has(doc.url)) return [];
    seen.add(doc.url);
    return [{
      title: doc.meta.title.replaceAll("`", ""),
      url: doc.url,
      description: doc.meta.description,
      ...(doc.meta.usage ? { usage: doc.meta.usage } : {}),
    }];
  });
  const concepts = (names: readonly string[]): string[] => names.flatMap((name) => CONCEPT_DOCS[name] ?? []);
  const primary = isChallenge(e)
    ? [...concepts(e.meta.introduces), ...(CHALLENGE_DOCS[e.meta.id] ?? [])]
    : PRACTICE_DOCS[e.meta.id] ?? [];
  const learn = resources(primary);
  const prerequisites = isChallenge(e) ? concepts(e.meta.reuses) : [];
  // Doc order must not depend on file-system traversal or a caller's array order.
  const related = docs.filter((doc) => doc.meta.exercises.includes(e.meta.id) && !BROAD_BACKLINKS.has(keyOf(doc)))
    .map(keyOf).sort((a, b) => a.localeCompare(b, "en"));
  return { learn, review: resources([...prerequisites, ...related]) };
}

/** Fail content checks/builds instead of silently leaving a learner without help. */
export function learningErrors(challenges: LoadedChallenge[], practice: LoadedPractice[], docs: LoadedDoc[]): string[] {
  const errors: string[] = [];
  const knownDocs = new Set(docs.map(keyOf));
  for (const [kind, registry] of [["concept", CONCEPT_DOCS], ["practice", PRACTICE_DOCS], ["challenge", CHALLENGE_DOCS]] as const) {
    for (const [name, refs] of Object.entries(registry)) {
      if (!refs.length) errors.push(`Learning resources: ${kind} "${name}" has no document references`);
      for (const ref of refs) {
        if (!knownDocs.has(ref)) errors.push(`Learning resources: ${kind} "${name}" links to missing document "${ref}"`);
      }
    }
  }
  for (const e of challenges) {
    for (const concept of new Set([...e.meta.introduces, ...e.meta.reuses])) {
      if (!Object.hasOwn(CONCEPT_DOCS, concept)) errors.push(`challenges/${e.folder}/challenge.md: no learning resource mapping for concept "${concept}"`);
    }
  }
  for (const e of practice) {
    if (!Object.hasOwn(PRACTICE_DOCS, e.meta.id)) errors.push(`${e.folder}/challenge.md: no learning resource mapping for practice "${e.meta.id}"`);
  }
  for (const [label, registry, exercises] of [["course", CHALLENGE_DOCS, challenges], ["practice", PRACTICE_DOCS, practice]] as const) {
    const ids = new Set(exercises.map((e) => e.meta.id));
    for (const id of Object.keys(registry)) {
      if (!ids.has(id)) errors.push(`Learning resources: ${label} mapping "${id}" has no exercise`);
    }
  }
  for (const e of [...challenges, ...practice]) {
    const { learn, review } = exerciseLearning(e, docs);
    if (learn.length + review.length === 0) errors.push(`${isChallenge(e) ? "challenges/" : ""}${e.folder}/challenge.md: no learning resources`);
  }
  return errors;
}
