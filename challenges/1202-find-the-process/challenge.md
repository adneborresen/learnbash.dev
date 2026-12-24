---
id: find-the-process
title: Find the process
module: processes
concept: "Looking up a process by its name or its command line"
introduces: [pgrep]
reuses: [ps, quoting]
check: answer
answer_label: "Process ID (PID)"
expected_answer: "2164"
---

## Story

The shop has branches in three cities. For each of them, a program called `stock-sync` runs on this
machine and keeps the stock figures up to date. The branch in Lisbon closes for a week, and its copy has
to be stopped tonight. Nuno will do that, but he needs to know which process it is. If he stops the wrong
one, another shop sells things it doesn't have.

## Goal

Enter the process ID of the `stock-sync` that works for **Lisbon**.

`ps aux | grep` would find it, too, but your own `grep` is always among the results, and the number is
somewhere in the middle of each line. There is a command made for this. Type `pgrep stock-sync` and see
what you get.

## Hint 1

Bare numbers don't tell you who is who. The three copies are the same program, but each was started with
the name of another city. So you want to see the whole command next to each number.

## Hint 2

`pgrep` has two options for this:

- `-a` prints the whole command next to each process ID.
- `-f` also **searches** in the whole command, not only in the name of the program.

## Hint 3

Run `pgrep -a stock-sync` and look for the line with `lisbon`. There are two. Read the name of the
program in both: one of them is `stock-sync-demo`, with which new colleagues practise.

## Explanation

**`pgrep`** goes through all processes and prints the process IDs of those whose name contains your
word. Unlike `ps aux | grep`, it never lists itself, and it doesn't stumble over a word in some other
column.

| Command | Searches in | Prints |
|---|---|---|
| `pgrep stock-sync` | the program's name | the numbers |
| `pgrep -a stock-sync` | the program's name | the numbers with the whole command |
| `pgrep -f lisbon` | the whole command | the numbers |
| `pgrep -af lisbon` | the whole command | the numbers with the whole command |

`pgrep lisbon` finds nothing here: no program has that name, it is only an argument. With `-f` you find
everything that works for Lisbon, including the price tags. Both words together narrow it down to a
single line:

```sh
pgrep -af "stock-sync .*lisbon"
```

The word is a pattern, as for `grep`. It also fits when it is only a **part** of a name, and that is the
usual trap: `stock-sync` is in `stock-sync-demo` as well. `pgrep -x stock-sync` wants the whole name to be
the same. The habit to take along from here: before you do anything to a process, look at it with `-a`.

You also need `-f` for programs that are carried out by another one. If someone starts a script with
`bash sync.sh`, the program is called `bash`, and only `-f` finds the word `sync`. The same often goes for
programs in Python or Java.

Process IDs are handed out in the order in which processes start. The same program gets another number
the next time, so look it up every time, and never write it into a script.
