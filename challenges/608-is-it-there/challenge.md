---
id: is-it-there
title: Is it there?
module: first-scripts
concept: "Testing for files and folders with [ ]"
introduces: ["[ ]"]
reuses: [if, else, "$1", quoted variables, cp, mkdir]
check: state
edit: [archive.sh]
---

## Story

Agnieszka archives paid invoices with `~/archive.sh`. On her new computer the folder `~/archive`
didn't exist yet. `cp` didn't mind: it made a file called `archive`, and each invoice replaced the
one before. She noticed after the third.

## Goal

Change `~/archive.sh` so that it first looks at what is there:

- `./archive.sh "invoice 0318.txt"`: this is a file, so the script copies it into the folder
  `~/archive` and prints `Archived: invoice 0318.txt`. If there is no folder `~/archive` yet, the
  script creates it first.
- `./archive.sh invoices-2025`: this is a folder. The script copies nothing and prints
  `Not a file: invoices-2025`. It does the same for a name that doesn't exist.

There should be no error messages, whether `~/archive` is already there or not. The names can
contain spaces.

If you try the old script first, it makes the wrong `~/archive` for you too. Remove that file with
`rm ~/archive` before you go on.

## Hint 1

There are two questions to ask before copying. Is there a folder `~/archive`? And is the thing you
were given really a file? You know how `if` works; you only need a command that answers such
questions with its exit status.

## Hint 2

That command is `[`. `[ -f NAME ]` succeeds if NAME is a file, `[ -d NAME ]` if it is a folder. A
`!` in front turns the answer around: `[ ! -d NAME ]` succeeds if there is no such folder. The
spaces around the brackets are needed.

## Hint 3

First make sure of the folder, then decide what to do with the argument:

```sh
if [ ! -d ~/archive ]; then
  mkdir ~/archive
fi
if [ -f "$1" ]; then
  …
else
  echo "Not a file: $1"
fi
```

Put the `cp` and the `Archived:` line where the dots are. Keep the quotes around `$1`.

## Explanation

**`[`** is a command with an odd name. It tests something, prints nothing and answers with its exit
status, which is just what `if` needs. Its last argument must be `]`. Because `[` is a command, the
spaces matter: `[-f` would be the name of another command, and Bash says `[-f: command not found`.

| Test | Succeeds if |
|---|---|
| `[ -f "$name" ]` | it exists and is a regular file |
| `[ -d "$name" ]` | it exists and is a folder |
| `[ -e "$name" ]` | it exists, whatever it is |
| `[ -s "$name" ]` | it exists and isn't empty |
| `[ ! -f "$name" ]` | there is no such file (`!` means "not") |

`-e` is a common mix-up: it is also true for a folder, and then `cp` stops with
`-r not specified; omitting directory`.

Always put the variable in double quotes. With `invoice 0318.txt`, an unquoted `[ -f $1 ]` becomes
`[ -f invoice 0318.txt ]`, and Bash complains: `binary operator expected`. Without any argument it
becomes `[ -f ]`, which is worse, because there is no message. With nothing behind it, `-f` is only a
piece of text, and `[` says yes to any text that isn't empty.

The `~` is different: leave it outside the quotes. In `[ -d "~/archive" ]` it is an ordinary
character. The test then looks in a folder that is really called `~`, and there is none.

It also helps to end the target of `cp` with a slash: `cp "$1" ~/archive/`. Then `cp` refuses to
make a file called `archive` if the folder is missing, instead of quietly replacing one invoice with
the next.
