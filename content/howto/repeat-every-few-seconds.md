---
title: How do I repeat something every few seconds?
description: Run a command again and again with a pause in between, until you stop it or for a limited time, and when watch or cron fit better.
category: Inside a script
keywords: [run every 5 seconds, loop with sleep, infinite loop, polling, periodic task, every 10 seconds, while true, interval, cron seconds]
related: [commands/watch, commands/sleep, guides/cron, howto/keep-running-after-logout, howto/wait-until-a-port-answers]
exercises: []
setup: |
  cat > check-orders.sh <<'EOS'
  #!/bin/bash
  echo x >> .checks
  n=$(wc -l < .checks)
  if (( n == 2 )); then echo "no connection" >&2; exit 1; fi
  echo "$n new orders"
  EOS
  chmod +x check-orders.sh
---

```sh
while true; do
  ./check-orders.sh
  sleep 5
done
```

`while true` repeats for ever, and `sleep 5` waits five seconds between two rounds. Ctrl+C stops it.

Never leave out the `sleep`: without it, the loop asks as fast as it can, and keeps the processor or somebody's
server busy.

## For a limited time

`SECONDS` counts the seconds since the script started, so the loop can look at the clock:

```run
cat > watch-orders.sh <<'END'
#!/bin/bash
set -euo pipefail
end=$(( SECONDS + 5 ))
while (( SECONDS < end )); do
  ./check-orders.sh || echo "this round failed, going on" >&2
  sleep 2
done
echo "time is up"
END
bash watch-orders.sh
```

```output
1 new orders
no connection
this round failed, going on
...
time is up
```

With `set -e`, the first failure would end the script. The part after `||` prevents that, and says what
happened.

## Until something happens

Put the condition into the loop instead of `true`:

```sh
until [[ -e /srv/import/done ]]; do
  sleep 5
done
```

Add a limit if it may never happen. [Waiting for a port](/howto/wait-until-a-port-answers/) shows how.

## A steady rhythm

If a round takes 3 seconds and the pause 10, the rounds are 13 seconds apart. To start one every 10 seconds,
wait only for the rest of the time:

```sh
next=$SECONDS
while true; do
  ./check-orders.sh || true
  next=$(( next + 10 ))
  if (( next > SECONDS )); then sleep $(( next - SECONDS )); fi
done
```

## Is a loop the right thing?

| You want | Use |
|---|---|
| to look at something that changes | `watch -n 5 ./check-orders.sh` |
| to follow a log file | `tail -f app.log` |
| to do something when a file changes | [`entr` or `inotifywait`](/howto/react-when-a-file-changes/) |
| to run something every minute, hour or night | [cron](/guides/cron/) |
| a loop that always runs, also after a restart | [a service](/guides/run-a-script-as-a-service/) |

A loop in a terminal ends when you log out, and nobody starts it again after a crash. cron does that by itself,
but its shortest step is one minute.

## Usual mistakes

- **Ctrl+C only stops the command, and the loop goes on.** Some programs deal with Ctrl+C themselves and then
  end normally. Press it again during the `sleep`.
- **The output is a flood.** Print only when something has changed: keep the last answer in a variable and
  compare.
- **`sleep 5m` or `sleep 0.5`** works with GNU `sleep` on Linux, but can fail on older or very small systems.
  Whole seconds work everywhere.
