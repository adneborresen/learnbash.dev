# Curriculum

The course specification: which challenge teaches what, in which order. How to write
one is in [authoring.md](authoring.md).

| Level | Parts |
|---|---|
| Foundations | 1 Find your way · 2 Investigate an incident · 3 Clean up a messy export · 4 Control input and output · 5 Make the shell work for you |
| Scripting | 6 First scripts · 7 Loops and functions · 8 Strings, numbers and lists · 9 Scripts you can trust |
| Power tools | 10 Many files · 11 Patterns, sed and awk · 12 Processes and jobs |
| Administration | 13 Users and permissions · 14 Links, archives and disk space · 15 Survive in vi · 16 Work on a server |
| Projects | 17 Build it yourself |

The titles and summaries learners see are in `src/content/parts.ts`. Exercises outside the course
(`practice/`) don't teach new ideas and have no fixed order.

## Principles

- **Parts.** The course is split into parts of about 10–15 challenges. Each part has one theme
  targets about an hour, and ends with a review challenge that introduces nothing new.
  Timing still needs testing with beginners.
- **One new idea per challenge.** The `introduces`/`reuses` fields only check prerequisites:
  nothing is used before an earlier challenge introduces it, and nothing is introduced twice.
  Whether a challenge really teaches one idea, and teaches it well, is a judgement made when
  writing it.
- **Practised, not mentioned.** An option that an explanation only mentions in passing (for
  example `grep -c`) is not listed in `introduces`. Later challenges can't count on it.
- **Ids never change.** They are in the URLs and in learners' saved progress. Challenges can
  move between positions and parts.
- **Every commit passes.** A new challenge is added together with the rewrite of the existing
  challenge it takes an idea from, plus its tests. Prerequisites aren't removed in one commit
  and added back in a later one.
- **Fresh machine.** Every challenge starts from a fresh machine in the home folder. Nothing
  carries over from the previous challenge.

## Checker rules

- **What a check can't prove.** It sees the final state, the answer box and what is running in
  the terminal, not which keys were pressed. It can't prove that someone used `less` or `nano`,
  pressed Ctrl+C, or ran a script with `./` rather than another way. The reference solution
  can use a non-interactive command (`cat`, `printf`).
- **Stuck terminal.** Only navigation and prompt-recovery checks require an idle foreground Bash.
  Saved notes may pass with nano open, and reading answers may pass with less open. The checker can see that a command is still running in the terminal
  (`ps … tpgid`, see challenge `find-your-desk`) and say so. A prompt that's back proves
  nothing, because every challenge starts at one: combine it with a real result.
- **Preserved inputs.** When the goal says inputs must stay unchanged, compare them against
  reference copies in `/run/learnbash/expected`. Check contents, not only that a file exists.
- **Format.** The goal says when order matters. Counted output accepts harmless horizontal
  spacing differences, but not missing, repeated or unknown records. Learner-written text
  permits an omitted final newline; extra blank lines and bytes are rejected. Preserved
  inputs are compared byte-for-byte. Numeric answers accept leading zeros. Duplicates stay
  unless the goal asks to remove them.
- **Reviews.** The three hints remind the learner of the outcome (what must exist, what must
  stay unchanged), without command names or syntax.

## Before part 1

The goal in look-around includes the orientation before solving: where to type, Enter,
terminal versus answer box, directory = folder, not typing the prompt, silent success,
Reset, and fresh machines. It asks the learner to practise pwd before ls.

## Part 1: Find your way and work with files

By the end the learner can move around, recover from a wrong turn, read files and
instructions, and safely create and change a small workspace.

† = existing challenge (some are rewritten so that the new challenges before them teach part
of what they used to).

| # | id: title | The one new idea | Check | Wrong results the checker must reject |
|---|---|---|---|---|
| 1 | look-around†: Look around | Where you are and what's there (`pwd`, `ls`) | answer | A folder name; part of the filename |
| 2 | find-your-desk†: Find your desk | Moving through folders with `cd` and relative paths | state | One folder too early; created the folder but stayed elsewhere |
| 3 | back-on-track: Back on track | Recovering with `..`, `~` and absolute paths | state | Still in the wrong branch; went home instead of to the destination |
| 4 | read-the-welcome-note: Read your first note | Reading a short file with `cat` | answer | The filename instead of the code; the outdated note |
| 5 | get-your-prompt-back: Get your prompt back | Cancelling a waiting command with Ctrl+C | answer | `^C`; text typed into the waiting command. While a command still waits, say so |
| 6 | read-the-memo†: Read the memo | Reading and searching a long file in `less` | answer | The old Wi-Fi password; the network name |
| 7 | ask-for-help: Ask the command | Finding an option with `--help` | answer | The message instead of its line number; numbering only nonempty lines |
| 8 | make-room: Make room | Creating a folder with `mkdir` | state | Wrong place; a file with that name |
| 9 | make-a-backup†: Make a backup | Copying files with `cp` | state | An original moved; only one of two copied |
| 10 | names-with-spaces: That name has spaces | Quotes keep a name with spaces together | state | The similarly named decoy copied; the copy missing |
| 11 | leave-a-note: Leave a note | Creating and editing a file in `nano` | state | Not saved; the correction missing or another line damaged |
| 12 | remove-the-junk: Remove the junk | Deleting a file with `rm` | state | Junk still there; an original invoice deleted |
| 13 | rename-and-clean†: Rename and clean up | Renaming and moving with `mv` | state | Copied instead of renamed; the draft deleted |
| 14 | the-interns-logs†: The intern's 300 logs | The shell expands `*` into matching names | state | The notes moved too; some logs left behind |
| 15 | desk-ready: Review: prepare the handover | Nothing new | state | The template moved instead of copied; wrong note; protected draft missing |

Notes:
- **back-on-track:** the destination differs from the home folder, so the untouched start
  fails. It guides the learner into a wrong turn but accepts reaching the destination directly.
- **get-your-prompt-back:** the learner runs `cat` without a filename, gets out, then reads a
  recovery code from a file. Ctrl+D also ends `cat` and is accepted; the hints teach Ctrl+C.
- **leave-a-note:** create a short note, then change one line. It checks the saved contents.
  `nano` uses the Ctrl+O and Ctrl+X buttons on the phone key bar. Physical-phone validation remains a separate check.
- **ask-for-help:** use `cat --help` to discover `-n`; number all lines, including blanks.
  Its help still scrolls on a phone, so teach terminal scrollback in the goal. A correct
  answer obtained by counting manually also passes.
- **Phone controls:** Ctrl+O and Ctrl+X are on the key bar. Saving in nano requires Ctrl+O,
  then Enter to confirm the filename. Browser tests exercise actual save/edit/exit input;
  physical-phone testing is a separate validation, not implied by emulation.
- **Reviews:** desk-ready has a quoted template name, one correction, three logs to move,
  one junk file to remove, and two protected originals. No command hints.
- `touch` waits until timestamps matter. Files are created with the editor here and with
  redirection in part 2.

## Part 2: Investigate an incident

One checkout outage: recover a missing server inventory, inspect the incident evidence,
count and rank it, save the findings, then rehearse a local recovery. The helper does not
deploy a real site. Every exercise independently supplies the required files.

Shared deterministic evidence (consistency checked in tests):

- `logs/app.log`: 500 newline-terminated records, 71 uppercase ERROR lines, 39 lowercase
  error mentions in WARN records; opening status OPEN, final status INVESTIGATING.
- `incident/web-06.log`: the same application evidence; other server logs include ERROR 500
  and a 503 ms warning as decoys.
- `access.log`: 88 requests, with visitor totals 40, 25, 12, 9 and 2. The 25-request visitor
  has the longest consecutive run; the 40-request visitor is the real leader.
- `visit-counts.txt` in top-visitor: unpadded counts, so reverse text sorting gives a
  different answer from numeric ranking. GNU uniq's alignment spaces can otherwise hide
  this distinction for small counts.

| # | id: title | The one new idea | Check | Wrong results the checker must reject |
|---|---|---|---|---|
| 1 | lost-spreadsheet†: The lost spreadsheet | Finding files by name with `find` | state | The draft or previous-year inventory copied; the original moved |
| 2 | first-and-last-lines: Read the beginning and end | Parts of a file with `head` and `tail` | answer | The first status instead of the last; an earlier run's result |
| 3 | which-log-broke†: Which log broke? | Searching inside files with `grep` | answer | The log with ERROR 500; the message instead of the filename |
| 4 | count-the-lines: How long is this log? | Counting lines with `wc -l` | answer | Word count; byte count |
| 5 | how-many-errors†: How many errors? | A pipe sends output into another command | answer | All lines counted; lowercase "error" included |
| 6 | save-the-evidence: Save the evidence | Saving output to a file with `>` | state | Printed but not saved; the source log overwritten |
| 7 | say-it-clearly: Write a status message | Printing text with `echo` | state | The filename as the contents; the wrong path |
| 8 | write-the-report†: Write the report | Appending to the supplied report with `>>` | state | Only the last line left after `>`; the last line added twice |
| 9 | put-lines-in-order: Put matching lines together | `sort` puts identical lines next to each other | state | Duplicates removed; the source overwritten |
| 10 | count-repeat-visits: Count repeat visits | Counting neighbouring repeats with `uniq -c` | state | Separate counts for the same address; addresses without counts |
| 11 | top-visitor†: Top visitor | Ranking numbers, largest first (`sort -nr`) | answer | Reverse text order; the least frequent address |
| 12 | read-the-permissions: Who can do what? | Reading the permissions in `ls -l` | answer | A script others can write; one the owner can't run |
| 13 | run-the-helper: Run the helper | Running a program in the current folder with `./` | state | The script read but not run; an empty result file |
| 14 | permission-denied†: Permission denied | Adding a permission with `chmod u+x` | state | Write access for everyone; the output without the permission |
| 15 | incident-handover: Review: hand over the incident | Nothing new | state | Non-error lines included; wrong counts or ranking |

Notes:
- The old `sort | uniq -c | sort -rn | head` jump is now three steps: put identical lines
  together, count each group from the raw input, then rank a supplied unpadded count table.
  `head` is already known from challenge 2. The final review assembles the full pipeline.
- **say-it-clearly** comes after `>` because its check needs a saved file.
- **run-the-helper:** the script is executable from the start, so running a program comes
  before working out why it's refused. The next challenge uses the same helper with owner
  execute permission missing.
- **write-the-report:** starts with the error records already saved. Append one footer;
  preserve source order and the source log. Rebuilding the correct report also passes.
- **incident-handover:** requires ordered error evidence with one footer and a complete
  numeric visitor ranking; both original logs stay unchanged.
- All repeated source generators remain self-contained in setup.sh. Consistency tests guard
  against drift without introducing an image helper or a content-loader dependency.

## Parts 3 to 17

Folder numbers from part 3 on are the part number and two digits (`301-spot-the-change`,
`1204-it-wont-listen`). The **introduces** column is exact: later challenges name these in
`reuses`, so an author who needs a different name changes it here too. Every part ends with a
review that introduces nothing.

Something may only be *required* once it has been introduced. An explanation may mention what
comes later ("part 9 shows how a script can stop by itself").

### Part 3: Clean up a messy export (`clean-export`)

Simple text tables with a stated separator, not general CSV: a shop's product and order exports.

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 301 | spot-the-change: What changed? | Comparing two versions with `diff` | diff | answer | The old value; an unchanged line |
| 302 | skip-the-header: Skip the header | From a line onwards with `tail -n +2` | tail -n + | state | Header still there; first record lost |
| 303 | pick-a-field: Keep the useful column | Fields with `cut -d -f` | cut | state | The wrong field; separator kept |
| 304 | match-literal-text: Exactly that text | Literal search `grep -F` (a `.` or `*` in a pattern matches more) | grep -F | answer | The count of the pattern search |
| 305 | match-the-whole-line: Start and end | Anchors `^` and `$` | ^ $ | state | Matches in the middle of a line |
| 306 | drop-the-noise: Keep everything else | `grep -v` | grep -v | state | Only the noise; the source changed |
| 307 | normalise-case: One way to write it | `tr` | tr | state | Only some changed; characters lost |
| 308 | correct-the-label: Correct the label | `sed 's/…/…/'` and `g` | sed s | state | Only the first on each line; a decoy changed |
| 309 | rank-the-rows: Sort by a column | `sort -t -k`, values like 9, 12 and 100 so text order is visibly wrong | sort -k | state | Text order; wrong column |
| 310 | one-entry-each: One entry each | Distinct values with `sort -u` | sort -u | state | Counts included; an entry lost |
| 311 | either-status: Either status | Alternatives with `grep -E 'a\|b'` | grep -E | answer | Only one of the two; a decoy counted |
| 312 | clean-handover: Review: deliver a clean export | Nothing new | – | state | Header, noise, duplicates or old labels left |

### Part 4: Control input and output (`streams`)

A nightly job (`~/nightly.sh` or similar, supplied and executable) that prints both results and errors.

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 401 | two-kinds-of-output: Two kinds of output | Errors come on a second stream: `2>` | 2> | state | Results in the error file; `>` used |
| 402 | throw-it-away: Throw it away | `/dev/null` | /dev/null | state | Errors kept; results thrown away |
| 403 | everything-in-one-log: Everything in one log | `> file 2>&1` and why the order matters (`&>` mentioned) | 2>&1 | state | Order swapped; one stream only |
| 404 | filter-the-errors: Search the errors too | A pipe only carries normal output; `2>&1 \|` | – | answer | The count without the errors |
| 405 | feed-a-file: Feed it a file | `<`: input from a file (tools that only read input, such as `tr`) | < | state | Source overwritten |
| 406 | watch-and-keep: Watch and keep | `tee`, `tee -a` | tee | state | Nothing saved; old log lost |
| 407 | several-lines-at-once: Several lines at once | Here-document `<<'EOF'` | << | state | Lines missing; `$` text changed |
| 408 | one-line-of-input: One line of input | Here-string `<<<` | <<< | answer | A file name processed instead of the text |
| 409 | compare-without-files: Compare without extra files | `<(…)` | <( ) | answer | Unsorted comparison; leftover files |
| 410 | group-the-output: One destination for all | `{ …; } > file` | { } | state | Only the last command saved |
| 411 | quiet-night-job: Review: a quiet night job | Nothing new | – | state | Streams mixed up; previous log lost |

### Part 5: Make the shell work for you (`your-shell`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 501 | remember-a-value: Remember a value | `name=value` (no spaces) and `$name` | variables | state | The literal `$name` saved |
| 502 | keep-it-together: Keep it together | `"$name"`: expansions are split at spaces unless quoted | quoted variables | state | Pieces of the name created |
| 503 | use-a-result: Use a result | `$(…)` | $( ) | state | The command's text instead of its result |
| 504 | count-with-the-shell: Let the shell count | `$(( ))` | $(( )) | answer | Text joined instead of added |
| 505 | pass-it-on: Pass it on | `export`: programs you start only see exported variables | export | state | Set but not exported |
| 506 | make-a-set: Make a whole set | `{a,b}` and `{01..12}` | { , } | state | Missing or extra folders; a folder named `{01..12}` |
| 507 | match-one-character: Match one character | `?` and `[…]` in file names | ? [ ] | state | Too many files moved |
| 508 | which-one-runs: Which one runs? | `type`: built-in, alias or program | type | answer | The alias's name; another copy's path |
| 509 | find-your-own-commands: Your own commands | `PATH` and `~/bin` | PATH | state | Only works with a full path; PATH replaced |
| 510 | a-shorter-name: A shorter name | `alias` in `~/.bashrc` | alias, .bashrc | state | Only in this shell; `.bashrc` overwritten |
| 511 | that-command-again: That command again | `history` and Ctrl+R | history | answer | A similar older command's value |
| 512 | read-the-manual: Read the manual | `man`: sections, searching with `/` | man | answer | A neighbouring option |
| 513 | desk-setup: Review: settle in | Nothing new | – | state | Not permanent; original settings lost |

### Part 6: Write your first scripts (`first-scripts`)

From here on the page's own editor is available (`edit:`), next to `nano`.

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 601 | save-your-commands: Save your commands | A script: `#!/bin/bash`, commands, `chmod`, run | #! | state | Not executable; no `#!` line |
| 602 | greet-by-name: Tell it what to do | `$1`, `$2` | $1 | state | Fixed text; breaks on a name with spaces |
| 603 | every-argument: Take any number | `"$@"` and `$#` | $@, $# | state | Only the first; splits names with spaces |
| 604 | did-it-work: Did it work? | The exit status `$?` | $? | answer | The output; the status of a later command |
| 605 | and-or: Only if it worked | `&&` and `\|\|` | &&, \|\| | state | Runs both; runs the wrong one |
| 606 | only-if: Ask before you act | `if command; then …; fi` | if | state | Always acts |
| 607 | otherwise: Otherwise | `else` and `elif` | else | state | One case missing |
| 608 | is-it-there: Is it there? | `[ -f ]`, `[ -d ]`, `!` | [ ] | state | Folder accepted as a file |
| 609 | compare-words: Compare words | `[[ $a == b ]]`, `-z` | [[ ]] | state | Empty input accepted |
| 610 | compare-numbers: Compare numbers | `(( ))` and `-lt` (text comparison gets 9 and 10 wrong) | (( )) | state | 9 treated as more than 10; wrong at the limit |
| 611 | say-when-it-fails: Say when it fails | `exit 1` and messages with `>&2` | exit, >&2 | state | Exit 0 on failure; message on normal output |
| 612 | ask-the-user: Ask the user | `read -r -p` | read | state | Backslash or spaces lost |
| 613 | choose-a-path: Choose a path | `case` | case | state | Unknown word accepted |
| 614 | release-check: Review: release check | Nothing new | – | state | A missing file ignored; exit status always 0 |

### Part 7: Repeat work with loops and functions (`loops-functions`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 701 | once-for-each: Once for each | `for name in …` | for | state | Only the last; all in one go |
| 702 | every-file: For every file | `for f in *.txt` with `"$f"`; no matches | for over files | state | Breaks on spaces; acts on a file named `*.txt` |
| 703 | count-to-ten: Count to ten | `for ((i = 1; i <= n; i++))` (`{1..$n}` doesn't work) | for (( )) | state | One too few or too many |
| 704 | until-it-works: Until it works | `while` and `until` with a limit | while | state | Gives up too early; never stops |
| 705 | line-by-line: Line by line | `while IFS= read -r line; do … done < file` | while read | state | Leading spaces or backslashes lost; last line without newline lost |
| 706 | skip-and-stop: Skip and stop | `continue` and `break` | continue, break | state | Stops at the first skip |
| 707 | rename-them-all: Rename them all | `${f%.txt}` | ${ %} | state | Double extensions; other files renamed |
| 708 | name-a-task: Name a task | Functions | functions | state | Runs before it is defined; repeated code |
| 709 | function-inputs: What a function knows | A function's own `$1`, and `local` | local | state | The caller's variable changed |
| 710 | function-answers: What a function answers | `return` for yes/no, output for text | return | state | Text used as status |
| 711 | loop-as-a-stage: A loop in a pipeline | `done \| sort`, `done > file` | done > | state | Only the last line saved |
| 712 | tidy-the-inbox: Review: tidy the inbox | Nothing new | – | state | A file lost to a name clash; spaces break it |

### Part 8: Strings, numbers and lists (`data-in-bash`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 801 | a-sensible-default: A sensible default | `${1:-value}` | ${ :-} | state | Default always used; empty not handled |
| 802 | parts-of-a-path: Parts of a path | `${p##*/}`, `${p%/*}` | ${ ##} | state | Wrong with several dots or slashes |
| 803 | replace-in-place: Replace in a value | `${v//old/new}` | ${ //} | state | Only the first replaced |
| 804 | pieces-of-text: Pieces of text | `${#v}`, `${v:0:3}` | ${#} | state | Off by one |
| 805 | shout-or-whisper: Upper and lower | `${v^^}`, `${v,,}` | ${ ^^} | state | Only the first letter |
| 806 | neat-columns: Neat columns | `printf '%-10s %5d\n'` | printf | state | Columns not aligned |
| 807 | beyond-whole-numbers: Beyond whole numbers | Bash only has whole numbers; `bc` | bc | state | Rounded down |
| 808 | a-list: A list | Arrays: `a=(…)`, `"${a[@]}"`, `${#a[@]}` | arrays | state | Items with spaces split |
| 809 | grow-the-list: Grow the list | `a+=(…)` | += | state | The list replaced; text appended |
| 810 | lines-into-a-list: Lines into a list | `mapfile -t` | mapfile | state | Newlines kept; words instead of lines |
| 811 | split-the-record: Split the record | `IFS=, read -r a b c` | IFS | state | IFS changed for the rest; empty field lost |
| 812 | look-it-up: Look it up | `declare -A` | declare -A | state | Wrong code for an unknown key |
| 813 | stock-report: Review: stock report | Nothing new | – | state | Unknown item, empty stock or spaces mishandled |

### Part 9: Scripts you can trust (`robust-scripts`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 901 | it-carried-on: It just carried on | A script goes on after a failure; `cd … \|\| exit 1` | \|\| exit | state | Files deleted in the wrong folder |
| 902 | stop-at-the-first-error: Stop at the first error | `set -e`, and where it doesn't stop | set -e | state | Carries on; stops on an expected failure |
| 903 | a-name-that-isnt-set: A name that isn't set | `set -u` (the `rm -rf "$DIR/"` accident) | set -u | state | Runs with an empty name |
| 904 | failure-in-the-middle: Failure in the middle | `set -o pipefail` | pipefail | state | Reports success with half the data |
| 905 | a-private-scratch-file: A private scratch file | `mktemp` | mktemp | state | Fixed name in /tmp; two runs collide |
| 906 | clean-up-after-yourself: Clean up after yourself | `trap … EXIT` | trap | state | Leftovers after a failure |
| 907 | how-do-i-use-this: How do I use this? | Checking arguments and a usage message (status 2) | usage message | state | Runs without arguments |
| 908 | options-like-the-pros: Options like the pros | `getopts` | getopts | state | Order of options matters; unknown option ignored |
| 909 | names-that-bite: Names that bite | Names starting with `-`: `--` and `./*` | -- | state | A file name taken as an option |
| 910 | watch-it-think: Watch it think | `bash -x` | bash -x | state | The symptom patched, not the cause |
| 911 | spot-the-typo: Spot the typo | Reading syntax errors; `bash -n` | bash -n | state | One of several errors left |
| 912 | safe-to-repeat: Safe to run twice | `mkdir -p`, `grep -q … \|\| echo … >>` | mkdir -p, grep -q | state | A duplicate line on the second run |
| 913 | one-at-a-time: One at a time | `flock` | flock | state | Two run at once |
| 914 | prove-it: Prove it works | `source` a script and test its functions | source | state | A test that always passes |
| 915 | trustworthy-backup: Review: a backup to trust | Nothing new | – | state | Half a backup kept; bad arguments accepted |

### Part 10: Find and process many files (`many-files`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1001 | the-right-kind: The right kind | `find -type f`, `-iname` | find -type | answer | Folders counted |
| 1002 | the-big-ones: The big ones | `find -size +…` | find -size | state | The rounding of `-size` (1M) ignored |
| 1003 | changed-lately: Changed lately | `find -mtime`, `-newer` | find -mtime | state | Older files included |
| 1004 | but-not-those: But not those | `!`, `-maxdepth`, `-prune` | find ! | state | Files in the skipped folder included |
| 1005 | search-every-folder: Search every folder | `grep -r`, `-l`, `--include` | grep -r | answer | A match in another kind of file |
| 1006 | do-it-to-each: Do it to each | `find -exec … {} +` and `\;` | find -exec | state | Folders changed too |
| 1007 | clear-out-the-old: Clear out the old | `find … -delete`; print first, order matters | find -delete | state | Everything deleted |
| 1008 | hand-over-the-names: Hand over the names | `xargs` | xargs | state | Names treated as input text |
| 1009 | awkward-names: Awkward names | `-print0 \| xargs -0` | xargs -0 | state | Names with spaces split |
| 1010 | a-careful-loop: A careful loop | `while IFS= read -r -d ''` | read -d | state | Newline or spaces in names break it |
| 1011 | every-folder-down: Every folder down | `shopt -s globstar nullglob` | shopt | state | Only one level |
| 1012 | photo-archive: Review: the photo archive | Nothing new | – | state | A photo lost, overwritten or in the wrong year |

### Part 11: Patterns, sed and awk (`regex-sed-awk`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1101 | any-digit: Any digit | `.` and `[0-9]` in patterns | [0-9] | answer | A letter matched |
| 1102 | how-many-times: How many times | `*`, `+`, `?`, `{n}` | quantifiers | state | Too short or too long matched |
| 1103 | just-the-match: Just the match | `grep -o` | grep -o | state | Whole lines |
| 1104 | whole-words: Whole words | `grep -w`, `\b` | grep -w | answer | Parts of longer words |
| 1105 | edit-the-file-itself: Edit the file itself | `sed -i.bak` | sed -i | state | No backup; a decoy changed |
| 1106 | only-some-lines: Only some lines | sed addresses: `/x/d`, `2,5p` with `-n` | sed addresses | state | Too many lines removed |
| 1107 | rearrange: Rearrange | Groups: `sed -E 's/(…)(…)/\2\1/'` | groups | state | Dates half converted |
| 1108 | pick-a-word: Pick a word | `awk '{ print $2 }'` | awk | state | Broken by repeated spaces (`cut`) |
| 1109 | rows-that-match: Rows that match | awk conditions and `-F` | awk -F | state | Text comparison instead of numbers |
| 1110 | add-it-up: Add it up | awk totals with `END` | END | answer | The header counted; the last value |
| 1111 | totals-per-name: Totals per name | awk arrays | awk arrays | state | One total for all |
| 1112 | a-tidy-report: A tidy report | `BEGIN`, `NR` and awk's `printf` | BEGIN | state | Header missing; not aligned |
| 1113 | pass-a-value: Pass a value in | `awk -v` | awk -v | state | The shell variable's name matched as text |
| 1114 | traffic-report: Review: traffic report | Nothing new | – | state | Bots, errors or bytes miscounted |

### Part 12: Processes and jobs (`processes`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1201 | what-is-running: What is running? | `ps aux`, `ps -ef` | ps | answer | The `grep` process itself |
| 1202 | find-the-process: Find the process | `pgrep -a`, `pgrep -f` | pgrep | answer | A similarly named process |
| 1203 | ask-it-to-stop: Ask it to stop | `kill` (TERM) lets it clean up | kill | state | Killed without clean-up |
| 1204 | it-wont-listen: It won't listen | `kill -KILL` when TERM is ignored | kill -KILL | state | The wrong process killed |
| 1205 | in-the-background: In the background | `&` and `jobs` | &, jobs | state | Finished instead of running |
| 1206 | pause-and-resume: Pause and resume | Ctrl+Z, `bg`, `fg` | Ctrl+Z, bg, fg | state | Still stopped |
| 1207 | wait-for-it: Wait for it | `$!` and `wait` in a script | wait | state | Reports before the work is done |
| 1208 | keep-it-running: Keep it running | `nohup`: survives closing the terminal | nohup | state | Ends with the terminal; output lost |
| 1209 | who-is-hungry: Who is hungry? | `top`, `ps --sort` | top | answer | Most memory instead of most CPU |
| 1210 | time-limit: A time limit | `timeout` | timeout | state | Waits for ever; hides the failure |
| 1211 | stop-gracefully: Stop gracefully | `trap … TERM INT` in a script | trap signals | state | Leaves its work half done |
| 1212 | who-has-the-file: Who has the file? | `lsof` | lsof | answer | A process that only had it open earlier |
| 1213 | runaway-service: Review: the runaway service | Nothing new | – | state | The healthy one stopped too |

### Part 13: Users, groups and permissions (`users-permissions`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1301 | permissions-in-numbers: Permissions in numbers | `chmod 640` | chmod octal | state | Readable by others |
| 1302 | a-locked-folder: A locked folder | What r, w and x mean for a folder | folder permissions | state | Everything opened up (777) |
| 1303 | who-am-i: Who am I here? | `id` and `groups` | id | answer | The user's name instead of the group |
| 1304 | borrowed-powers: Borrowed powers | `sudo` for one command (`sudo echo > file` fails) | sudo | state | Permissions loosened instead |
| 1305 | change-the-owner: Change the owner | `chown user:group`, `-R` | chown | state | Group left; the folder but not its files |
| 1306 | the-user-list: The user list | `/etc/passwd` and `getent` | /etc/passwd | answer | A system account counted |
| 1307 | a-new-colleague: A new colleague | `useradd -m`, `usermod -aG` | useradd, usermod | state | Other groups lost (`-G` without `-a`) |
| 1308 | the-default-permissions: The default permissions | `umask` | umask | state | Only the existing file fixed |
| 1309 | the-team-folder: The team folder | setgid on a folder: `chmod g+s` | setgid | state | New files get the wrong group |
| 1310 | as-someone-else: As someone else | `sudo -u` to test what another user can do | sudo -u | answer | What root can do |
| 1311 | shared-project: Review: a shared project | Nothing new | – | state | Others can read; new files not shared |

### Part 14: Links, archives and disk space (`storage`)

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1401 | a-shortcut: A shortcut | `ln -s` | ln -s | state | A copy; a link with a wrong relative path |
| 1402 | the-broken-link: The broken link | `readlink`, `find -xtype l` | readlink | state | The healthy link replaced |
| 1403 | two-names-one-file: Two names, one file | Hard links and `ls -i` | ln, inode | answer | A copy with the same contents |
| 1404 | how-full-is-it: How full is it? | `df -h` | df | answer | Another file system |
| 1405 | what-takes-the-space: What takes the space? | `du -sh`, `sort -h` | du, sort -h | answer | The largest number without its unit |
| 1406 | pack-it-up: Pack it up | `tar -czf` | tar -c | state | Absolute paths; not compressed |
| 1407 | look-before-you-unpack: Look before you unpack | `tar -tzf`, `-xzf -C` | tar -x | state | Unpacked over existing files |
| 1408 | squeeze-the-logs: Squeeze the logs | `gzip`, `zcat`, `zgrep` | gzip | state | The current log compressed too |
| 1409 | is-it-intact: Is it intact? | `sha256sum -c` | sha256sum | answer | An undamaged file |
| 1410 | an-exact-copy: An exact copy | `rsync -a`, `-n`, `--delete`, trailing slash | rsync | state | One folder too deep; old files left |
| 1411 | disk-full: Review: the disk is full | Nothing new | – | state | Something needed deleted |

### Part 15: Survive in vi (`vi`)

BusyBox `vi` on this machine; only teach what also works in vim. The harness can't press
keys one by one: solutions send them to vi through a pipe or edit with sed, and
`tests/course-interactions.test.ts` proves the keys that a learner types.

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1501 | get-me-out: Get me out of here | Modes, Esc and `:q!` | :q! | answer | The file changed; vi still open |
| 1502 | write-something: Write something | `i`, Esc, `:wq` | :wq | state | Not saved; `:wq` typed into the text |
| 1503 | move-and-delete: Move and delete | `dd`, `x`, `u`, `G`, `gg` | dd | state | The wrong line gone |
| 1504 | find-and-replace: Find and replace | `/`, `n`, `:%s/a/b/g` | :%s | state | Only the first per line |
| 1505 | fix-the-config: Review: fix the config | Nothing new | – | state | Another setting changed |

### Part 16: Work on a server (`servers`)

The machine has no internet. `host_names` gives it other names (`web01`), and small web and SSH
servers run on it, so `curl http://web01/` and `ssh web01` work.

| # | id: title | The one new idea | introduces | Check | Wrong results to reject |
|---|---|---|---|---|---|
| 1601 | where-things-live: Where things live | `/etc`, `/var/log`, `/usr/bin`, `/tmp` | file system layout | answer | A file with the same name elsewhere |
| 1602 | follow-the-log: Follow the log | `tail -f` (`-F`) | tail -f | answer | An older event |
| 1603 | what-time-is-it: What time is it? | `date +…`, `-d`, time zones | date | state | Day and month swapped |
| 1604 | every-night-at-three: Every night at three | `crontab` and its five fields | crontab | state | Minute and hour swapped |
| 1605 | works-here-not-there: Works here, not in cron | cron's bare environment: full paths, output to a log | cron environment | state | Still depends on the folder or PATH |
| 1606 | is-anybody-listening: Is anybody listening? | Ports and `ss -ltnp` | ss | answer | A port open only for a client |
| 1607 | ask-the-server: Ask the server | `curl`, `-sS`, `-o` | curl | state | The error page saved |
| 1608 | did-it-answer: Did it really answer? | Status codes: `-f`, `-w '%{http_code}'` | curl -w | state | 404 or 503 counted as fine |
| 1609 | names-and-addresses: Names and addresses | `/etc/hosts` and `getent hosts` | /etc/hosts | state | Other names lost |
| 1610 | read-the-json: Read the JSON | `jq .field` and `-r` | jq | answer | The quotes included; a neighbouring field |
| 1611 | pick-from-the-json: Pick from the JSON | `jq '.[] \| select(…)'` | jq select | state | All entries; wrong comparison |
| 1612 | your-own-key: Your own key | `ssh-keygen`, private and public | ssh-keygen | state | The private key readable by others or handed out |
| 1613 | log-in-with-a-key: Log in with a key | `ssh`, `ssh-copy-id` or `authorized_keys` | ssh | state | Loose permissions; wrong user |
| 1614 | copy-across: Copy across | `scp`, `rsync` over SSH | scp | state | Copied to a file named `web01` |
| 1615 | a-name-for-the-server: A name for the server | `~/.ssh/config` | .ssh/config | state | Only works with options typed |
| 1616 | go-live: Review: go live | Nothing new | – | state | Deployed but not checked; old version still served |

### Part 17: Build it yourself (`projects`)

Longer specifications. The checker tries the script with inputs the text doesn't list.

| # | id: title | What it brings together |
|---|---|---|
| 1701 | guess-the-number: Guess the number | Input, comparison, loops |
| 1702 | todo-list: A to-do list | Arguments, `case`, files, exit codes |
| 1703 | log-report: Log report | awk, sorting, `printf`, options |
| 1704 | rotate-the-backups: Rotate the backups | tar, dates, keeping the last N, cleaning up |
| 1705 | is-the-site-up: Is the site up? | curl, status codes, remembering state |
| 1706 | invoice-run: The invoice run | Templates, records, totals, awkward names |
| 1707 | deploy-and-roll-back: Deploy and roll back | Links, checks, failure half-way |
| 1708 | a-test-runner: A test runner | Functions, subshells, status, summary |

## Keeping the order right

- **Exit status before `if`:** success and failure, `&&` and `||`, then `if`.
- **Robust scripts:** first let learners see a script carry on after a failure, then handle
  failures explicitly, then introduce `set -e`, `set -u` and `pipefail` one at a time, each with
  examples of what it doesn't catch (`-e` doesn't stop after a failing `if` condition, or
  a failing command in an `&&`/`||` list other than the last).
- **Shell rules deepen in stages:** basic quoting in part 1, redirection in part 2, literal
  text versus patterns in part 3, variables and quoting expansions in part 5; variables and
  command substitution before `find -exec` and `xargs`. Safe filename handling before `xargs`.
- **`awk`** comes after variables and conditions, clearly separated from Bash syntax.
- **Projects throughout:** every part ends with a review; later ones get longer and less
  specified.
