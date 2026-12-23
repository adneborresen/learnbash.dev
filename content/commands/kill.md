---
title: kill
description: Sends a signal to a process, normally to ask it to stop.
category: Processes
keywords: [stop a program, end process, terminate, kill -9, SIGTERM, SIGKILL, program hangs, force quit, list of signals]
usage: kill [-SIGNAL] PID|%JOB...
options:
  - flags: ["-TERM", "-15"]
    text: Ask the process to stop, so that it can finish properly. This is what kill does without a signal.
  - flags: ["-KILL", "-9"]
    text: End the process at once, without a chance to save or clean up.
  - flags: ["-INT", "-2"]
    text: Interrupt the process, as Ctrl+C does.
  - flags: ["-HUP", "-1"]
    text: Tell the process that its terminal is gone. Many services read their settings again instead.
  - flags: ["-STOP", "-19"]
    text: Pause the process. It can't refuse.
  - flags: ["-CONT", "-18"]
    text: Let a paused process go on.
  - flags: ["-0"]
    text: Send nothing; only check that the process exists and that you may send it signals.
  - flags: ["-s"]
    arg: SIGNAL
    text: Send the signal with this name.
  - flags: ["-l"]
    text: List all signals, or translate between a signal's number and its name.
related: [commands/pkill, commands/ps, commands/trap, guides/processes-and-signals, commands/jobs]
exercises: [ask-it-to-stop, it-wont-listen, runaway-service]
setup: |
  cat > export.sh <<'EOF'
  #!/bin/bash
  trap 'echo "saving first"; exit' TERM
  while :; do sleep 0.2; done
  EOF
  cat > stuck.sh <<'EOF'
  #!/bin/bash
  trap '' TERM
  while :; do sleep 0.2; done
  EOF
  chmod +x export.sh stuck.sh
---

## Stop a process

First find its ID. Then give that to `kill`:

```run
./export.sh &
pgrep -a export.sh
kill $!; sleep 1
```

```output
[1] …
… /bin/bash ./export.sh
saving first
[1]+  Done                    ./export.sh
```

`$!` is the ID of the last command you started in the background. For any other process, type the number that
`pgrep` or `ps` shows. If you only know the port it uses, [`lsof`](/commands/lsof/) finds the number.

`kill` doesn't end anything itself. It sends a **signal**, and without further options that is `TERM`: "please
stop". The program gets the chance to save its work, remove temporary files and close its connections.

## When it doesn't listen

A program can ignore `TERM`, or hang so badly that it doesn't react. Give it a few seconds. Only then use
`KILL`, which the system carries out without asking the program:

```run
./stuck.sh &
sleep 1; kill $!; sleep 1; jobs
kill -KILL $!; sleep 1
```

```output
[1] …
[1]+  Running                 ./stuck.sh &
[1]+  Killed                  ./stuck.sh
```

`kill -9` is the same signal by number. Don't start with it: half-written files, lock files and damaged data
are the price.

## The signals worth knowing

| Signal | Number | Effect |
|---|---|---|
| `TERM` | 15 | please stop |
| `KILL` | 9 | end at once; can't be ignored |
| `INT` | 2 | what Ctrl+C sends |
| `HUP` | 1 | the terminal was closed; many services read their settings again |
| `STOP`, `CONT` | 19, 18 | pause, go on |

Write the names rather than the numbers. Some numbers differ between systems: on a Mac, 19 is `CONT`.

`kill -l` lists all signals, and translates numbers. An exit status above 128 also contains one:

```run
kill -l 137
```

```output
KILL
```

## Is it still running?

Signal 0 does nothing, but fails when there's no such process:

```run
kill -0 $$ && echo "this shell is alive"
kill -0 99999 || echo "nobody there"
```

```output
this shell is alive
-bash: kill: (99999) - No such process
nobody there
```

## Usual mistakes

- **`arguments must be process or job IDs`**: `kill` wants numbers. By name, use [`pkill`](/commands/pkill/).
- **`Operation not permitted`**: the process belongs to somebody else. Only root may stop it: `sudo kill PID`.
  First make sure it's the right one.
- **`No such process`**: it has already ended, or the number is mistyped.
- **It comes back.** Something starts it again. Stop a service with `systemctl stop NAME`, not with `kill`.
- **A zombie (`Z` in `ps`) can't be killed**, because it has ended already. It disappears when its parent
  process takes notice or ends.
- **`kill 1234` for a number you saw an hour ago.** Numbers are used again. Look it up fresh.
