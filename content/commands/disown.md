---
title: disown
description: Takes a background job off the shell's list, so that it goes on when you close the terminal.
category: Shell built-ins
keywords: [detach process, keep running after logout, already running program, forgot nohup, SIGHUP, huponexit, "there are stopped jobs"]
usage: disown [-h] [-a | -r] [%JOB | PID]...
options:
  - flags: ["-a"]
    text: Remove all jobs from the shell's list.
  - flags: ["-r"]
    text: Remove only the jobs that are running, not the paused ones.
  - flags: ["-h"]
    text: Keep the job in the list, but don't send it the HUP signal when the terminal closes.
related: [commands/jobs, commands/nohup, commands/tmux, howto/keep-running-after-logout, guides/processes-and-signals]
exercises: [keep-it-running, pause-and-resume]
setup: |
  for name in import-orders resize-photos; do
    printf '#!/bin/bash\nsleep 300\n' > "$name"
    chmod +x "$name"
  done
---

## It's already running and you have to leave

You started something long without [`nohup`](/commands/nohup/), and now you want to close the terminal. Three steps:

```sh
# press Ctrl+Z    pause the program and get the prompt back
bg                # let it go on in the background
disown            # the shell forgets about it
```

Now you can log out. When a terminal closes, the shell gets the signal `HUP` and passes it on to all of its jobs, which ends
most programs. A job that isn't in the list any more doesn't get it.

## What happens to the list

The program itself notices nothing. It keeps running, only `jobs` doesn't show it any more:

```run
./import-orders &
disown
jobs
pgrep -a import-orders
```

```output
[1] …
… /bin/bash ./import-orders
```

`jobs` printed nothing, `pgrep` still finds the process. From now on you need its process ID: `fg`, `bg` and `kill %1` don't
work for it, and `wait` can't wait for it.

## Which job?

Without a name, it takes the current job, the one with the `+` in the list. Choose another one with `%` and its number:

```run
./import-orders &
./resize-photos &
disown %1
jobs
```

```output
[1] …
[2] …
[2]+  Running                 ./resize-photos &
```

`disown -a` takes all of them. A process ID works as well: `disown $!` is the command you started last.

With `-h`, the job stays in the list and is only spared the signal. That's practical as long as you haven't left yet:

```run
disown -h %2
jobs
kill %2; sleep 1
```

```output
[2]+  Running                 ./resize-photos &
[2]+  Terminated              ./resize-photos
```

## What it prints is lost

`disown` doesn't redirect anything. The program still writes to the old terminal, and once that's closed, the output goes
nowhere. Some programs stop at the first line they can't print, and one that asks something gets no answer.

If you know beforehand that it takes long, there are better ways:

| | Output | You can come back to it |
|---|---|---|
| `nohup … > file 2>&1 &` | in a file | no |
| [`tmux`](/commands/tmux/) | on its own screen | yes |
| `disown` | lost after closing | no |

## Usual mistakes

- **Forgetting `bg`.** A job that's paused stays paused. Bash warns with `deleting stopped job`, and the program waits for
  ever. `kill -CONT PID` lets it go on.
- **`disown: current: no such job`**: this shell has no job, or it's already off the list. `jobs` shows what there is.
- **The program ends anyway.** It tried to print or to read something. Redirect the output next time: `… > import.log 2>&1 &`.
- **Using it in another terminal.** The list belongs to the shell in which you started the program.
- **`disown: command not found`** in a script: it's part of Bash and zsh, not of plain `sh`. In a script, use `nohup` or
  `setsid`.
