---
title: How do I delete files older than 30 days?
description: Delete old backups or logs with find, look at the list first, or keep the newest five however old they are.
category: Files and folders
keywords: [delete files older than, remove old backups, clean up old logs, find mtime delete, keep last n files, rotate backups, purge old files]
related: [commands/find, guides/find-step-by-step, guides/backups, guides/cron, commands/rm, howto/newest-file]
exercises: [clear-out-the-old, changed-lately, big-and-old]
setup: |
  mkdir -p backups
  for n in 1 2 8 31 45; do
    printf 'x' > "backups/shop $n.tar.gz"
    touch -d "$n days ago" "backups/shop $n.tar.gz"
  done
  printf 'keep\n' > backups/README.txt
  touch -d '90 days ago' backups/README.txt
---

```sh
find backups -type f -name '*.tar.gz' -mtime +30
find backups -type f -name '*.tar.gz' -mtime +30 -delete
```

The first line only lists the files. If the list is right, add `-delete` at the end. There is no undo.

```run
find backups -type f -name '*.tar.gz' -mtime +30 | sort
```

```output
backups/shop 31.tar.gz
backups/shop 45.tar.gz
```

`-type f` takes only files, `-name` only those with this ending, and `-mtime +30` only those whose last change was
more than 30 full days ago, so at least 31. `README.txt` is older, but has another name.

```run
find backups -type f -name '*.tar.gz' -mtime +30 -delete
ls backups
```

```output
 README.txt  'shop 1.tar.gz'  'shop 2.tar.gz'  'shop 8.tar.gz'
```

`find` also goes into the folders inside. If it shouldn't, write `-maxdepth 1` right after the folder. For hours, use
`-mmin`, which counts minutes: `-mmin +720` means more than 12 hours.

## Whole folders

`-delete` removes a folder only when it's empty. With one folder for each day, look at the list and then use `rm -r`:

```sh
find backups -mindepth 1 -maxdepth 1 -type d -mtime +30
find backups -mindepth 1 -maxdepth 1 -type d -mtime +30 -exec rm -r {} +
```

`-mindepth 1` leaves out `backups` itself. A folder's date is the last time something was added to it or removed from
it. A change to a file inside doesn't count.

## Keep the newest five

When the backups stop, deleting by age removes the last good one after 30 days. For backups it's safer to keep a
fixed number. This lists all but the newest two:

```run
find backups -maxdepth 1 -type f -name '*.tar.gz' -printf '%T@ %p\0' |
  sort -zrn | tail -z -n +3 | cut -z -d ' ' -f 2- | tr '\0' '\n'
```

```output
backups/shop 8.tar.gz
```

`%T@` is the time of the last change as a number. `sort` puts the newest first, `tail -n +3` starts at the third,
and `cut` removes the time again. The `z` options and `\0` keep names with spaces and line breaks whole. If the
list is right, put `rm` where `tr` was:

```run
find backups -maxdepth 1 -type f -name '*.tar.gz' -printf '%T@ %p\0' |
  sort -zrn | tail -z -n +3 | cut -z -d ' ' -f 2- | xargs -0 -r rm -v --
```

```output
removed 'backups/shop 8.tar.gz'
```

To keep five, write `+6`.

## Every night

Put the line into a [cron job](/guides/cron/), with the full path of the folder:

```
30 3 * * * find /srv/backups -type f -name '*.tar.gz' -mtime +30 -delete
```

For log files, look first whether [`logrotate`](/commands/logrotate/) does it already: `ls /etc/logrotate.d`.

## Usual mistakes

- **`-delete` in front of the tests** deletes everything in the folder. `find` works from left to right.
- **`-mtime 30`** without the `+` finds only files that are 30 days old, not 31 or more.
- **A copied file counts as new.** `cp` gives the copy today's date; `cp -p` keeps the old one.
- **A variable without quotes**: if `dir` is empty, `find $dir -delete` works in the folder you're in.
  `find "$dir" …` stops with an error.
