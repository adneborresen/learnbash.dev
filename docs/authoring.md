# Writing content

- [Course challenges](#course-challenges): `challenges/`, one new idea each, in a fixed order
- [Practice exercises](#practice-exercises): `practice/`, outside the course
- [Documents](#documents): `content/`, the reference and the guides
- [Style](#style)

## Course challenges

Each challenge is one folder in `challenges/`. The site discovers the folder automatically;
new concepts also need learning resources, as described below.

```
challenges/
  06-read-the-memo/
    challenge.md      metadata + the text learners read
    setup.sh          prepares the VM (runs as root before the learner gets the prompt)
    check.sh          decides pass/fail (runs as root when the learner presses Check)
    solution.sh       the reference solution, typed into the learner's shell by the tests
    accepted/         optional alternative solutions; every one MUST pass
      absolute-path.sh
      absolute-path.answer
    wrong/            common wrong attempts; every one MUST fail the checker
      outdated-password.sh
      outdated-password.answer
```

The folder name is `NN-id`: `NN` is the position in the course (two to four digits; gaps are
fine) and `id` must match the `id` in the front matter. From part 3 on the number is the part and
two digits (`301`, `1204`). A part's challenges are numbered together. Which
challenge goes where is planned in [curriculum.md](curriculum.md).

### challenge.md

```markdown
---
id: read-the-memo
title: Read the memo
module: find-your-way             # the part (an id from src/content/parts.ts)
concept: Reading files            # the ONE new idea
introduces: [less]           # commands/syntax first taught here
reuses: [cat, ls]                  # must be introduced by an earlier challenge
check: answer                     # "state" (inspect the VM) or "answer" (answer box)
answer_label: Wi-Fi password      # answer challenges only
expected_answer: correct-horse    # answer challenges only (used by the tests)
edit: [greet.sh]                  # optional: files the page's own editor offers
show_solution: false              # optional: don't show solution.sh once solved, because it
                                  # isn't what the challenge teaches (cat instead of less)
other_ways:                       # optional: attempts from accepted/ to show after the solution,
  with-awk: awk does both steps at once.  # with what is different or better about them
---

## Story
A short scenario.

## Goal
One clear goal.

## Hint 1
A vague nudge.

## Hint 2
Which command to use.

## Hint 3
Nearly the full syntax.

## Explanation
Teach the concept properly. Shown after the challenge is solved.
```

All six `##` sections are required, in this order. Markdown is supported (code blocks, tables,
`<kbd>`). The validator also checks that `reuses` only names things an earlier challenge
`introduces`, to catch declared prerequisite mistakes. Teaching one idea at a time still requires a human review.

### Help before the challenge

Every course and practice exercise has a **Before you try** section above its goal. It links to
the site's lessons and reference pages, with a short description of each. Links open in a new
tab so reading a lesson does not replace the challenge's running terminal. Help is available
before solving, without using a hint, and is included in the built HTML.

`scripts/lib/exercise-learning.ts` maps course `introduces` and `reuses` to documents. New
concepts appear first; reused concepts and related pages sit under **Review and related help**.
For a project with no new concepts, its resources are shown directly. Practice exercises have
their own curated mappings because learners can attempt them in any order. A document's
`exercises` list also contributes related help.

The first four primary resources are visible; longer lists expand under **More learning resources**
so the goal stays easy to reach on a phone.

When adding a concept or practice exercise, add its resources there. Choose pages that explain
the commands and syntax needed for the goal, and keep the most useful introduction first.
`npm run check:content` and the site build reject missing mappings or missing target pages.
The explanation and solution still stay hidden until the exercise is solved.

**Accuracy:** if you are not 100% sure a statement is true for Bash/GNU tools in general, mark it
with an HTML comment right next to it. It is hidden from learners and listed by
`npm run todo-review` for an expert to check:

```markdown
`sort` orders uppercase before lowercase here. <!-- TODO-REVIEW: true for all locales? -->
```

The same works anywhere in the project: start a comment with the marker (after `#` in
scripts and config files, after `//` in code).

**Line endings:** save challenge Markdown and shell scripts as UTF-8 with LF line endings,
including on Windows. The content tests reject carriage returns in challenge sources.

### The environment

The VM runs Alpine Linux with **GNU** bash 5, coreutils, findutils, grep, sed, gawk and less (not
BusyBox), so commands and flags behave like on Ubuntu/Debian. `tests/env.test.ts` enforces this.
One difference to keep in mind: there are no locales, so `sort` and `[a-z]` ranges use plain byte
order (like `LC_ALL=C`). Avoid challenge data where the locale would change the answer.

The learner is user `learner` (home `/home/learner`), with an Ubuntu-like `~/.bashrc` (coloured
`ls`/`grep`). There is no network except the machine itself.

Also installed: `tar`, `gzip`, `patch`, `bc`, `jq`, `rsync`, `curl`, `ssh`/`scp`/`ssh-keygen`, `ss`,
`lsof`, `flock`, `column`, `useradd` and friends, `crontab`, `man` (with pages for most of these),
`tree`, `nano`, `tmux`, `xz`, `tput` and BusyBox's `vi`. Not installed: `git`, `python`, `vim`, `systemctl`, `apt`.
`sudo` refuses unless setup calls `allow_sudo`. About 12 MB is free in the home folder and 10 MB in `/tmp`.

### setup.sh

```bash
# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh     # set -eu, umask 022, $LEARNER_HOME, fix_owner
cd "$LEARNER_HOME" || exit 1
mkdir -p logs
printf 'ERROR 503\n' > logs/app.log
fix_owner                                    # give the files to the learner
```

- Runs as root from a pristine VM on every start and Reset, so it never needs to clean up.
- Must be **deterministic**: the same files every time (the tests verify this). Generate "random"
  data with a fixed seed, e.g. `awk 'BEGIN { srand(42); ... }'`.
- Aim for less than one second here (the agent kills it after 60, but phones are ten times slower): every
  process started is slow in the emulator, so generate long files with one `awk` program. `keep`
  starts three processes for each file: for many files, use one `cp -a --parents`.
- The learner's shell is already running when setup runs. A `~/.bashrc` written by setup only counts
  after the learner types `bash`. For another time zone, link `/etc/localtime`.

Helpers from `setup-lib.sh`:

| Helper | Use |
|---|---|
| `keep FILE...` | save reference copies in `$EXPECTED` for the checker (paths relative to home) |
| `fix_owner` | give everything in the home folder to the learner |
| `allow_sudo` | let the learner use `sudo`, without a password |
| `host_names web01 db01` | more names for this machine in `/etc/hosts` |
| `start_web_server DIR PORT` | serve `DIR` at `http://localhost:PORT/`; `DIR/cgi-bin/*` run as programs |
| `start_ssh_server` | accept SSH logins on port 22 |
| `start_cron` | run crontabs |

### check.sh

```bash
# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
[ -f "$LEARNER_HOME/report.txt" ] || fail "There is no ~/report.txt yet."
pass "Report saved!"
```

Exit 0 = pass. The **first line of output** is shown to the learner, so make failures specific
and kind ("3 of 5 files moved", not "wrong"). Helpers from `check-lib.sh`:

| Helper | Use |
|---|---|
| `pass "msg"` / `fail "msg"` | print the message and exit |
| `learner_cwd` | the learner shell's current directory |
| `answer_trimmed` | the answer box content without surrounding whitespace |
| `check_answer EXPECTED [WRONG_MSG] [RIGHT_MSG]` | compare the answer |
| `given=$(number_answer) \|\| fail "$given"` | the answer as a plain number (accepts `+007`) |
| `same_text FILE EXPECTED_FILE` | same contents; a missing final newline is fine |
| `unchanged FILE...` | still as saved by `keep` (paths relative to home) |
| `running_command` | what is running in the learner's terminal; fails at the prompt |
| `as_learner COMMAND...` | run a command as the learner, in the home folder |
| `in_new_terminal CODE` | run Bash code in a new interactive shell of the learner (reads `~/.bashrc`; aliases work) |
| `need_script FILE [executable]` | the script exists, Bash can read it (and it can be run as `./FILE`) |
| `run_script FILE ARGS...` | run the learner's script, see below |

`in_new_terminal` starts a login shell, so it reads `~/.bash_profile` too, which typing `bash` doesn't.

#### Checking a learner's script

Try the script instead of reading it: `run_script` runs it as the learner in a throwaway copy of
the home folder (the script sees it as `/home/learner`), so checking never changes anything, and
sets `$out`, `$err`, `$status` and `$sandbox` (that copy, to look at files it made).

```bash
need_script greet.sh executable
run_script greet.sh "Ada Lovelace"
[ "$out" = "Hello, Ada Lovelace!" ] || fail "./greet.sh \"Ada Lovelace\" should print: Hello, Ada Lovelace!  It printed: ${out:-nothing}"
stdin='yes' prepare='rm -f notes.txt' run_script greet.sh Sam   # input, and a change before it runs
run_script --again greet.sh Sam                                 # in the same copy as before
```

- Try several inputs: ordinary ones, a name with spaces, an empty value, and the failure the
  challenge is about. Otherwise a script that just prints the example passes.
- Say what you tried and what came back. Quote only the first line of long output.
- Each run takes about half a second here, and several on a phone: use at most 8 runs.
- To try a function of the script, load it so that its `exit` can't end the check:
  `exit() { :; }; . ./script.sh; unset -f exit`.
- Put `LC_ALL=C` before an `awk` in a checker: it's several times faster.
- Don't require a particular way of writing it, unless the goal says so. If the goal is to use a
  certain feature (`local`, `trap`), check its effect.

#### More rules

Only require a returned prompt when the goal needs it (navigation or prompt recovery).
A saved note can pass with nano still open; a reading answer can pass with less still open.
The helpers are part of the VM image: changing them needs `npm run build:vm`.

Prefer checking the **final state** (files, contents, permissions, current directory) over
guessing which commands were typed.

### solution.sh, accepted/ and wrong/

One command per line, exactly as a learner would type them. Blank lines and `#` comments are
ignored. Don't use interactive programs (`less`, `nano`; `vi` can take its
keys through a pipe, see part 15; keys that must be pressed one by one are tested in
`tests/course-interactions.test.ts`), and don't use tabs (Tab completes names
when typed). Write a file with a here-document; it is typed as one command, and learners see it as
that file's contents once they've solved the challenge:

```bash
cat > ~/greet.sh <<'EOF'
#!/bin/bash
echo "Hello, $1!"
EOF
chmod +x ~/greet.sh
~/greet.sh Sam
```

Put other multi-line commands on one line (`for f in *; do ...; done`). `solution.sh` is shown to
learners as "one way to do it", so write it the way the challenge teaches.

- For `check: answer` challenges, the solution's terminal output must contain `expected_answer`.
- Each wrong attempt is `wrong/NAME.sh` (commands typed) and/or `wrong/NAME.answer` (text typed into
  the answer box; required for answer challenges). Use real mistakes learners make.
- Accepted alternatives use the same format in `accepted/`. Keep valid alternatives here,
  especially regressions for a checker that used to reject a correct solution.
- Answer challenges grade the answer to the supplied exercise, not the commands used to find
  it. A correct answer obtained with another command is not a wrong attempt.
- For state checks, keep reference contents or checksums under `/run/learnbash/expected`
  during setup. This directory is inside the agent's root-only directory, so learner edits
  cannot change the reference. Comparing two learner-editable files is not enough.

### Testing

```sh
npm run check:content                                       # validate all challenges (fast)
npm run lint                                                # shellcheck all scripts
npm run check:content -- 6                                  # ... only errors about part 6
npx vitest run tests/challenges.test.ts -t 06-read-the-memo # prove one challenge in the VM
npx vitest run tests/challenges.test.ts -t '^6\d\d-'         # prove part 6
npx vitest run tests/challenges.test.ts -t practice/count-words
npx vitest run tests/docs.test.ts -t commands/grep          # run a document's examples
npm test                                                    # everything
npx vitest run tests/docs.test.ts -t howto/ask              # ... of several
npm run todo-review                                         # list statements awaiting expert review
```

If nothing matches the name after `-t`, vitest skips every test and still ends without an error: look
for "passed" in its last lines. On a busy machine a timeout may only mean load; run it again before you
change anything.

For each challenge the tests check that the starting state fails, the reference solution passes,
every accepted alternative passes, every wrong attempt fails, answers with stray spaces are
accepted, and setup is deterministic.
Interactive behavior needs a dedicated VM or browser test. The typed-command harness waits
for a completion marker and cannot drive a waiting cat or an editor through ordinary
solution/accepted/wrong files. Use direct terminal input for those interactions, and keep
a non-interactive reference solution for the final-state check.

CI runs all of this; a challenge that fails can't be published.

Try it in the browser with `npm run dev`: the new challenge appears in the list on the home
page and at `http://localhost:5173/challenges/<id>/`. Saving any challenge file reloads the page.

## Practice exercises

`practice/<id>/` holds the same files as a course challenge (no number: exercises are ordered by
kind, level and title). They use what the course teaches, in new situations, and assume no order.

```markdown
---
id: count-words
title: Count the words
kind: drill                # drill: one command line; script: write a script; fix: repair something
level: Easy                # Easy, Medium or Hard
topics: [text, pipes]      # from PRACTICE_TOPICS in src/content/practice.ts
check: answer              # and answer_label, expected_answer, edit, show_solution, other_ways as above
---

## Task
What must be true at the end, with an example of the result.

## Hint 1
## Hint 2
## Explanation
Why the solution works, the usual mistakes, and another way to do it.
```

- **drill:** the learner knows the commands; the task says exactly what the result looks like.
- **script:** a specification with a usage example, edge cases and exit codes. List the `edit` file.
- **fix:** describe the symptom like a colleague would ("the site says 503 since this morning"),
  never the cause. There is exactly one thing (or one clear set of things) wrong, it can be found
  with ordinary tools, and the checker looks at whether it works again.

## Documents

One Markdown file per page in `content/commands/`, `content/syntax/`, `content/errors/`, `content/howto/` or
`content/guides/`. The file name is the address: `content/commands/grep.md` is `/commands/grep/`.

````markdown
---
title: grep
description: Print the lines of files that match a pattern.    # 30-170 characters
category: Searching                   # one of CATEGORIES in scripts/lib/docs.ts
keywords: [search in files, find text]  # what people type who don't know the name
usage: grep [OPTION]... PATTERN [FILE]...   # command pages only
options:                              # command pages: the ones worth knowing
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-A", "--after-context"]
    arg: NUM
    text: Also print NUM lines after each match.
related: [commands/sed, guides/quoting]
exercises: [which-log-broke]          # ids of course challenges or practice exercises
setup: |                              # creates the files the examples use, like setup.sh
  printf 'INFO start\nERROR disk full\n' > app.log
---

## Find lines

```run
grep ERROR app.log
```

```output
ERROR disk full
```
````

The site's search looks at the title, the keywords (at most 20), the description, the headings, the bold beginnings under "Usual
mistakes", and messages in the first column of a table. So a heading in the words of a reader is worth more than a clever one. If
people search for something and don't find it, add their words as a keyword, but only where the page answers it, and a line to
"the search answers what people ask" in `tests/content.test.ts`.

- A `run` block gets a Run button that types it into a real terminal on the page. The tests run
  every one, in order, on one machine, and compare the `output` block that follows.
- `setup` runs as root in the learner's home folder, with the helpers of setup-lib.sh loaded. Afterwards
  everything in the home folder is given to the learner.
- In `output`, a line `...` stands for any lines and `…` for any text on the line. Use them only for
  what really varies (dates, sizes, process ids).
- Use `sh` blocks for code that isn't meant to be run there. `run` blocks can't be inside lists.
- Keep command lines under 78 characters, without tabs. A `run` block can be several lines (a loop,
  a here-document).
- `related`, `exercises` and links to other documents are checked. The option texts also feed the
  command explainer, so write them to make sense on their own.

## Quiz questions

One file for each topic in `content/quiz/`. Its place in the quiz is in `ORDER` in `scripts/lib/quiz.ts`: a visitor gets new questions in that
order. A question is about one thing that people get wrong, in a few lines that they could have written themselves.

```yaml
topic: Tools for text
questions:
  - id: uniq-needs-sort      # never changes: saved answers use it
    question: How many lines are left?      # may be left out: "What does this print?"
    code: |
      printf 'a\nb\na\n' | uniq | wc -l
    options:                 # the right one first, the page shuffles them; the others are what people really think
      - "3"
      - "2"
    explain: |
      Why, and what to write instead.
    more: /commands/uniq/
```

The test runs `code` in the machine, in an empty folder as an ordinary user, and compares what it prints with the first option. If the answer is
a sentence, or the code needs a server, `prove:` has a script that prints the first option when it's true.

```sh
npx vitest run tests/docs.test.ts -t 'quiz: Tools for text'
```

## Style

- Talk to one person: "you". Short sentences, everyday words, no jargon before it's explained.
- No jokes that need explaining, no emoji, no exclamation marks in explanations.
- Say what happens and why, then the usual mistake. Prefer an example to a definition.
- British spelling in text (colour, summarise), and code that would pass ShellCheck.
- Names in stories vary; the workplace is a small online shop with a website, a warehouse and a few
  servers. Stories are two to four sentences.
- Never blame the learner: say what is there and what's missing ("3 of 5 files moved").
