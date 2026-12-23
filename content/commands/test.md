---
title: test
description: "Checks files, texts and numbers and answers with its exit status. [ ] is the same command."
category: Shell built-ins
keywords: ["[ ]", square brackets, if file exists, compare numbers, compare strings, condition]
usage: test EXPRESSION
options:
  - flags: ["-e"]
    arg: FILE
    text: Succeed if this exists, whether it's a file, a folder or anything else.
  - flags: ["-f"]
    arg: FILE
    text: Succeed if this exists and is a regular file.
  - flags: ["-d"]
    arg: FILE
    text: Succeed if this exists and is a folder.
  - flags: ["-s"]
    arg: FILE
    text: Succeed if this file exists and isn't empty.
  - flags: ["-r"]
    arg: FILE
    text: Succeed if you may read this file.
  - flags: ["-w"]
    arg: FILE
    text: Succeed if you may change this file.
  - flags: ["-x"]
    arg: FILE
    text: Succeed if you may run this file, or enter this folder.
  - flags: ["-L", "-h"]
    arg: FILE
    text: Succeed if this is a symbolic link.
  - flags: ["-z"]
    arg: TEXT
    text: Succeed if this text is empty.
  - flags: ["-n"]
    arg: TEXT
    text: Succeed if this text is not empty.
  - flags: ["-v"]
    arg: NAME
    text: Succeed if a variable with this name is set.
related: [syntax/if, syntax/test, syntax/file-tests, syntax/compare-numbers, syntax/compare-strings]
exercises: [is-it-there, compare-words, compare-numbers]
setup: |
  mkdir -p orders
  printf 'desk 2\n' > orders/monday.txt
  touch orders/sunday.txt
---

## Ask a question about a file

`test` prints nothing. Its exit status is the answer: 0 for yes, 1 for no.

```run
test -f orders/monday.txt; echo $?
test -f orders/friday.txt; echo $?
```

```output
0
1
```

That is what `if`, `&&` and `||` look at. There, the command is nearly always written as `[ … ]`:

```run
if [ -f orders/monday.txt ]; then echo "Monday's orders are in"; fi
[ -d backup ] || echo "there is no backup folder"
```

```output
Monday's orders are in
there is no backup folder
```

`[` is a command like any other. It wants a space after it, and one before the closing `]`.

## Files

| Test | True if it … |
|---|---|
| `-e PATH` | exists |
| `-f PATH` | is a regular file |
| `-d PATH` | is a folder |
| `-s PATH` | is a file that isn't empty |
| `-r`, `-w`, `-x PATH` | may be read, changed, run by you |
| `-L PATH` | is a symbolic link |
| `A -nt B`, `A -ot B` | A is newer, older than B |

```run
[ -s orders/sunday.txt ] || echo "no orders on Sunday"
```

```output
no orders on Sunday
```

## Texts and numbers

| Texts | Numbers | Meaning |
|---|---|---|
| `=` | `-eq` | equal |
| `!=` | `-ne` | different |
| | `-lt`, `-le` | less, less or equal |
| | `-gt`, `-ge` | greater, greater or equal |
| `-z`, `-n` | | empty, not empty |

```run
stock=9
[ "$stock" -lt 10 ] && echo "order more"
name=""
[ -z "$name" ] && echo "no name given"
```

```output
order more
no name given
```

Put `!` in front to turn the answer round: `[ ! -d backup ]`. For "and" and "or", join two tests with `&&` and
`||` outside the brackets.

## `[[ ]]` in Bash

`[[ … ]]` does all of this and is part of Bash's language, not a command. An empty variable or one with spaces
is no problem without quotes, `<` and `>` compare texts, and `==` accepts patterns on its right side:

```run
file="old orders.txt"
[[ $file == *.txt ]] && echo "a text file"
```

```output
a text file
```

To compare with the plain text in a variable, quote that one: `[[ $file == "$name" ]]`.

Use `[[ ]]` in Bash scripts. `[ … ]` is for scripts that must run in every shell. For numbers,
`(( stock < 10 ))` is easier to read.

## Usual mistakes

- **A variable without quotes.** When it's empty, `[` sees too few arguments; with a space in it, too many:

```run
name=""
[ $name = Ada ]
[ $file = report ]
```

```output
-bash: [: =: unary operator expected
-bash: [: too many arguments
```

- **`[ $stock > 10 ]`** compares nothing: it creates a file called `10`, and is always true. Write `-gt`.
- **`[-f file]`** gives `[-f: command not found`. Put a space after `[`.
- **`[: unexpected operator`** in a script that runs with `sh`: Ubuntu's `sh` doesn't know `==`. A single `=`
  works everywhere.
- **`[ 1.5 -gt 1 ]`** gives `integer expression expected`. Bash only has whole numbers.
- **A script of your own called `test`** never runs by its name, because the built-in comes first. Start it
  with `./test`.
