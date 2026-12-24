---
id: it-wont-listen
title: "It won't listen"
module: processes
concept: "Ending a process by force when it ignores the request to stop"
introduces: ["kill -KILL"]
reuses: [kill, pgrep, rm]
check: state
---

## Story

`photo-resize` makes small pictures for the website from the large ones of a supplier. It is running
twice at the moment. The one for Lund is in the middle of its work. The one for Rossi has been stuck on a
damaged picture since yesterday afternoon and does nothing any more. Emre has asked it to stop, several
times. It is still there.

## Goal

End the process that works for **Rossi**. Begin with the polite way, `kill` and its number, give it a few
seconds, and look again. When you have seen that it doesn't listen, find something stronger. At the end:

- `photo-resize rossi` isn't running any more.
- `~/photos/rossi/resize.lock` is gone. As long as this file is there, nobody can start the program again
  for Rossi. Normally the program removes it itself.
- `photo-resize lund` is still running, and its own lock file and all the pictures are still there.

## Hint 1

`kill` only asks. A program may ignore that, or be so stuck that it never gets round to it. But there is
one signal that the program doesn't receive at all: with that one, Linux itself ends the process.

## Hint 2

The signal is called `KILL`, and you name it with a dash: `kill -KILL PID`. The program gets no chance to
tidy up. So whatever it has left behind is now your job.

## Hint 3

`pgrep -a photo-resize` shows both processes. Type `kill -KILL` with the number of the line that ends in
`rossi`. Then `rm ~/photos/rossi/resize.lock`.

## Explanation

`kill -KILL` ends a process without asking it. The program can neither refuse nor prepare for it, because
the signal never gets to it: Linux just stops running it and takes its memory back.

| Command | Signal | The program can |
|---|---|---|
| `kill 1234` | `TERM` | finish its work, tidy up, or ignore it |
| `kill -KILL 1234` | `KILL` | do nothing |

Signals have numbers as well, and `KILL` is 9. So `kill -9 1234`, which you will often see, is the same.

Why not use it straight away? Because of what stays behind. The lock file is the harmless case: you
delete it and go on. A half-written picture or a damaged database is worse, and you may only notice weeks
later. So take these steps, in this order:

1. `kill` and the number.
2. Wait a few seconds and look with `pgrep`. A busy program may need a moment.
3. Only if it is still there, `kill -KILL`.
4. Look for what it has left behind: lock files, temporary files, a file that ends in the middle.

Some programs ignore `TERM` on purpose, like this one. It was written that way so that nobody interrupts
it in the middle of a picture. (For the curious: the line is `trap '' TERM`.) Others are stuck so badly that
they don't react to anything.

The usual mistake is `pkill -KILL photo-resize`. It is quick, and it hits every process of that name,
including the one that was doing its work. With force you want to be exact, so use the number, and read
it from the screen just before you type it.

If not even `KILL` helps, the process is usually waiting for a disk or a network drive that doesn't answer
(`ps aux` shows a `D` under `STAT`). It ends as soon as the drive answers again.
