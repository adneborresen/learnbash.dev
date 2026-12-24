---
title: sleep
description: Waits for the given time and does nothing.
category: Processes
keywords: [wait, pause, delay, wait seconds, retry after some time]
usage: sleep TIME...
options: []
related: [commands/wait, commands/timeout, commands/watch, syntax/while-loop, commands/crontab]
exercises: [until-it-works, in-the-background, retry]
setup: |
  cat > ready.sh <<'EOF'
  #!/bin/bash
  # succeeds the third time it's called
  echo x >> .calls
  [ "$(wc -l < .calls)" -ge 3 ]
  EOF
  chmod +x ready.sh
---

## Wait a while

```run
echo "restarting"; sleep 2; echo "checking"
```

```output
restarting
checking
```

The number is in seconds. A letter behind it changes the unit:

| Written | Time |
|---|---|
| `sleep 0.5` | half a second |
| `sleep 5` or `5s` | five seconds |
| `sleep 10m` | ten minutes |
| `sleep 2h` | two hours |
| `sleep 1h 30m` | both added together |
| `sleep infinity` | until it's ended |

Fractions, letters and several numbers are extras of GNU `sleep`, which Linux systems have. In scripts for
every system, use whole seconds.

## Try again until it works

```run
until ./ready.sh; do
  echo "not ready yet"
  sleep 1
done
echo "ready"
```

```output
not ready yet
not ready yet
ready
```

Without the `sleep`, the loop would ask as fast as it can and keep the processor busy. Add a limit, so that it
can't go on for ever:

```sh
for try in 1 2 3 4 5; do
  ./ready.sh && break
  echo "try $try failed" >&2
  sleep 2
done
```

## Do something regularly

```sh
while true; do
  date +%T
  df -h / | tail -n 1
  sleep 60
done
```

Ctrl+C stops it. The time that the work itself takes is added to each round. For fixed times of day, and for
anything that must go on after you log out, use [`crontab`](/commands/crontab/). To look at something
repeatedly, use [`watch`](/commands/watch/).

## Usual mistakes

- **`sleep` instead of checking.** `sleep 10` in the hope that a server has started is too long on a good day
  and too short on a bad one. Ask in a loop whether it's ready.
- **To wait for a background command, use `wait`.** It returns the moment the command has finished.
- **`sleep 5 minutes`** gives `invalid time interval`. Write `5m`, without a space.
- **`sleep: missing operand`**: often a variable that is empty. Use a default: `sleep "${delay:-5}"`.
