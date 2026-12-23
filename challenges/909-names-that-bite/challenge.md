---
id: names-that-bite
title: Names that bite
module: robust-scripts
concept: "File names that begin with a dash"
introduces: ["--"]
reuses: [for over files, if, grep, mv, "/dev/null", quoted variables, "|| exit"]
check: state
edit: [sort-messages.sh]
---

## Story

The contact form saves each message as a file, named after its subject line. `~/sort-messages.sh` moves
those about a refund to `~/refunds`, where Leila answers them every morning. Mei wrote two weeks ago,
with the subject `-please-`. Leila has never seen the message.

## Goal

Run `./sort-messages.sh` and read what it complains about. Then change it so that it treats every
message alike, whatever its name looks like:

- Every file in `~/messages` that contains the word `refund` is moved to `~/refunds`, under the same
  name.
- All other files stay in `~/messages`.

The two folders and the search word are right. You can leave the messages where they are: the check
brings its own, with names that are no better.

## Hint 1

`grep` says `invalid option`, but the script gives it none. Look at a line of the script and put a name
in place of the variable: `grep "refund" -please-.txt`. What does an argument look like that begins with a
dash? The quotes don't help, since the shell removes them before `grep` sees the name.

## Hint 2

There are two ways out. A lone `--` tells a command "no more options from here on". Or write the name so
that it doesn't begin with a dash: `./-please-.txt` is the same file. Two commands in this script work
with the name.

## Hint 3

The shortest way changes only the line with `for`:

```sh
for message in ./*; do
```

Every name now begins with `./`, which is harmless for `grep` and `mv` alike. With the other way, both
commands need it: `grep -- "refund" "$message"` and `mv -- "$message" ~/refunds/`.

## Explanation

A command receives a row of words. It can't see which of them you meant as an option and which came
from a `*`. A word that begins with a dash is taken for an option. Quotes change nothing about that,
because they are for the shell and are gone when the command starts.

Often you get an error message. The bad cases are those where the name happens to be a valid option:

| File name | What happens |
|---|---|
| `-please-.txt` | `grep: invalid option -- 'p'` |
| `-v` | `grep "refund" -v` has no file to read, so it waits for input |
| `-i` | with `rm *`, `rm` starts to ask about each file, and `-i` itself stays |
| `-rf` | with `rm *`, `rm` deletes folders as well |

Both ways out work with nearly every command, also at the prompt:

```sh
rm ./-please-.txt
rm -- -please-.txt
```

GNU `rm` even suggests the first one when it meets such a name.

- **`./` in front** needs no help from the command, and in a loop you only write it once. The name in the
  variable now begins with `./`, which you will see if you print it. A full path does the same:
  `for message in ~/messages/*`.
- **`--`** goes before the first word that isn't an option. After it, everything is taken as a name, even
  with a dash. It has to stand in every command.

In a script, use one of them wherever a name comes from a `*`, a user or a customer. `echo` is an
exception: it doesn't know `--` and prints it. For text that may begin with a dash, use
`printf '%s\n' "$text"`.

You have seen `--` before the arguments of your own script, too: `getopts` stops there.
