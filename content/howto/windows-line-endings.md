---
title: How do I remove Windows line endings?
description: "Find and remove the invisible \\r that Windows editors put at the end of every line, which breaks scripts and comparisons."
category: Files and folders
keywords: [crlf to lf, dos2unix, carriage return, "^M", "$'\\r' command not found", convert line endings, "\\r\\n", bad interpreter ^M]
related: [errors/bad-interpreter, commands/tr, commands/sed, commands/cat, howto/trim-spaces]
exercises: [script-wont-start, edit-the-file-itself]
setup: |
  mkdir -p scripts/old
  printf '#!/bin/bash\r\ncd /srv\r\necho "3 orders"\r\n' > scripts/report.sh
  printf '#!/bin/bash\r\necho "done"\r\n' > 'scripts/old/clean up.sh'
  printf '#!/bin/bash\necho "fine"\n' > scripts/send.sh
  printf 'desk lamp;12\r\nbookend;5\r\n' > stock.csv
---

```sh
sed -i 's/\r$//' report.sh
```

Windows ends a line with two characters, `\r` and `\n`, Linux only with `\n`. The rest, `\r`, stays at the end of each
line, where Bash takes it for a part of the command. The line above removes it, and changes nothing in a file that
doesn't have any.

```run
bash scripts/report.sh
sed -i 's/\r$//' scripts/report.sh
bash scripts/report.sh
```

```output
scripts/report.sh: line 2: cd: $'/srv\r': No such file or directory
3 orders
3 orders
```

The first run looked for a folder called `/srv\r`. Other signs are `$'\r': command not found`, which comes from an
empty line, and [`bad interpreter`](/errors/bad-interpreter/) when you start the script with `./`.

## Does the file have them?

You can't see `\r`. `cat -A` shows it as `^M`, and the end of the line as `$`:

```run
head -n 1 stock.csv | cat -A
```

```output
desk lamp;12^M$
```

In Bash, `$'\r'` is this character. So `grep` can list all files that contain it:

```run
grep -rlI $'\r' . | sort
```

```output
./scripts/old/clean up.sh
./stock.csv
```

`-I` skips photos and programs, in which the same byte means something else.

## All files of a folder

Look at the list above, then hand it to `sed`. `-Z` and `-0` keep names with spaces whole:

```run
grep -rlIZ $'\r' scripts | xargs -0 -r sed -i 's/\r$//'
grep -rlI $'\r' .
```

```output
./stock.csv
```

## Data that you only read

A script that gets such files again and again can leave them as they are and remove the character on the way:

```run
tr -d '\r' < stock.csv | cat -A
```

```output
desk lamp;12$
bookend;5$
```

In a `while read` loop, `count=${count%$'\r'}` does it for the last column.

## So that they don't come back

Tell your editor to save with `LF` instead of `CRLF`; in VS Code, that's in the bar at the bottom right. In a Git
repository, a file called `.gitattributes` with the line `*.sh text eol=lf` keeps scripts right on every machine.

## Usual mistakes

- **`tr -d '\r' < report.sh > report.sh`** leaves an empty file. Write to a new one, or use `sed -i`.
- **`dos2unix: command not found`.** The program does the same, but has to be installed on most systems. `sed` is
  there already.
- **On a Mac**, `sed` may take `\r` for the letter `r`. Use `tr -d '\r' < report.sh > new.sh`.
- **A program on Windows needs them.** `sed 's/$/\r/' list.csv > windows.csv` adds them.
