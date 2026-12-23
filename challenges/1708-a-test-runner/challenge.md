---
id: a-test-runner
title: A test runner
module: projects
concept: "Project: run other people's code without being disturbed by it"
introduces: []
reuses: [functions, source, "$( )", "{ }", "2>&1", "/dev/null", if, for, "$@", "$#", mapfile, "<", "<( )", "grep -o", quantifiers, "$(( ))", local, exit, ">&2"]
check: state
edit: [run-tests.sh]
other_ways:
  a-new-bash-for-each-test: "Starts a new Bash for each test. That takes a little longer, and the tests can't even see the names of the runner."
---

## Story

Since Zanele wrote a test for the discounts, everybody wants one. Each colleague's test file ends in its own way,
though: one prints `fine`, one prints nothing, and one stops at the first problem. What is missing is a program that
runs all of them and says at the end whether the shop is all right.

## Goal

Write `~/run-tests.sh`. It takes one or more files with tests:

```
$ ./run-tests.sh tests/*.sh
ok: test_missing_basket_is_an_error
ok: test_all_pieces_are_counted
FAILED: test_empty_basket_has_0_pieces
The empty basket has "" pieces.
ok: test_small_orders_cost_6
ok: test_large_orders_are_free
FAILED: test_shipping_is_free_from_100
An order of 100 euros costs 6.
Tests: 6, failed: 2
```

**What a test is:** a function in one of the files whose name begins with `test_`. The first line of each stands at the
beginning of a line and looks like this: `test_small_orders_cost_6() {`. A test passes if the function ends with
status 0. Otherwise it has failed.

- **For every test** there is a line `ok: NAME` or `FAILED: NAME`. The order doesn't matter.
- **What a test prints,** on either output, is shown only if it fails: directly below its line, as it is.
- **No test disturbs another.** Each one runs as if it were the only one in its file. A test may use `exit`, change
  variables, go to another folder or read its input. The tests after it don't notice.
- **The last line** has the number of all tests, and of those that failed.
- **The exit status** is 0 if all tests passed, and 1 if at least one failed.
- **If there is nothing to test,** because no file is given, a file doesn't exist or has no tests in it, there is a
  message on the error output, no line `Tests: …`, and the exit status is 2.

In `~/tests` there are two files to try it with. They test the functions in `~/shop.sh`, and find two real
mistakes. You may leave these as they are: here it is the runner that counts. The check uses test files of its own.

## Hint 1

Take one step after the other: get the names of the tests out of a file. Run a single one and look at its status.
Repeat that for all of them, and count. Then for all files. The rule that no test disturbs another comes last, but
it will change how you run one.

## Hint 2

- The names: `grep -o` with a pattern for the beginning of the line, the name and the brackets `()`. A line such as
  `test_price=5` isn't a function.
- A function only exists after `source` has loaded its file.
- What happens inside `$( … )` stays there. Bash makes a copy of itself for it, a **subshell**. Variables, `cd` and
  even `exit` only affect the copy. The text that is printed comes back to you, and the exit status as well.

## Hint 3

The part that runs one test could be a function:

```sh
run_test() {            # run_test FILE NAME
  local output
  tests=$((tests + 1))
  if output=$({ source "$1"; "$2"; } 2>&1 < /dev/null); then
    …
  else
    …
  fi
}
```

These are the names in a file:

```sh
mapfile -t names < <(grep -oE '^test_[A-Za-z0-9_]+ *\(\)' "$file" | tr -d ' ()')
```

Two loops, one inside the other, go through the files and the names. What must the script do if `names` is empty?

## Explanation

The heart of the runner is one line:

```sh
if output=$({ source "$1"; "$2"; } 2>&1 < /dev/null); then
```

`"$2"` holds the name of a function, and as the first word of a command it is called like any other. Around it are
four kinds of protection:

| Part | What the test can't do any more |
|---|---|
| `$( … )` | end the runner with `exit`, change its variables or its folder |
| `source` inside of it | find the variables of the file as the last test left them |
| `2>&1` | print past the runner on the error output |
| `< /dev/null` | read lines that were meant for somebody else, or wait for the keyboard |

A **subshell** is a copy of the running Bash. It knows all variables and functions, but whatever it changes, it
changes in the copy. When it ends, only its output and its exit status are left. You have met this before, as a trap:
a loop behind a pipe runs in a subshell, and its counter is lost afterwards. Here it is just what you need. You get
one from `$( … )`, from every part of a pipe, and from plain round brackets:

```sh
(cd /tmp && rm -f old-*.txt)     # afterwards you are still where you were
```

Curly brackets only group commands. What happens in `{ …; }` happens to you.

The `/dev/null` may look like too much care, until a runner reads its names like this:

```sh
while read -r name; do … done < names.txt
```

Everything in the loop has the same input. A test that reads one line takes the name of the next test, and that test is
never run. Nobody would notice, if it weren't for the number in the last line. The same happens with `ssh` in such a
loop.

**Why "no tests" is not "no failures".** Somebody types `test/*.sh` instead of `tests/*.sh`, and a careless runner
says: 0 failed. A result without a single test must not look like good news. That's why it has a status of its own.

The two mistakes that the tests have found are typical, too. `(( $1 > 100 ))` should be `>=`, a mistake that only shows at
the limit itself. And in `awk`, a sum that was never used is an empty text. `print sum + 0` makes it a number.

For Bash there are ready-made test runners, for example Bats. Now you know what they do inside. And this was the last
project of the course: you have written a tool that checks other tools, for yourself and for others.
