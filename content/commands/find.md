---
title: find
description: Finds files and folders by name, type, size or age, and can run a command on each of them.
category: Searching
keywords: [search for a file, find large files, find old files, recursive search, delete old files, exclude a directory, find files by content, look for a file, find by date, find empty files, find files larger than, broken symlinks]
usage: find [FOLDER]... [TEST]... [ACTION]...
options:
  - flags: ["-name"]
    arg: PATTERN
    text: Only find what has this name. The pattern may contain * and ?, in quotes.
  - flags: ["-iname"]
    arg: PATTERN
    text: Only find what has this name, whether in upper or lower case.
  - flags: ["-path", "-wholename"]
    arg: PATTERN
    text: Only find what has a whole path like this, such as '*/cache/*'.
  - flags: ["-type"]
    arg: TYPE
    text: "Only find this kind: f for files, d for folders, l for symbolic links."
  - flags: ["-size"]
    arg: SIZE
    text: "Only find files of this size: +10M means more than 10 MiB, -10k less than 10 KiB (rounded up to whole units)."
  - flags: ["-empty"]
    text: Only find empty files and empty folders.
  - flags: ["-mtime"]
    arg: DAYS
    text: "Only find what was last changed this many days ago: -7 means less than 7 days, +30 more than 30 full days."
  - flags: ["-mmin"]
    arg: MINUTES
    text: "Only find what was last changed this many minutes ago: -60 means less than an hour."
  - flags: ["-ctime"]
    arg: DAYS
    text: "Like -mtime, but also count changes of the name, owner or permissions, not only of the contents."
  - flags: ["-atime"]
    arg: DAYS
    text: "Only find what was last read this many days ago. Many systems record this only now and then."
  - flags: ["-newer"]
    arg: FILE
    text: Only find what was changed more recently than this file.
  - flags: ["-newermt"]
    arg: DATE
    text: Only find what was changed after this date, such as '2026-05-01' or '1 hour ago'.
  - flags: ["-user"]
    arg: NAME
    text: Only find what belongs to this user.
  - flags: ["-group"]
    arg: NAME
    text: Only find what belongs to this group.
  - flags: ["-perm"]
    arg: MODE
    text: "Only find what has these permissions: 644 exactly, -u+x at least these, /o+w any of these."
  - flags: ["-executable"]
    text: Only find what you may run (or, for folders, enter).
  - flags: ["-xtype"]
    arg: TYPE
    text: Like -type, but look at what a symbolic link points to. With l, find broken links.
  - flags: ["-regex"]
    arg: PATTERN
    text: Only find what has a whole path that matches this regular expression.
  - flags: ["-regextype"]
    arg: TYPE
    text: "Choose the kind of regular expression for -regex. Put it first; with posix-extended, ( ) | and + have a special meaning."
  - flags: ["-maxdepth"]
    arg: LEVELS
    text: "Go down at most this many levels: 1 means only what is directly in the folder."
  - flags: ["-mindepth"]
    arg: LEVELS
    text: "Leave out the first levels: 1 leaves out the starting folder itself."
  - flags: ["-not"]
    text: Find what the next test does not match.
  - flags: ["-o", "-or"]
    text: Find what matches the tests on the left or those on the right.
  - flags: ["-a", "-and"]
    text: Both the test before and the test after must match (the default between two tests).
  - flags: ["-prune"]
    text: Don't go into this folder.
  - flags: ["-print"]
    text: Print the path of each match (the default when there is no other action).
  - flags: ["-print0"]
    text: Print the paths with a null byte after each, for xargs -0.
  - flags: ["-printf"]
    arg: FORMAT
    text: "Print this for each match: %p is the path, %f the name, %s the size in bytes, %TY-%Tm-%Td the date."
  - flags: ["-ls"]
    text: Print the details of each match, like ls -l.
  - flags: ["-exec"]
    arg: COMMAND
    text: "Run this command, with {} replaced by what was found: ending in \\; once for each, ending in + with many at a time."
  - flags: ["-execdir"]
    arg: COMMAND
    text: Like -exec, but run the command in the folder where the match is.
  - flags: ["-ok"]
    arg: COMMAND
    text: Like -exec, but ask before running each command.
  - flags: ["-delete"]
    text: Delete each match. Put it last, and first run the same command without it.
  - flags: ["-quit"]
    text: Stop after the first match.
  - flags: ["-xdev", "-mount"]
    text: Stay on this disk and don't go into other mounted file systems.
  - flags: ["-L"]
    text: Follow symbolic links. Goes in front of the folder.
related: [commands/xargs, guides/find-step-by-step, commands/grep, commands/locate, syntax/glob, guides/safe-loops-over-files, guides/modern-tools]
exercises: [lost-spreadsheet, the-right-kind, do-it-to-each, clear-out-the-old, big-and-old, change-it-everywhere, empty-folders, readable-by-everyone, who-owns-what]
setup: |
  mkdir -p shop/photos/2025 shop/photos/2026 shop/logs shop/cache/css shop/drafts
  printf 'sku;price\n1001;24.90\n' > shop/prices.csv
  printf 'sku;price\n1001;22.90\n' > shop/photos/2025/Prices.CSV
  printf 'sku;stock\n1001;12\n' > 'shop/stock list.csv'
  head -c 1200000 /dev/zero > shop/photos/2026/lamp.jpg
  head -c 700000 /dev/zero > shop/photos/2026/chair.jpg
  head -c 90000 /dev/zero > shop/photos/2025/desk.jpg
  printf 'GET /\n' > shop/logs/access.log
  printf 'GET /old\n' > shop/logs/access-old.log
  printf 'timeout\n' > shop/logs/error-old.log
  printf 'body{}\n' > shop/cache/css/main.css
  printf 'a{}\n' > shop/main.css
  : > shop/logs/empty.log
  touch -d '45 days ago' shop/logs/access-old.log shop/logs/error-old.log shop/photos/2025/*
  touch -d '3 days ago' shop/prices.csv shop/photos/2026/chair.jpg
---

## Find a file by its name

Say where to start, then what to look for. `find` searches that folder and every folder inside it.

```run
find shop -name prices.csv
```

```output
shop/prices.csv
```

A dot means the current folder: `find . -name prices.csv`. To search the whole machine, start from `/`
and throw away the error messages about folders you may not read: `find / -name prices.csv 2> /dev/null`.

If you know only a part of the name, use `*` for any text. **Put the pattern in quotes**, or the shell
replaces the `*` before `find` sees it.

```run
find shop -name '*.csv' | sort
```

```output
shop/prices.csv
shop/stock list.csv
```

`find` prints matches in the order it comes across them; `sort` puts them in order. `-iname` ignores
the difference between upper and lower case:

```run
find shop -iname 'price*' | sort
```

```output
shop/photos/2025/Prices.CSV
shop/prices.csv
```

## Only files, or only folders

`-type f` finds files, `-type d` folders, `-type l` symbolic links.

```run
find shop/photos -type d | sort
```

```output
shop/photos
shop/photos/2025
shop/photos/2026
```

The starting folder is part of the result. `-mindepth 1` leaves it out, and `-maxdepth 1` stays in the
folder itself. These two go first, right after the folder:

```run
find shop -maxdepth 1 -type f | sort
```

```output
shop/main.css
shop/prices.csv
shop/stock list.csv
```

## By size

`+` means more than, `-` less than. The units are `k`, `M` and `G`, and `c` for bytes.

```run
find shop -type f -size +500k | sort
```

```output
shop/photos/2026/chair.jpg
shop/photos/2026/lamp.jpg
```

Sizes are rounded **up** to whole units before they are compared. `-size -1M` therefore only finds empty
files: 200 bytes already count as 1M. For "less than 1 MiB" write `-size -1024k`.

## By age

| Test | Last changed |
|---|---|
| `-mtime -7` | less than 7 days ago |
| `-mtime +30` | more than 30 full days ago, so at least 31 days |
| `-mmin -60` | in the last hour |
| `-newermt 2026-05-01` | after the start of 1 May 2026 |
| `-newer FILE` | after FILE was changed |

```run
find shop -name '*.log' -mtime +30 | sort
```

```output
shop/logs/access-old.log
shop/logs/error-old.log
```

## Combine tests

Tests one after the other must all match, as in the example above. `-o` means "or", and `!` (or `-not`)
turns the next test round. Parentheses group tests, and need a backslash because they mean something
to the shell:

```run
find shop \( -name '*.csv' -o -name '*.css' \) ! -name 'stock*' | sort
```

```output
shop/cache/css/main.css
shop/main.css
shop/prices.csv
```

## Leave out a folder

`-prune` doesn't go into a folder. Read it as "if it's called `cache`, skip it, otherwise print it":

```run
find shop -name cache -prune -o -name '*.css' -print
```

```output
shop/main.css
```

`find shop -name '*.css' ! -path '*/cache/*'` gives the same result and is easier to remember. It still
looks through the whole folder, which takes longer if that folder is large. Use this form together with
`-delete`, which doesn't work with `-prune`.

## Run a command on what it finds

After `-exec` comes a command. `{}` stands for what was found, and `+` ends the command and hands over
many names at once. Names with spaces are safe:

```run
find shop -name '*.csv' -exec wc -l {} + | sort
```

```output
 2 shop/prices.csv
 2 shop/stock list.csv
 4 total
```

Ending in `\;` instead runs the command once for each file. Use it when the command takes only one
file, or when `{}` isn't at the end:

```run
find shop/photos/2026 -name '*.jpg' -exec cp {} {}.bak \;
ls shop/photos/2026
```

```output
chair.jpg  chair.jpg.bak  lamp.jpg  lamp.jpg.bak
```

To search **inside** files, let `grep` do it: `grep -r TEXT shop`, or for certain files only
`find shop -name '*.log' -mtime -7 -exec grep -H timeout {} +`.

## Delete what it finds

There is no undo and no question. So first run the command **without** `-delete` and read the list:

```run
find shop/photos -name '*.bak' -type f | sort
```

```output
shop/photos/2026/chair.jpg.bak
shop/photos/2026/lamp.jpg.bak
```

If the list is right, press Arrow up, remove `| sort` and put `-delete` at the **end**:

```run
find shop/photos -name '*.bak' -type f -delete
ls shop/photos/2026
```

```output
chair.jpg  lamp.jpg
```

`find` works from left to right. `find shop -delete -name '*.bak'` deletes everything in `shop`, before
it looks at a single name. To be asked about each file, use `-ok rm {} \;` instead of `-delete`.

`-delete` removes a folder only when it's empty. For folders with everything in them, use `rm -r`, and
again look first:

```sh
find . -type d -name node_modules -prune
find . -type d -name node_modules -prune -exec rm -r {} +
```

## Recipes

The largest files:

```run
find shop -type f -printf '%s %p\n' | sort -rn | head -n 3
```

```output
1200000 shop/photos/2026/lamp.jpg
700000 shop/photos/2026/chair.jpg
90000 shop/photos/2025/desk.jpg
```

Empty files and folders:

```run
find shop -empty | sort
```

```output
shop/drafts
shop/logs/empty.log
```

More to copy; change the folder and the names:

```sh
# The ten files changed most recently
find . -type f -printf '%TY-%Tm-%Td %TH:%TM  %p\n' | sort -r | head
# How many files there are
find . -type f | wc -l
# Broken symbolic links
find . -xtype l
# Files that everybody may write to
find . -type f -perm -o+w
# Usual permissions for a website: folders 755, files 644
find site -type d -exec chmod 755 {} +
find site -type f -exec chmod 644 {} +
# Compress logs older than a week
find logs -name '*.log' -mtime +7 -exec gzip {} +
# Copy all photos into one folder (their names must differ)
find photos -name '*.jpg' -exec cp -t all-photos {} +
```

`-printf` and `cp -t` are GNU: on a Mac they don't exist. There, `find` also needs a folder to start
from; here it takes the current one if you leave it out.

## In scripts

`find` also succeeds when it finds nothing. Look at its output instead:

```run
if [ -n "$(find shop -name '*.tmp')" ]; then
  echo "there are leftovers"
else
  echo "all clean"
fi
```

```output
all clean
```

If one match is enough to know, `-print -quit` at the end stops the search there.

For several commands per file, read the names in a loop. The null byte between them keeps every
name in one piece:

```run
find shop -name '*.csv' -print0 |
  while IFS= read -r -d '' file; do
    echo "checking <$file>"
  done | sort
```

```output
checking <shop/prices.csv>
checking <shop/stock list.csv>
```

## Usual mistakes

- **`paths must precede expression`**: the pattern had no quotes, and the shell replaced it with the names
  of files right here. Write `-name '*.log'`. If only one name matches here there's no error, but `find`
  looks for just that name.
- **``missing argument to `-exec'``**: the end of the command is missing. Write `\;` (with the backslash) or
  `{} +`. With `+`, nothing may stand between `{}` and `+`.
- **Pages of `Permission denied`.** Harmless: `find` couldn't look into some folders. Add
  `2> /dev/null`.
- **`-name 'logs/*.log'` finds nothing.** `-name` only sees the last part of the path. Use
  `-path '*/logs/*.log'`.
- **`-o` without parentheses.** In `find . -name '*.a' -o -name '*.b' -delete`, `-delete` only belongs to
  the right-hand side.
- **`find … | xargs rm`** breaks names with spaces in pieces, and may delete something else. Use
  `-exec rm {} +` or `-print0 | xargs -0 rm`.
