---
title: How do I make sure that only one copy of my script runs?
description: Stop a second copy of a script from starting while the first one is still running, with a lock from flock at the top of the script.
category: Inside a script
keywords: [prevent running twice, single instance, lock file, flock, cron overlap, already running, pid file, mutex, run once at a time]
related: [commands/flock, guides/cron, howto/is-a-program-running, commands/exec]
exercises: [one-at-a-time]
setup: |
  cat > import.sh <<'EOS'
  #!/bin/bash
  set -euo pipefail
  exec 9> /tmp/import.lock
  if ! flock -n 9; then
    echo "${0##*/} is already running" >&2
    exit 1
  fi
  echo "importing orders"
  sleep 4
  echo "import finished"
  EOS
---

```sh
exec 9> /tmp/import.lock
if ! flock -n 9; then
  echo "${0##*/} is already running" >&2
  exit 1
fi
```

Put these lines at the top of the script. The first opens a file under the number 9, `flock` locks it, and `-n`
means: don't wait if somebody else has the lock. When the script ends, the system closes the file and the lock
is free again, also after a crash or `kill -9`.

Start a script with these lines twice, the second time while the first is still at work:

```run
bash import.sh & sleep 1
bash import.sh
wait
```

```output
[1] …
importing orders
import.sh is already running
import finished
[1]+  Done                    bash import.sh
```

## Wait instead of giving up

If the second copy has something to do as well, let it wait until the first is ready. `-w 60` waits up to a
minute:

```sh
exec 9> /tmp/import.lock
if ! flock -w 60 9; then
  echo "still busy after a minute, giving up" >&2
  exit 1
fi
```

## Without changing the script

`flock` can also start the script and hold the lock for it, for example in a crontab:

```
*/5 * * * * flock -n /tmp/import.lock /home/ada/bin/import.sh
```

This only protects against other starts that use `flock` too. Somebody who starts the script by hand gets past
it, so the lines inside the script are safer. Choose one of the two: if the script locks the same file again, it
finds the lock of its own `flock` and always says "already running".

If it's normal for your cron job that a run is skipped, use `exit 0` without a message. Otherwise you get a mail
each time.

## One at a time for each shop

Sometimes two copies are fine, as long as they don't work on the same thing. Then the name of the lock contains
what they work on:

```sh
shop=$1
exec 9> "/tmp/import-$shop.lock"
flock -n 9 || { echo "the import for $shop is already running" >&2; exit 1; }
```

## On a Mac

macOS has no `flock`. Creating a folder also succeeds only for one of two, so it can serve as a lock:

```sh
if ! mkdir /tmp/import.lock 2> /dev/null; then
  echo "already running (or left over: /tmp/import.lock)" >&2
  exit 1
fi
trap 'rmdir /tmp/import.lock' EXIT
```

After `kill -9`, the folder stays behind and has to be deleted by hand. That's why `flock` is better where it
exists.

## Usual mistakes

- **`if [ -e lockfile ]; then exit; fi; touch lockfile`**: two copies started at the same moment both find no
  file, and both go on.
- **Looking for the script's name with `pgrep`.** The script finds itself, and an editor that has the file open
  counts as well.
- **Deleting the lock file.** Leave it where it is: it's empty, and its existence means nothing. If you delete
  it, the next copy locks a new file while the old one is still in use.
- **It says "already running", but nothing is.** A program that the script left in the background still holds
  the lock. Start it with `9>&-`, as in `./server 9>&- &`. `sudo lsof /tmp/import.lock` shows who has the file
  open.
- **Another user started it first.** Then the file belongs to them, and you see `Permission denied`, on many systems
  even as root. Without `set -e`, the script goes on and claims to be running already. Let one user run it, or
  prepare a file outside `/tmp` that all may write to: `sudo install -m 666 /dev/null /srv/shop/import.lock`.
