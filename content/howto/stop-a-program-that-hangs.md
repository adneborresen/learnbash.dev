---
title: How do I stop a program that hangs?
description: "Get your prompt back when a program doesn't react: Ctrl+C, Ctrl+\\, Ctrl+Z and kill, or from another terminal, and kill -9 last."
category: Programs and the machine
keywords: [terminal frozen, ctrl c not working, force quit, terminal stuck, kill frozen process, program not responding, cancel command, unkillable process, ctrl s froze terminal, "kill -9", stop a running command, stop command in terminal, ctrl+c, control alt delete, ctrl alt delete, task manager]
related: [commands/kill, commands/jobs, howto/stop-a-program-by-name, guides/processes-and-signals, commands/timeout]
exercises: [get-your-prompt-back, pause-and-resume, it-wont-listen, endless-loop]
setup: |
  printf '#!/bin/bash\nwhile :; do :; done\n' > resize-photos
  printf '#!/bin/bash\ntrap "" INT TERM\nwhile :; do sleep 0.5; done\n' > label-printer
  chmod +x resize-photos label-printer
---

Try these keys one after the other, and give each a few seconds:

| Press | What it does |
|---|---|
| Ctrl+C | asks the program to stop. Nearly always enough |
| Ctrl+Q | continues the output. After Ctrl+S, a terminal looks frozen although nothing is wrong |
| Ctrl+\\ | stops programs that ignore Ctrl+C, without tidying up |
| Ctrl+Z | pauses the program and gives you the prompt. Then type `kill %1` |

After Ctrl+Z, the program isn't gone, only paused. `jobs` shows its number, and `kill %1` ends number 1. Bash may show
`Stopped` once more; type `jobs` again to see `Terminated`. If it says `Running` instead, use `kill -KILL %1`. If no key
helps, stop it [from another terminal](#from-another-terminal).

## Maybe it isn't hanging

- **It waits for you.** `cat` or `grep ERROR` without a file name read what you type. Ctrl+C ends them, and Ctrl+D says
  "that was all".
- **The line begins with `>`.** Bash waits for the rest of your command, usually a missing quote. Press Ctrl+C and type it
  again.
- **It has its own keys.** `q` leaves `less`, `man` and `top`. For `vi`, see [how to leave it](/howto/leave-vim/).
- **The connection is gone.** An SSH session that doesn't react ends with Enter, then `~`, then a dot.
- **It's working.** Look from another terminal, as below, whether it uses the processor.

## From another terminal

Open a second one, or a second SSH connection. `ps x` shows all your programs. Two of them run in the background here:

```run
./resize-photos & ./label-printer & sleep 2
ps x -o pid,stat,time,args
```

```output
...
… R … /bin/bash ./resize-photos
… S … /bin/bash ./label-printer
...
```

| `STAT` | The program |
|---|---|
| `R` | is calculating, and `TIME` grows. Perhaps it's only slow |
| `S` | waits: for you, for the network or for another program |
| `T` | is paused by Ctrl+Z. `fg` brings it back |
| `D` | waits for a disk or a network drive |

`kill` with the number from the first column, such as `kill 4711`, asks the program to stop. In this example, `$!` stands
for the number of the program started last, the `label-printer`:

```run
kill $!; sleep 1; jobs
```

```output
[1]-  Running                 ./resize-photos &
[2]+  Running                 ./label-printer &
```

It ignored that. `KILL` can't be ignored. The other program does listen, so a plain `kill` is enough for it:

```run
kill -KILL $!; sleep 1
kill %1; sleep 1
```

```output
[2]+  Killed                  ./label-printer
[1]+  Terminated              ./resize-photos
```

`kill -9` is the same. Use it last: the program can't save anything, and half-written files stay behind.

## Even `kill -9` does nothing

Then the state is usually `D`. The program waits inside the system for a disk that is broken, or for a network drive whose
server doesn't answer. It ends as soon as the answer comes, so repair that. If the network drive won't come back,
`sudo umount -f -l /mnt/share` releases it. The programs that wait for it get an error and end, even if `umount` itself
doesn't come back for minutes. With a broken disk, often only a restart of the machine helps.

With the state `Z`, the program has ended already and only its entry is left.

## Next time

`timeout 60 COMMAND` ends a command after a minute. For the network, `curl --max-time 10` and
`ssh -o ConnectTimeout=5` give up by themselves.

## Usual mistakes

- **Closing the window.** Most programs end then, but not all, and you no longer see which. Look with `ps x`.
- **`kill 1` instead of `kill %1`.** Without `%`, it's a process ID, and 1 belongs to the first program of the system.
- **`kill` with the number of a paused program** has no effect until it continues: `kill -CONT` and the number.
- **A script goes on after Ctrl+C.** Some programs, such as `ping`, take Ctrl+C for a normal end, and the script starts
  the next one. Use Ctrl+Z and `kill %1`. Ctrl+\\ doesn't help, because Bash scripts ignore it.
