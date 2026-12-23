---
title: trap
description: Runs a command when the script ends or a signal arrives, for example to clean up.
category: Shell built-ins
keywords: [clean up on exit, catch ctrl+c, handle signals, temporary files, SIGINT, SIGTERM, on error]
usage: trap 'COMMANDS' SIGNAL...
options:
  - flags: ["-p"]
    text: Show the traps that are set, as commands that would set them again.
  - flags: ["-l"]
    text: List the names and numbers of all signals.
related: [syntax/trap, commands/kill, commands/mktemp, commands/exit, guides/script-template]
exercises: [clean-up-after-yourself, stop-gracefully]
setup: |
  cat > report.sh <<'EOF'
  #!/bin/bash
  tmp=$(mktemp)
  trap 'rm -f "$tmp"; echo "cleaned up"' EXIT

  sort orders.txt > "$tmp"
  head -n 1 "$tmp"
  exit 3
  EOF
  cat > copy.sh <<'EOF'
  #!/bin/bash
  trap 'echo "stopped, half done"; exit 143' TERM
  echo "copying"
  sleep 30 &
  wait
  EOF
  printf 'lamp 5\ndesk 2\n' > orders.txt
---

## Clean up, however the script ends

First the commands, in single quotes, then when to run them. `EXIT` means: when the script ends, whether it
reached its last line, called `exit` or was stopped with Ctrl+C.

```run
cat report.sh
bash report.sh; echo "exit status: $?"
```

```output
#!/bin/bash
tmp=$(mktemp)
trap 'rm -f "$tmp"; echo "cleaned up"' EXIT

sort orders.txt > "$tmp"
head -n 1 "$tmp"
exit 3
desk 2
cleaned up
exit status: 3
```

Set the trap directly after creating what it cleans up. The exit status stays the script's own.

## React to a signal

| Name | Sent when |
|---|---|
| `INT` | somebody presses Ctrl+C |
| `TERM` | somebody uses `kill`, or the system shuts down |
| `HUP` | the terminal is closed |
| `EXIT` | not a signal: the script ends |
| `ERR` | not a signal: a command fails, where `set -e` would stop |

After the trap's commands the script *goes on*, unless they contain `exit`. The customary status is 128 plus
the signal's number, so 143 for `TERM`:

```run
cat copy.sh
timeout --foreground 2 bash copy.sh; echo "exit status: $?"
```

```output
#!/bin/bash
trap 'echo "stopped, half done"; exit 143' TERM
echo "copying"
sleep 30 &
wait
copying
stopped, half done
exit status: 124
```

`timeout` sent `TERM` after two seconds. (124 is its own way of saying that time was up. Without `--foreground`, the signal
may arrive twice.)

While a normal command runs, Bash waits for it to end before it runs the trap. `wait` is interrupted at once,
which is why the script starts the long command in the background.

## Change it back, or ignore a signal

```run
trap 'echo "not now"' INT
trap -p
trap - INT
trap -p
```

```output
trap -- 'echo "not now"' SIGINT
```

`-` restores the normal behaviour. An empty text ignores the signal: `trap '' INT` makes Ctrl+C do nothing,
also in the programs you start. `KILL` and `STOP` can't be caught or ignored.

## Usual mistakes

- **Double quotes around the commands.** Variables are then filled in when the trap is *set*, not when it
  runs. Use single quotes.
- **A second `trap … EXIT` replaces the first.** If there are several things to clean up, call a function from
  one trap.
- **An `INT` trap without `exit`**: Ctrl+C no longer stops the script.
- **Cleaning up after `kill -9`** isn't possible. The script gets no chance to do anything.
- **`trap 'rm -rf "$dir"' EXIT` before `dir` is set** can delete the wrong thing, or nothing. Create it first,
  and stop the script if that fails: `dir=$(mktemp -d) || exit 1`.
