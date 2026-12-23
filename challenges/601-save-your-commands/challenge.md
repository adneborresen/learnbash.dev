---
id: save-your-commands
title: Save your commands
module: first-scripts
concept: "A script: commands saved in a file you can run"
introduces: ["#!"]
reuses: [nano, cat, chmod, "./", grep, "|"]
check: state
edit: [evening.sh]
---

## Story

Every evening, before the last van leaves, Birgit types the same four commands to see which orders
are still waiting. She keeps them in a note, `~/routine.txt`. Yesterday she mistyped one, and an
order stayed behind.

## Goal

Create the script `~/evening.sh`, so that one command does the whole routine:

```sh
./evening.sh
```

- Its first line is `#!/bin/bash`. This says which program runs the file: Bash.
- Below it are the four commands from `~/routine.txt`, in the same order.
- `./evening.sh` starts it, without `Permission denied`.

Leave `~/routine.txt` and `~/orders.txt` as they are.

Write the file with `nano ~/evening.sh`, or with the editor above the terminal: it creates the file
when you start typing.

## Hint 1

A script is a text file with the commands you would otherwise type, one per line. There is nothing
new to learn for the four lines themselves. What does a file need before you can run it with `./`?

## Hint 2

Read the note with `cat ~/routine.txt` and copy its lines into the new file, below `#!/bin/bash`.
A new file isn't executable. `chmod` adds that permission, as it did for `deploy.sh`.

## Hint 3

The file should begin like this, with nothing above the first line:

```sh
#!/bin/bash
echo "Still waiting:"
```

Add the other three commands and save. Then run `chmod u+x ~/evening.sh` and `./evening.sh`.

## Explanation

A **script** is a text file with commands. Bash runs them from top to bottom, as if you had typed
them one after another. Nearly everything that works at the prompt works in a script. Your aliases
are the main exception.

The first line is for Linux. When you start a file with `./`, Linux looks at its first two
characters. If they are **`#!`**, the rest of the line names the program that must run the file, here
`/bin/bash`. It has to be the very first line. Below an empty line, `#!/bin/bash` is only a comment:
Bash skips lines that begin with `#`, so you can use them for notes to yourself.

If a new script doesn't start, the message tells you what is missing:

| Message | Cause |
|---|---|
| `Permission denied` | The file isn't executable: `chmod u+x evening.sh` |
| `command not found` | You typed `evening.sh` without `./` |
| `cannot execute: required file not found` | A typing mistake in the `#!` line (other versions of Bash say `bad interpreter`) |

Without a `#!` line, a script often still works when you start it from Bash, because Bash then runs
the file itself. Started by another program, it may fail or run in `sh`, a simpler shell that doesn't
know everything Bash knows. So always write the line, and write `bash` in it, not `sh`.

You will also meet `#!/usr/bin/env bash`. It looks for `bash` in your `PATH`, which helps on the few
systems where Bash isn't in `/bin`. And the `.sh` at the end of the name is only for people: Linux
doesn't look at it.
