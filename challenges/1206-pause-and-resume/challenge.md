---
id: pause-and-resume
title: Pause and resume
module: processes
concept: "Pausing a command, and letting it go on in front or in the background"
introduces: ["Ctrl+Z", bg, fg]
reuses: ["&", jobs, "./"]
check: state
show_solution: false
---

## Story

The labels for today's 800 parcels have to be printed. That takes 40 minutes, and Rashid needs you to
look something up in the meantime. So it's a job for the background. But `~/print-labels.sh` isn't as
simple as the previews were: it has a question before it starts.

## Goal

In the end, `~/print-labels.sh` prints the labels in the background, on the printer in the **warehouse**,
and you have your prompt.

Begin with what you know, `./print-labels.sh &`. Press <kbd>Enter</kbd> once more and read what the shell
says about it. Then get it to where it can read your answer, give the answer, and send it to the
background again, without ending it in between.

What is printed, and where, is in `~/labels.log`.

## Hint 1

`jobs` calls it `Stopped`. That doesn't mean finished, only paused. It wants to read from the keyboard,
and the keyboard belongs to the command in front, which is your shell at the moment. So the two have to
change places for a while.

## Hint 2

Three things move a job around:

- `fg` brings it to the front ("foreground"), as if you had started it without `&`. It doesn't repeat its
  question, though: that is a few lines further up on your screen.
- <kbd>Ctrl</kbd>+<kbd>Z</kbd> pauses the command in front and gives you the prompt back. On a phone, there
  is a **Ctrl-Z** button below the terminal.
- `bg` lets a paused job go on in the background.

## Hint 3

One after the other: `./print-labels.sh &`, then `fg`. Type `2` for the warehouse and press
<kbd>Enter</kbd>. Now press <kbd>Ctrl</kbd>+<kbd>Z</kbd>, and type `bg`. With `jobs` you see whether it is
running.

## Explanation

A command that you have started is in one of three states, and you can move it from one to the other:

| From | To | With |
|---|---|---|
| in front | paused | <kbd>Ctrl</kbd>+<kbd>Z</kbd> |
| paused | running in the background | `bg` |
| paused, or in the background | in front | `fg` |

There can be many jobs in the background, but only one in front. It gets everything you type, and
<kbd>Ctrl</kbd>+<kbd>C</kbd> and <kbd>Ctrl</kbd>+<kbd>Z</kbd> as well. When a job in the background tries to
read from the keyboard, Linux pauses it. That is what happened at the beginning, and `jobs -l` even tells
you the reason: `Stopped (tty input)`.

The most common use is simpler. You start something the normal way, notice that it takes for ever, and
want your prompt back: <kbd>Ctrl</kbd>+<kbd>Z</kbd>, then `bg`. No need to end it and start again with `&`.

**Don't confuse the two keys.** <kbd>Ctrl</kbd>+<kbd>C</kbd> ends a command, <kbd>Ctrl</kbd>+<kbd>Z</kbd> only
pauses it. A paused command does nothing at all: no labels come out. But it is still there, keeps its
memory, and waits, for days if necessary. If you forget the `bg`, you may wonder in the evening why nothing
has been printed.

It also happens by accident. If a program such as `less` or the editor `vi` suddenly vanishes while you are
working in it, you have probably pressed <kbd>Ctrl</kbd>+<kbd>Z</kbd>, perhaps to undo something. Type `fg`,
and it is back, just as you left it.

With several jobs, name the one you mean by its number: `fg %2`, `bg %1`, `kill %1`. Without a number, `fg`
and `bg` take the job that `jobs` marks with a `+`, usually the last one you paused or started.
