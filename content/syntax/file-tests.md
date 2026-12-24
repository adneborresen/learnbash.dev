---
title: "File tests: `-f`, `-d`, `-e`, `-s`"
description: Check whether a file or folder exists, is empty, can be read, or is newer than another one.
category: Tests and decisions
keywords: [check if file exists, check if directory exists, file not exists, folder exists, file is empty, folder is empty, newer than, if file exists, if directory exists]
related: [syntax/if, syntax/test, commands/test, commands/stat, syntax/redirect-output]
exercises: [is-it-there, safe-to-repeat, release-check]
setup: |
  mkdir -p site
  printf 'name=shop\n' > shop.conf
  : > errors.log
  printf 'GET /lamp\n' > access.log
  printf 'old\n' > site/index.html
  touch -d '2026-05-01 09:00' site/index.html
  printf 'new\n' > index.draft
  touch -d '2026-05-02 09:00' index.draft
  ln -s old-photos photos
---

## Does the file exist?

```run
if [[ -f shop.conf ]]; then
  echo "using shop.conf"
else
  echo "shop.conf is missing" >&2
fi
```

```output
using shop.conf
```

For a folder, use `-d`. An exclamation mark asks the opposite:

```run
if [[ ! -d backup ]]; then
  mkdir backup
  echo "created backup"
fi
```

```output
created backup
```

(`mkdir -p backup` does the same without a test: it's silent when the folder is already there.)

In a script for `sh`, use single brackets and quotes: `[ -f "$file" ]`. The tests below are the same there.

## All the useful tests

| Test | True if the path |
|---|---|
| `-e` | exists, whatever it is |
| `-f` | is a normal file |
| `-d` | is a folder |
| `-s` | is a file with something in it: its size is above zero |
| `-r` | can be read by you |
| `-w` | can be changed by you |
| `-x` | can be run by you; for a folder: can be entered |
| `-L` | is a symbolic link |
| `-O` | belongs to you |

They all follow symbolic links, except `-L`: `-f` is true for a link to a file.

| Test | True if |
|---|---|
| `a -nt b` | `a` was changed later than `b`, or only `a` exists |
| `a -ot b` | `a` was changed earlier than `b`, or only `b` exists |
| `a -ef b` | both names lead to the same file |

## Is there anything in it?

`-s` tells an empty file from one with contents, for example to report errors only when there are any:

```run
if [[ -s errors.log ]]; then cat errors.log; else echo "no errors"; fi
```

```output
no errors
```

For a folder, `-s` doesn't help: it's usually true for an empty one too. Ask whether `ls -A`, which lists
everything in it, prints anything:

```run
if [[ -z $(ls -A backup) ]]; then echo "backup is empty"; fi
```

```output
backup is empty
```

## Only when something has changed

```run
if [[ index.draft -nt site/index.html ]]; then
  cp index.draft site/index.html
  echo "site updated"
fi
```

```output
site updated
```

## Several files

A test takes one path. For more, use a loop, or join the tests:

```run
for file in shop.conf errors.log prices.csv; do
  [[ -e $file ]] || echo "missing: $file"
done
```

```output
missing: prices.csv
```

To ask whether *any* file matches a pattern, let the shell expand it into an array and look at the first
name:

```run
logs=(*.log)
[[ -e ${logs[0]} ]] && echo "log files: ${#logs[@]}"
```

```output
log files: 2
```

If nothing matches, the pattern stays as it is, and no file is called `*.log`.

## A link that leads nowhere

`photos` is a link to a folder that no longer exists. `-e` follows it and says no, but the name is taken:

```run
[[ -e photos ]] || echo "-e says no"
[[ -L photos ]] && echo "-L says there is a link"
```

```output
-e says no
-L says there is a link
```

## Usual mistakes

- **`-f` for "exists".** It's false for folders and devices. When anything counts, use `-e`.
- **`[[ -f "~/shop.conf" ]]` is false**, although the file is there. In quotes, `~` stays a plain character.
  Write `~/shop.conf` without quotes, or `"$HOME/shop.conf"`.
- **`[[ -f *.log ]]` is false.** Inside `[[ ]]`, a pattern isn't turned into names. Use the array above.
- **`[ -f $file ]` with an empty `$file` is true.** What remains is `[ -f ]`, and `[` says yes to any single word,
  here `-f`. Quote it, or use `[[ ]]`.
- **A test is no guarantee.** The file can disappear directly afterwards, so still check whether `cp` or
  `rm` worked.
