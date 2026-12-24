---
title: timeout
description: Runs a command and stops it if it takes too long.
category: Processes
keywords: [time limit, stop after some seconds, command hangs, abort, maximum run time]
usage: timeout [OPTION]... TIME COMMAND [ARGUMENT]...
options:
  - flags: ["-k", "--kill-after"]
    arg: TIME
    text: If the command is still running this long after the first signal, end it with KILL.
  - flags: ["-s", "--signal"]
    arg: SIGNAL
    text: Send this signal when the time is up, instead of TERM.
  - flags: ["-v", "--verbose"]
    text: Print a message when the command is stopped.
  - flags: ["-p", "--preserve-status"]
    text: Return the command's own exit status, even when the time was up.
  - flags: ["-f", "--foreground"]
    text: Let the command use the terminal, for commands that ask questions inside a script.
related: [commands/sleep, commands/kill, syntax/exit-status, commands/curl, commands/trap, commands/ulimit]
exercises: [time-limit]
setup: |
  cat > check-shop.sh <<'EOF'
  #!/bin/bash
  sleep "${1:-0}"
  echo "the shop answers"
  EOF
  cat > stuck.sh <<'EOF'
  #!/bin/bash
  trap '' TERM
  while :; do sleep 0.2; done
  EOF
  chmod +x check-shop.sh stuck.sh
---

## Give a command a limit

First the time, then the command as you'd type it alone:

```run
timeout 5 ./check-shop.sh
timeout 1 ./check-shop.sh 60; echo "exit status: $?"
```

```output
the shop answers
exit status: 124
```

The first finished in time, so nothing special happened. The second was stopped after one second. `timeout`
prints nothing about it, but the exit status is 124.

Times are in seconds. `0.5` is half a second, `10m` ten minutes, `2h` two hours, and `0` means no limit.

## React in a script

```run
timeout 1 ./check-shop.sh 60 || echo "no answer within a second"
```

```output
no answer within a second
```

To tell "too slow" from "failed", look at the number:

```sh
timeout 30 ./import.sh
case $? in
  0)   echo "imported" ;;
  124) echo "still not ready after 30 seconds" >&2; exit 1 ;;
  *)   echo "the import failed" >&2; exit 1 ;;
esac
```

## When it doesn't stop

`timeout` sends `TERM`, which a program can ignore. With `-k`, it gets some more time and is then ended with
`KILL`:

```run
timeout -k 1 2 ./stuck.sh; echo "exit status: $?"
```

```output
Killed
exit status: 137
```

Without `-k`, `timeout` would wait for this script for ever. In scripts that nobody watches, use both:
`timeout -k 10 60 COMMAND`.

## Wait for something, but not for ever

The limit counts for the whole command. For a loop, start a Bash of its own:

```run
timeout 2 bash -c 'until [ -f ready ]; do sleep 0.2; done' || echo "gave up"
```

```output
gave up
```

Many programs have limits themselves that fit better, such as `curl --max-time 10`, `ping -c 3` or
`ssh -o ConnectTimeout=5`.

## Usual mistakes

- **`timeout: failed to run command … No such file or directory`**: `timeout` can only start programs, not
  functions, aliases or built-ins such as `cd`. Use `timeout 5 bash -c '…'`.
- **`timeout 5 cmd1 | cmd2`** only limits `cmd1`. Usually that's enough, because `cmd2` ends when no more
  input comes.
- **`timeout: command not found` on a Mac.** It comes with the GNU coreutils (`brew install coreutils`).
- **Forgetting that the work is half done.** What the command wrote before it was stopped is still there.
