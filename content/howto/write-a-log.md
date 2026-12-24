---
title: How do I write a log file from a script?
description: Add lines with date and time to a log file, catch the errors of other commands in it too, and keep the file from growing for ever.
category: Inside a script
keywords: [log to file, logging function, timestamp, log messages, append to log, redirect output to log, logger, logrotate, exec redirect]
related: [howto/screen-and-file-at-once, syntax/redirect-errors, guides/read-logs, guides/cron, howto/send-a-message-when-it-fails]
exercises: [everything-in-one-log, write-the-report]
setup: |
  mkdir -p photos copies
  touch photos/lamp.jpg photos/desk.jpg
---

```sh
logfile=$HOME/backup.log
log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$logfile"; }

log "backup started"
```

`>>` adds to the end of the file, and creates it if necessary. `%F %T` is date and time in the form
`2026-03-14 03:00:07`, which can be sorted and searched. Give the log a full path: a script started by cron or
from another folder would otherwise write it somewhere else.

```run
cat > backup.sh <<'END'
#!/bin/bash
set -euo pipefail
logfile=$HOME/backup.log
log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$logfile"; }
trap 'log "ended with status $?"' EXIT

log "backup started"
cp photos/*.jpg copies/ 2>> "$logfile"
log "photos copied"
cp orders.csv copies/ 2>> "$logfile"
log "orders copied"
END
bash backup.sh
cat backup.log
```

```output
… backup started
… photos copied
cp: cannot stat 'orders.csv': No such file or directory
… ended with status 1
```

The line with `trap` writes the last entry, also when an error ends the script. Together with `set -e` you can see
where it stopped. `2>>` puts the error messages of a command into the same file.

## Everything into the log

With one line at the top, all output of the script goes there, normal output and errors, also from the programs
it starts:

```run
cat > nightly.sh <<'END'
#!/bin/bash
exec >> "$HOME/nightly.log" 2>&1
echo "== $(date '+%F %T')"
ls photos
ls videos
END
bash nightly.sh
cat nightly.log
```

```output
== …
desk.jpg
lamp.jpg
ls: cannot access 'videos': No such file or directory
```

The other way is to leave the script as it is, and redirect where it's started:
`./nightly.sh >> nightly.log 2>&1`. That's the usual form in a crontab. To see the lines on the screen as well,
use [`tee`](/howto/screen-and-file-at-once/).

## A date in front of every line

For a program that writes no times itself, send its output through a loop:

```sh
./import.sh 2>&1 | while IFS= read -r line; do log "$line"; done
```

## Into the system's log

On a server, you can leave the file to the system. `logger` writes to its log, and `-t` gives the lines a name
to look for:

```sh
logger -t shop-backup "214 photos copied"
sudo journalctl -t shop-backup --since today
```

Without systemd there's no `journalctl`. Look in `/var/log/syslog` or `/var/log/messages` there.

## The file grows for ever

Most Linux servers have [`logrotate`](/commands/logrotate/). It starts a new file regularly and deletes the oldest. A few lines in
`/etc/logrotate.d/shop-backup` are enough:

```
/var/log/shop-backup.log {
    monthly
    rotate 6
    compress
    missingok
}
```

`sudo logrotate -d /etc/logrotate.conf` shows what it would do, and changes nothing.

## Usual mistakes

- **`>` instead of `>>`** replaces the log each time. Only the last line is left.
- **`2>&1 >> file`** in this order sends the errors to the screen. First the file, then `2>&1`.
- **No permission in `/var/log`.** Only root may create files there. Let root create it once and give it to the
  user: `sudo install -o ada -m 640 /dev/null /var/log/shop-backup.log`.
- **Passwords in the log.** Don't write whole command lines or `set -x` output into it when they contain
  secrets.
