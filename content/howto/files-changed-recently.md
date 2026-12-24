---
title: How do I find files that were changed recently?
description: Find the files changed in the last hour, today, between two dates or since a certain moment, and what -mtime 1 really counts.
category: Files and folders
keywords: [recently modified files, files modified today, changed in the last hour, last 24 hours, find mtime, find mmin, newermt, modified between two dates, what changed on this machine]
related: [commands/find, howto/newest-file, howto/delete-old-files, commands/touch, commands/stat, howto/was-my-server-hacked]
exercises: [changed-lately, but-not-those]
setup: |
  mkdir -p shop/photos shop/.git
  printf 'x\n' > shop/index.html
  printf 'x\n' > shop/.git/index
  printf 'x\n' > shop/photos/lamp.jpg
  printf 'x\n' > 'shop/price list.csv'
  printf 'x\n' > shop/terms.html
  touch -d '5 minutes ago' shop/index.html
  touch -d '10 minutes ago' shop/.git/index
  touch -d '30 hours ago' shop/photos/lamp.jpg
  touch -d '2026-03-10 09:00' 'shop/price list.csv'
  touch -d '2026-03-31 18:20' shop/terms.html
---

```sh
find . -type f -mmin -60           # in the last 60 minutes
find . -type f -mtime -1           # in the last 24 hours
find . -type f -newermt 00:00      # today, since midnight
```

The dot is the folder you're in. `find` looks through it and all folders below, `-type f` takes only files, and a minus
in front of the number means "less than". With the date and time, the newest last:

```run
find shop -type f -mtime -7 -printf '%TF %TH:%TM  %p\n' | sort
```

```output
… shop/photos/lamp.jpg
… shop/.git/index
… shop/index.html
```

To leave out a folder such as `.git`, add `! -path '*/.git/*'`:

```run
find shop -type f -mmin -60 ! -path '*/.git/*'
```

```output
shop/index.html
```

## What `-mtime 1` really counts

Full days of 24 hours, counted back from now. What's left over is dropped, so the number alone rarely means what you
expect:

| Test | The last change was |
|---|---|
| `-mtime -1` | less than 24 hours ago |
| `-mtime 1` | between 24 and 48 hours ago |
| `-mtime +1` | at least 48 hours ago |
| `-mtime -7` | less than 7 times 24 hours ago |

The picture was changed 30 hours ago. `-mtime -1` doesn't find it, and neither does `-mtime +1`:

```run
find shop -mtime 1
```

```output
shop/photos/lamp.jpg
```

At nine in the morning, `-mtime -1` also finds what was changed yesterday at ten. For the calendar day, use
`-newermt 00:00`.

## Between two dates

`-newermt` takes a date and means "changed after". `!` turns the second one round, so this is all of March:

```run
find shop -type f -newermt 2026-03-01 ! -newermt 2026-04-01 | sort
```

```output
shop/price list.csv
shop/terms.html
```

A date without a time is its first second, at midnight. For all of 31 March, the second date has to be 1 April. With a
time: `-newermt '2026-03-31 18:00'`. Everything that [`date -d`](/commands/date/) understands works too, such as
`'2 hours ago'`.

## Since a certain moment

What does an update of the shop change? Make an empty file before it, and ask afterwards for everything newer than that
file. This update writes a new file and copies another one that keeps its old date:

```run
touch before
sleep 1
echo 'port=80' > shop/.settings
cp -p shop/terms.html shop/returns.html
find shop -type f -newer before
```

```output
shop/.settings
```

The copy is missing, because `-newer` goes by the date of the contents. `-cnewer` goes by the moment at which anything
about the file changed here: its contents, name, owner or permissions.

```run
find shop -type f -cnewer before | sort
```

```output
shop/.settings
shop/returns.html
```

To see what the installation of a program changes, you need `-cnewer` too: files from a package keep their old date. Look
through the folders of the system with `sudo find /etc /usr /opt -type f -cnewer before`.

## Usual mistakes

- **`-newermt today` finds nothing.** For `find`, `today` is this very second. Write `00:00`.
- **A new file is missing.** Moving, unpacking and `cp -p` keep the old date of the contents. `-cmin -60` also finds
  what arrived here in the last 60 minutes, whatever its date.
- **`-mmin 60`** without the minus finds only what was changed one hour ago, to the minute.
- **Folders in the result.** A folder counts as changed when something is added to it or removed from it. `-type f`
  leaves them out.
