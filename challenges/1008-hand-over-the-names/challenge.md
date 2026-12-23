---
id: hand-over-the-names
title: Hand over the names
module: many-files
concept: "Turning input into arguments"
introduces: [xargs]
reuses: [cat, "<", "|", ">", echo]
check: state
---

## Story

Gabriela drives the shop's van. Every parcel has a delivery note, a small text file in `~/notes`. She
wants the notes of today's 24 stops on paper, in the order in which she gets there. The route planner
has written that order into `~/route.txt`, one file name per line.

## Goal

Make `~/print.txt`, the text for the printer. It contains the delivery notes that are listed in
`~/route.txt`, one right after the other, **in the order of the route**, and nothing else. The first
line must be the first line of the first note, and so on.

There are 40 notes in `~/notes`, and some are for tomorrow, so `cat ~/notes/*` isn't what she needs.
Leave `~/route.txt` as it is.

The names in the list begin with `notes/`. They are right as long as you are in your home folder.

First look at what `cat ~/route.txt` prints, and at what it doesn't.

## Hint 1

`cat ~/route.txt` prints the list itself. To see the notes, you would have to write the 24 names behind
the word `cat`, as arguments. Something should do that for you.

## Hint 2

`xargs COMMAND` reads names from its input and starts the command with these names behind it. The input
can come from a file with `<`, or through a pipe.

To see the command it would start, put `echo` in front: `xargs echo cat < ~/route.txt`

## Hint 3

```sh
cd ~
xargs cat < ~/route.txt > ~/print.txt
```

`<` gives the list to `xargs`, and `>` saves what `cat` prints.

## Explanation

A command can get something in two ways, and they are easily confused:

| | Example | What `cat` does |
|---|---|---|
| **Input** | `cat < route.txt` | passes on the text it reads: a list of names |
| **Arguments** | `cat notes/4742.txt notes/4703.txt` | opens the files with these names |

A pipe only ever delivers input. That's why `cat ~/route.txt | cat` still prints names. And commands
such as `rm`, `mkdir` or `chmod` don't look for names in their input at all: `cat list.txt | rm` just
says `missing operand`.

**`xargs`** is the bridge between the two. It reads words from its input and writes them behind the
command you give it. It keeps their order, so the first name in the list is the first file `cat` opens.

| Form | What runs |
|---|---|
| `xargs cat` | `cat` with all the names at once |
| `xargs -n 1 cat` | `cat` again for each single name |
| `xargs -I {} cp {} ~/today/` | `cp` for each line, with the name in place of `{}` |

Before `xargs` does anything that can't be undone, try it with `echo`: `xargs echo rm < list.txt` prints
the command instead of running it.

Two things to watch out for. `xargs` separates words at spaces, so a file name with a space in it falls
apart. The next exercise is about that. And with an empty list, `xargs` on Linux still runs the command
once, without any names. If you don't want that, use `xargs -r`.

`cat $(cat route.txt)` would have worked here as well. But there is a limit to how long a command line
can be. With tens of thousands of names, Bash says `Argument list too long`, while `xargs` quietly
starts the command several times.
