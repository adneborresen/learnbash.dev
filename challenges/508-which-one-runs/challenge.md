---
id: which-one-runs
title: Which one runs?
module: your-shell
concept: "What a command name stands for"
introduces: [type]
reuses: [grep, cat, "~"]
check: answer
answer_label: Full path of the file
expected_answer: /usr/local/bin/grep
---

## Story

Chidi and Marta count the errors in the same log with the same command, `grep ERROR ~/shop.log`.
Chidi gets 3 lines. On this machine, Marta gets 7: lines with `error` in small letters are in it
too. Whatever runs here when she types `grep`, it isn't the usual one.

## Goal

Find out which **file** Bash runs when you type `grep`, and enter its full path, starting with `/`.

To get a feeling for it, first ask about two others: `type cd` and `type sort`.

## Hint 1

A command name can stand for several things: a program somewhere on the disk, something Bash does by
itself, or just a shorter name for a longer command. Bash can tell you which it is.

## Hint 2

`type NAME` says what Bash would run. For `grep` it answers with an alias, a shorter name. That is
only the first layer, and it hides the program below. `type` has an option to show **all** the
places where a name is found.

## Hint 3

Run `type -a grep`. The list is in the order in which Bash looks. The alias comes first and runs
`grep` with an extra option; which `grep` that is, is the next line. Enter that path.

## Explanation

**`type`** tells you what a name means to Bash. There are three common answers:

```
$ type cd
cd is a shell builtin
$ type sort
sort is /usr/bin/sort
$ type grep
grep is aliased to `grep --color=auto'
```

| Kind | What it is |
|---|---|
| alias | a short name for a longer command; you will make one soon |
| builtin | a part of Bash itself; no file is involved |
| a path | a program, in a file of its own |

(If you have run `sort` before, it says `sort is hashed (/usr/bin/sort)`: Bash has remembered where
it is.)

Bash looks for them in this order and takes the first it finds. For programs it goes through a list
of folders, and there too the first match wins. **`type -a`** shows every match instead of only the
first:

```
$ type -a grep
grep is aliased to `grep --color=auto'
grep is /usr/local/bin/grep
grep is /bin/grep
```

So the file in `/usr/local/bin` runs, and the normal `grep` in `/bin` is never reached. (On Ubuntu
and Debian the normal one is `/usr/bin/grep`.) `cat /usr/local/bin/grep` shows why Marta gets more
lines: someone put a small script there that always adds `-i`, which ignores the difference between
capital and small letters.

`/usr/local/bin` is meant for programs that people add to a machine themselves. That's why it is
searched before `/usr/bin` and `/bin`, and why it is a good place to look when a command surprises
you.

You will also see people use `which grep`. It only looks for programs and usually knows nothing
about aliases and builtins, so `type` gives you the more complete answer. For help with a builtin,
use `help cd`.
