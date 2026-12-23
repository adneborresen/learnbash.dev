---
title: How do I put the date in a file name?
description: "Add today's date, the time, or a file's own date to a file name in Bash, in a form that sorts correctly."
category: Numbers and dates
keywords: [date in filename, timestamp in filename, backup with date, rename file with date, append date, dated backup, current date in script]
related: [commands/date, howto/yesterdays-date, howto/name-without-extension, howto/delete-old-files, guides/backups]
exercises: [backup-with-date, what-time-is-it, use-a-result]
setup: |
  mkdir site
  echo '<h1>Shop</h1>' > site/index.html
  echo 'lamp 24.90' > invoice.txt
  touch -d '2026-03-05 14:30' invoice.txt
---

```run
tar -czf "site-$(date +%F).tar.gz" site
ls *.tar.gz
```

```output
site-…-…-….tar.gz
```

`$(date +%F)` is replaced by the output of `date`: today as `2026-03-05`. With the year first, the names also sort by
date.

## Several times a day

Add the time, without colons:

```sh
tar -czf "site-$(date +%F-%H%M%S).tar.gz" site     # site-2026-03-05-143000.tar.gz
```

With the date alone, a second backup on the same day replaces the first one.

## In a script: ask once

Between two calls of `date`, midnight can pass. Store the date at the top and use it everywhere:

```run
cat > backup.sh <<'END'
#!/bin/bash
now=$(date +%F)
tar -czf "shop-$now.tar.gz" site
echo "done" > "shop-$now.log"
END
bash backup.sh
ls shop-*
```

```output
shop-…-…-….log  shop-…-…-….tar.gz
```

## Add a date to a file that exists

The date belongs in front of the ending, so cut the name at the last dot. `date -r` takes the day on which the
file was last changed, instead of today:

```run
file=invoice.txt
day=$(date -r "$file" +%F)
mv -n "$file" "${file%.*}-$day.${file##*.}"
ls invoice*
```

```output
invoice-2026-03-05.txt
```

`-n` doesn't replace a file that has this name already.

## In a crontab

There, `%` ends the command. Put a backslash in front of it, or call a script:

```sh
0 3 * * *  tar -czf "/srv/backup/site-$(date +\%F).tar.gz" /srv/site
```

## Usual mistakes

- **`No such file or directory`** with `+%D` or `+%d/%m/%Y`: a file name can't contain a slash, so the parts look
  like folders.
- **Only `$(date)`** gives a name such as `site-Thu Mar  5 14:30:00 UTC 2026.tar.gz`, with spaces and colons.
  Windows and `scp` can't cope with the colons.
- **`+%Y-%M-%d`**: `%M` is the minute, `%m` the month.
- **The disk fills up**, because every day adds a file. [Delete the old ones](/howto/delete-old-files/) in the
  same script.
