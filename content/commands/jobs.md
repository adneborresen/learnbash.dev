---
title: jobs
description: Lists what this shell runs in the background or has paused. fg and bg make it go on.
category: Shell built-ins
keywords: [fg, bg, Ctrl+Z, background, suspended program, stopped job, resume, disown, foreground, job control, "cannot set terminal process group", "There are stopped jobs"]
usage: jobs [OPTION]... [%NUM]
options:
  - flags: ["-l"]
    text: Show the process IDs too.
  - flags: ["-p"]
    text: Print only the process IDs.
  - flags: ["-r"]
    text: Show only jobs that are running.
  - flags: ["-s"]
    text: Show only jobs that are paused.
related: [syntax/background, commands/nohup, commands/kill, commands/wait, guides/processes-and-signals, howto/tell-me-when-it-is-done]
exercises: [in-the-background, pause-and-resume]
---

## The program disappeared after Ctrl+Z

It's paused, not ended. `fg` brings it back:

| Type | What happens |
|---|---|
| Ctrl+Z | pause the program in front and return to the prompt |
| `fg` | go on in the **f**ore**g**round, where you were |
| `bg` | go on in the **b**ack**g**round, while you use the prompt |
| `jobs` | show what's there |

It often happens in an editor such as `vi`, when Ctrl+Z was meant to undo something. Type `fg`, and the text is
still there.

## Start in the background and look

A command with `&` at the end leaves you the prompt. Bash prints the job's number in brackets and its process
ID:

```run
sleep 100 &
sleep 200 &
jobs
```

```output
[1] …
[2] …
[1]-  Running                 sleep 100 &
[2]+  Running                 sleep 200 &
```

`+` marks the current job, which `fg` and `bg` take when you name none. `-` marks the next in line.

## Pick a job by its number

`%1` means job number 1. It works with `fg`, `bg`, `kill` and `wait`. Here `kill -STOP` pauses a job, like
Ctrl+Z does with a program in front:

```run
kill -STOP %1; sleep 1
jobs -s
bg %1
jobs -r
```

```output
...
[1]+  Stopped                 sleep 100
[1]+ sleep 100 &
[1]-  Running                 sleep 100 &
[2]+  Running                 sleep 200 &
```

A paused job uses no processor time, but it keeps its memory and its open files.

## End a job

```run
kill %1 %2; sleep 1
jobs
```

```output
[1]-  Terminated              sleep 100
[2]+  Terminated              sleep 200
```

Bash reports the end (`Terminated`, `Done`, or `Exit 1` after a failure) just before the next prompt, never in
the middle of what you type.

## Bring a job to the front

After `fg`, the terminal belongs to the program again: you wait for it, and Ctrl+C ends it.

```run
sleep 2 &
fg
```

```output
[1] …
sleep 2
```

## When you want to log out

Jobs belong to this terminal. To let one go on after you've closed it, take it off the list with `disown`:

```sh
./long-export.sh      # started normally; press Ctrl+Z
bg                    # let it go on in the background
disown                # now it survives closing the terminal
```

If you know beforehand, start it with [`nohup`](/commands/nohup/), or in [`tmux`](/commands/tmux/).

## Usual mistakes

- **`jobs` prints nothing, although the program runs.** It only shows jobs of this shell, not those from
  another terminal or a script. Use `ps` or `pgrep` for everything else.
- **`kill 1` instead of `kill %1`.** Without `%`, the number is a process ID, and 1 is the first process of
  the whole system.
- **The output of a background job lands in the middle of your line.** Send it to a file:
  `./export.sh > export.log 2>&1 &`.
- **A background job is `Stopped` right after the start**: it wants to read from the keyboard, perhaps to ask
  something. `jobs -l` then says `Stopped (tty input)`. Bring it to the front with `fg` and answer.
- **`There are stopped jobs.`** You typed `exit` while something is paused. Look with `jobs`, then `fg` and end it. A second `exit` leaves all the same, and
  the paused programs are ended.
- **`fg: no job control`**: jobs only exist at the prompt, not in scripts.
- **`cannot set terminal process group`, `no job control in this shell`**: this Bash has no terminal of its own, as in `docker run -i` without `-t`, or
  after `ssh web01 bash -i`. Commands work, but Ctrl+Z, `fg` and `bg` don't. Use `docker run -it` and `ssh -t`.
