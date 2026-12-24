---
title: pkill
description: Sends a signal to processes by name instead of by number, normally to stop them.
category: Processes
keywords: [kill by name, killall, stop program by name, end all processes, terminate]
usage: pkill [-SIGNAL] [OPTION]... PATTERN
options:
  - flags: ["-f", "--full"]
    text: Compare the pattern with the whole command line, not only with the name of the program.
  - flags: ["-x", "--exact"]
    text: Only match when the whole name is the same, not just a part of it.
  - flags: ["-u", "--euid"]
    arg: USER
    text: Only match processes of this user.
  - flags: ["-e", "--echo"]
    text: Print what was sent a signal.
  - flags: ["-n", "--newest"]
    text: Only take the process that was started last.
  - flags: ["-o", "--oldest"]
    text: Only take the process that has been running longest.
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-P", "--parent"]
    arg: PID
    text: Only match processes that were started by this one.
  - flags: ["-t", "--terminal"]
    arg: TERMINAL
    text: Only match processes of this terminal.
  - flags: ["--signal"]
    arg: SIGNAL
    text: Send this signal instead of TERM.
  - flags: ["-KILL", "-9"]
    text: End the processes at once, without a chance to save or clean up.
  - flags: ["-HUP", "-1"]
    text: Tell the processes that their terminal is gone. Many services read their settings again instead.
related: [commands/pgrep, commands/kill, commands/ps, guides/processes-and-signals]
exercises: [ask-it-to-stop, find-the-process, runaway-service]
setup: |
  for name in stock-sync stock-report; do
    printf '#!/bin/bash\nwhile :; do sleep 0.2; done\n' > "$name"
    chmod +x "$name"
  done
---

## Look first, then stop

`pkill` stops **everything** that matches, without asking. So use `pgrep -a` with the same words first. It
shows what would be hit:

```run
./stock-sync website &
./stock-report &
pgrep -a stock
```

```output
[1] …
[2] …
… /bin/bash ./stock-sync website
… /bin/bash ./stock-report
```

The pattern matches any part of the name: `pkill stock` would end both. Be as exact as you can. `-e` says what
happened:

```run
pkill -e stock-sync; sleep 1
pgrep -a stock
```

```output
stock-sync killed (pid …)
[1]-  Terminated              ./stock-sync website
… /bin/bash ./stock-report
```

"Killed" is only the word it uses. Like `kill`, `pkill` sends `TERM` and asks the program to stop.

## Match the whole command

Many programs run inside another one, so their process is called `python3` or `node`. With `-f`, the pattern
is compared with the full command, options included:

```sh
pgrep -af 'manage.py runserver'     # look
pkill -f 'manage.py runserver'      # then stop
```

`-f` finds a lot. `pkill -f backup` also ends an editor that has `backup.sh` open.

## Another signal

As with `kill`: `pkill -HUP nginx` makes the web server read its settings again, `pkill -KILL NAME` is the
last resort for something that doesn't react to `TERM`.

## In scripts

The exit status is 0 when at least one process matched, and 1 when none did:

```run
pkill -x stock-report; sleep 1
pkill -x stock-report || echo "it wasn't running"
```

```output
[2]+  Terminated              ./stock-report
it wasn't running
```

## `killall`

`killall NAME` ends all processes with exactly this name, like `pkill -x NAME`. On a few old Unix systems it
ends *every* process of the machine, one more reason to get used to `pkill`.

## Usual mistakes

- **A short pattern.** `pkill sh` hits `bash`, `sshd` and everything else with `sh` in its name. Use `-x`, and
  `pgrep -a` first.
- **A long name with `-x` finds nothing.** Linux only keeps the first 15 characters of a process name. Use
  `-f` for longer ones.
- **`Operation not permitted`**: it also matched processes of other users. Limit it to yours with
  `-u "$USER"`.
- **Your script ends itself.** With `-f`, the pattern can match the command line of the script that runs
  `pkill`.
