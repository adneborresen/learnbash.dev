---
title: How do I check if a program is running?
description: "Check in a script whether a program is running with pgrep, by name, by its whole command line or by its process ID, and ask systemd about services."
category: Programs and the machine
keywords: [is process running, check process in script, pgrep, process exists, service status, if not running start, "ps aux | grep"]
related: [commands/pgrep, howto/stop-a-program-by-name, howto/only-one-copy-at-a-time, howto/what-uses-this-port, howto/is-the-website-up]
exercises: [find-the-process, only-if, what-is-running]
setup: |
  printf '#!/bin/bash\nwhile :; do sleep 0.2; done\n' > stock-sync
  chmod +x stock-sync
---

```sh
if pgrep -x nginx > /dev/null; then
  echo "nginx is running"
fi
```

`pgrep` looks for processes with this name. It succeeds if there's at least one, and that's all `if` wants to know. The
process IDs it prints go to `/dev/null`. With `-x` the whole name must fit: `pgrep ssh` also finds `sshd`.

```run
pgrep -x stock-sync > /dev/null || echo "not running"
./stock-sync website &
if pgrep -x stock-sync > /dev/null; then echo "running"; fi
```

```output
not running
[1] …
running
```

## The name is only `python3`, `java` or `bash`

A program that runs inside another one has that one's name. So does a script started with `bash stock-sync`. Look for its
file or its options instead: `-f` compares the whole command line, and `-a` shows it:

```run
pgrep -af 'stock-sync website'
```

```output
… /bin/bash ./stock-sync website
```

Be careful with `-f` in a script: if the script itself was started with these words, it finds itself.

## A service

For everything systemd looks after, ask systemd. It also knows whether the service has just failed:

```sh
if systemctl is-active --quiet nginx; then echo "running"; fi
```

## A process that you started yourself

In the script that started it, `$!` is its process ID. `kill -0` sends no signal and only checks whether the process
exists:

```run
kill -0 "$!" && echo "still there"
kill "$!"; sleep 1
kill -0 "$!" 2> /dev/null || echo "ended"
```

```output
still there
[1]+  Terminated              ./stock-sync website
ended
```

## Running isn't the same as working

A web server can be running and still answer nothing but errors. If that's your question, ask it something:
[Is the website up?](/howto/is-the-website-up/) or [What uses this port?](/howto/what-uses-this-port/)

## Usual mistakes

- **`ps aux | grep nginx`** always finds something: the `grep` itself.
- **`process name longer than 15 characters will result in zero matches`**: Linux keeps only the first 15 characters of the
  name. Use `-f`.
- **"Start it if it isn't running" from cron.** Two of them can check at the same moment. [Use a
  lock](/howto/only-one-copy-at-a-time/), or a systemd service, which starts again by itself.
