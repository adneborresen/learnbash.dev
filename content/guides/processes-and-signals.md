---
title: Processes and signals
description: "What runs on a machine, how to find it, how to stop it properly, what kill -9 does, and how to keep something running after you log out."
category: Work on servers
keywords: [kill process, kill -9, sigterm, sigkill, background process, zombie, ps aux, pid, stop program, nohup, exit status 137]
related: [commands/ps, commands/kill, commands/jobs, commands/top, commands/nohup]
exercises: [what-is-running, ask-it-to-stop, it-wont-listen, in-the-background, stop-gracefully]
setup: |
  cat > import.sh <<'EOF'
  #!/bin/bash
  trap 'echo "import: stopping, half-done file removed"; exit 0' TERM
  while true; do sleep 1; done
  EOF
  cat > stubborn.sh <<'EOF'
  #!/bin/bash
  trap '' TERM
  while true; do sleep 1; done
  EOF
---

A process is a running program. If you start `less` twice, that's one program and two processes.
Each has a number, the PID, belongs to a user, and was started by another process, its parent.

## See what's running

```run
ps
```

```output
  PID TTY          TIME CMD
…bash
…ps
```

By itself, `ps` shows only what belongs to this terminal. For everything on the machine:

```sh
ps aux          # or: ps -ef
ps aux | less
```

| Column | Means |
|---|---|
| `PID` | The number of the process |
| `%CPU`, `%MEM` | Share of processor time and memory |
| `RSS` | Memory in use, in kilobytes |
| `STAT` | `R` running, `S` waiting for something, `D` waiting for the disk, `T` paused, `Z` finished |
| `COMMAND` | What was started, with its arguments |

`top` shows the same as a list that keeps changing, the busiest first. Press `q` to leave.

## Find one

`pgrep` searches by name and prints the numbers. `-a` adds the command line, `-f` searches in the
whole command line, which you need for scripts:

```run
bash import.sh &
pgrep -af import
```

```output
[1] …
… bash import.sh
```

That's better than `ps aux | grep import`, which also finds the `grep`.

To ask in the other direction: `sudo ss -ltnp` shows which process listens on a port, and
`sudo lsof /var/log/syslog` which one has a file open.

## Stop it: signals

A signal is a short message to a process. [`kill`](/commands/kill/) sends one. In spite of its name,
it asks, and politely:

```run
kill $!; wait
```

```output
import: stopping, half-done file removed
[1]+  Done                    bash import.sh
```

`$!` is the number of the last process you started in the background, and `wait` waits until it has ended. For any other, type the number
itself: `kill 4711`. `pkill -f import.sh` goes by the name; look with `pgrep` first at what it would
hit.

The script caught the signal and cleaned up before it ended. That's why you use this one first.

| Signal | Number | Sent by | Means |
|---|---|---|---|
| `TERM` | 15 | `kill` | Please stop. Can be caught |
| `INT` | 2 | Ctrl+C | The person wants to stop. Can be caught |
| `HUP` | 1 | Closing the terminal | The terminal is gone. Many services read their settings again |
| `KILL` | 9 | `kill -KILL` | The kernel removes it. Can't be caught |
| `STOP`, `CONT` | 19, 18 | Ctrl+Z sends a similar one | Pause, continue |

## When it doesn't listen

A process can ignore `TERM`, or be stuck. Wait some seconds, then use `KILL`:

```run
bash stubborn.sh &
sleep 1
kill $!
sleep 2
jobs
```

```output
[1] …
[1]+  Running                 bash stubborn.sh &
```

```run
kill -KILL $!
wait $!; echo "status: $?"
```

```output
[1]+  Killed                  bash stubborn.sh
status: 137
```

`kill -9` is the same. The process gets no chance to save anything, to remove its temporary files or
to finish writing. A database may need a long repair at the next start. So: `kill`, wait, look, and
only then `kill -KILL`.

If even that doesn't help, the state is usually `D`: the process waits for a disk or a network drive
that doesn't answer. The drive is the problem then.

## Exit status above 128

When a signal ended a process, its exit status is 128 plus the number of the signal:

| Status | Was |
|---|---|
| 130 | 128 + 2: Ctrl+C |
| 137 | 128 + 9: `KILL`. If you didn't send it, the machine probably ran out of memory: `sudo dmesg -T \| grep -i oom` |
| 143 | 128 + 15: `TERM` |
| 141 | 128 + 13: it wrote to a pipe that nobody reads any more |

## Services: don't kill, ask systemd

What systemd starts, systemd should stop. If you `kill` a service, its file decides what happens. After
`kill -KILL`, `cron` on Ubuntu is back at once, and `nginx` stays away until somebody starts it. So ask systemd:

```sh
sudo systemctl status nginx      # is it running? since when? last lines of its log
sudo systemctl restart nginx
sudo systemctl stop nginx
```

`reload` instead of `restart` makes many services read their settings again without closing
connections.

## In the background, and after you log out

| You want | Write |
|---|---|
| Start it and go on typing | `command &` |
| Pause what is running | Ctrl+Z, then `bg` to let it go on, or `fg` to have it back |
| Let it go on after you log out | `nohup command > out.log 2>&1 &` |
| Come back to it later, with its screen | `tmux`, then Ctrl+B D to leave and `tmux attach` to return |
| Run it always, also after a restart | A systemd service |

When you close a terminal, its processes get `HUP`, and most end. [`nohup`](/commands/nohup/) makes
a command ignore it:

```run
nohup sleep 60 > out.log 2>&1 &
```

```output
[1] …
```

For anything that takes longer than a few minutes on a server, start [`tmux`](/commands/tmux/) first. If the connection
breaks, the work goes on.

## In your own scripts

[`trap`](/syntax/trap/) lets a script react to a signal, as `import.sh` does. In most cases one line
is enough:

```sh
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
```

It runs when the script ends, for whatever reason except `KILL`. To limit how long a command may
run, put `timeout` in front of it:

```run
timeout 1 sleep 30; echo "status: $?"
```

```output
status: 124
```

124 is `timeout`'s way of saying that the time was up.

## Zombies

A process with the state `Z` has finished. Only its entry in the list is left, until the parent asks
for its exit status. It uses no memory and no processor time, and it can't be killed, because it
isn't running. A few are harmless. If there are more and more of them, the parent has a bug: restart
that one.
