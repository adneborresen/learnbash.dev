---
id: keep-it-running
title: Keep it running
module: processes
concept: "A command that goes on after its terminal has been closed"
introduces: [nohup]
reuses: ["&", ">", "2>&1", pgrep, "tail"]
check: state
---

## Story

The shop is moving to a new server, and `~/upload-photos.sh` takes its 1,400 photos there. That needs the
whole afternoon. Ifeoma started it in the background, closed her laptop at three, and went home. In the
morning, only half of the photos had arrived.

## Goal

At the end, `~/upload-photos.sh` is running (once) **although the terminal in which it was started has been
closed**, and everything it prints is in `~/upload.log`.

On this machine, the command `close-terminal` does what happens when you close the window or the
connection breaks. A new terminal then opens by itself. Give it a few seconds, on a slow phone longer.

1. Do it like Ifeoma first: `./upload-photos.sh > ~/upload.log &`, then `close-terminal`. In the new
   terminal, look with `pgrep -a upload` whether anything is left.
2. Start it again, in a way that it survives. Close the terminal once more, and look again.

## Hint 1

When a terminal is closed, everything that was started in it gets a signal: your terminal is gone. Most
programs end when they receive it. So the upload has to be told in advance that it should ignore that.

## Hint 2

`nohup` in front of a command does this. The name is short for "no hang-up", from the days when terminals
were connected by telephone. It doesn't put anything into the background, so you still need the `&` at
the end, and the redirection as before.

## Hint 3

```sh
nohup ./upload-photos.sh > ~/upload.log 2>&1 &
```

Then type `close-terminal`. In the new terminal, `pgrep -a upload` should still find it, and
`tail ~/upload.log` shows how far it is. Leave it running.

## Explanation

When a terminal closes, its processes receive the signal `HUP` ("hang-up"), and unless a program has
prepared for it, that is its end. An `&` doesn't change that: a background job still belongs to its
terminal. **`nohup`** starts a command that ignores this signal.

```sh
nohup ./upload-photos.sh > ~/upload.log 2>&1 &
```

| Part | What it is for |
|---|---|
| `nohup` | the command goes on when the terminal closes |
| `> ~/upload.log` | its output goes into a file, as there will be no screen |
| `2>&1` | its error messages, too |
| `&` | you get your prompt back at once |

The first line in the log, `nohup: ignoring input`, comes from `nohup` itself: the command can't read from
the keyboard any more. Without a redirection, `nohup` writes the output into a file called `nohup.out` in
the current folder. That works, but a name of your own is easier to find.

In the new terminal, `jobs` prints nothing. The upload isn't a job of this shell. It goes on by itself,
and you find it with `pgrep` or `ps`, look into its log, and stop it with `kill` if you have to.

If you have already started something without `nohup`, <kbd>Ctrl</kbd>+<kbd>Z</kbd> and `bg` bring it into
the background, and `disown` makes the shell forget the job, so that it doesn't pass the signal on. But if
you haven't redirected its output, that still goes to the old screen and is lost.

Sometimes a job survives without all this, for example when you leave a shell with `exit`. Bash
normally doesn't send the signal then. Don't count on it. Whether it goes well depends on the settings and
on how the connection ends.

`nohup` doesn't protect from everything. A normal `kill` still ends the command, and so does a restart of
the machine. For work on servers, many people use `tmux`: it keeps the whole terminal alive, and you can
come back to it from another computer.
