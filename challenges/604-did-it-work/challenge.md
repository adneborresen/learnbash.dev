---
id: did-it-work
title: Did it work?
module: first-scripts
concept: "The exit status of a command"
introduces: ["$?"]
reuses: [cat, "./", echo]
check: answer
answer_label: Exit status
expected_answer: "31"
---

## Story

At the packing table, Yuki starts `~/print-labels`. It says `Finished.`, as always, but no labels
come out of the printer. The program does report what went wrong, just not on the screen.

## Goal

Every command ends with a number that says how it went: its **exit status**. The shell remembers the
number of the last command, but doesn't show it.

Run `~/print-labels`, find out its exit status and enter that number. What each number means is in
`~/status-codes.txt`.

## Hint 1

The exit status is nowhere in the program's text. The number of labels isn't it either. You have to
ask the shell for it, as the very next thing after the program has ended.

## Hint 2

The shell keeps the exit status of the last command in the special variable `$?`. You can print it
like any other variable, with `echo`. But that `echo` is a command too, with an exit status of its
own.

## Hint 3

Run `./print-labels` and then, with nothing in between, `echo $?`. If you typed another command in
between, run `./print-labels` again first. Enter the number, then look it up with
`cat ~/status-codes.txt`.

## Explanation

Every command ends with an **exit status**, a number from 0 to 255. **0 means success**, any other
number means that something is different or wrong. There is one way to succeed and there are many ways
to fail, so failures get the numbers.

**`$?`** is the exit status of the last command. Every command replaces it, even the `echo` you look
at it with:

```sh
./print-labels
echo $?      # 31
echo $?      # 0: the first echo worked
```

If you need the number more than once, keep it: `status=$?`.

What a number means is up to the program, and its manual page tells you. Some you will meet often:

| Command | 0 | 1 | 2 |
|---|---|---|---|
| `grep` | found | not found | a problem, such as a missing file |
| `diff` | the same | different | a problem, such as a missing file |

Bash itself uses 127 for `command not found` and 126 for a file it isn't allowed to run.

After a pipe, `$?` belongs to the last command in it. `./print-labels | tail -n 1` ends with the
status of `tail`, which is 0, and the 31 is lost.

What a program prints is written for people. The exit status is for the shell: it lets a script
decide what to do next without reading any text. That's what the next challenges are about.
