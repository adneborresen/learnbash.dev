---
title: dos2unix
description: Converts the line endings of a text file from Windows to Linux; unix2dos goes the other way.
category: Working with text
keywords: [crlf to lf, windows line endings, unix2dos, "^M", carriage return, convert text file, "$'\\r' command not found", remove cr, file from windows]
usage: dos2unix [OPTION]... [FILE]...
options:
  - flags: ["-u"]
    text: Convert to Linux line endings, which dos2unix does anyway. Only BusyBox's version has this option.
  - flags: ["-d"]
    text: Convert to Windows line endings, like unix2dos. Only BusyBox's version has this option.
related: [howto/windows-line-endings, errors/bad-interpreter, commands/iconv, commands/tr, commands/sed]
exercises: [script-wont-start]
setup: |
  mkdir export
  printf '#!/bin/bash\r\necho "3 orders packed"\r\n' > pack.sh
  chmod +x pack.sh
  printf 'sku;stock\r\nlamp;12\r\nbookend;5\r\n' > export/stock.csv
  printf 'sku;price\r\nlamp;29\r\n' > export/prices.csv
  printf 'sku;box\nlamp;M\n' > export/boxes.csv
---

## Convert a file

A script that was saved on Windows doesn't start:

```run
./pack.sh
dos2unix pack.sh
./pack.sh
```

```output
-bash: ./pack.sh: cannot execute: required file not found
3 orders packed
```

Windows ends each line with two characters, `\r\n`, Linux only with `\n`. `dos2unix` removes the `\r`. It changes the file
**itself**, and nothing else in it. A file that has Linux line endings already stays as it is, so running it twice does no harm.

## Look first

`grep -l` with `$'\r'`, the character in Bash's spelling, lists the files that contain it. `cat -A` shows it as `^M`:

```run
grep -l $'\r' export/*
head -n 2 export/stock.csv | cat -A
```

```output
export/prices.csv
export/stock.csv
sku;stock^M$
lamp;12^M$
```

## Several files

```run
dos2unix export/*.csv
grep -l $'\r' export/* || echo "all converted"
```

```output
all converted
```

For all scripts in a folder and the folders inside it: `find . -name '*.sh' -exec dos2unix {} +`. Give it only text. In a photo or
an archive the same byte means something else, and the file would be damaged.

## Keep the original

Without a file name, `dos2unix` works in a pipe, so you can write the result to a new file:

```run
printf 'lamp;12\r\n' | dos2unix | cat -A
dos2unix < pack.sh > pack-linux.sh
```

```output
lamp;12$
```

## For somebody on Windows

`unix2dos` adds the `\r`. Most programs on Windows get along without it, but some import functions and old editors show the
whole text as one line:

```run
unix2dos export/prices.csv
head -n 1 export/prices.csv | cat -A
```

```output
sku;price^M$
```

## The version from your package manager

This machine has the small version from BusyBox. The usual one, from `sudo apt install dos2unix` or
`sudo dnf install dos2unix`, can do more:

| Command | What it does |
|---|---|
| `dos2unix -ic *.csv` | lists the files it would convert, and changes nothing |
| `dos2unix -n in.csv out.csv` | writes to a new file |
| `dos2unix -k report.csv` | keeps the file's date |

It has no `-d`, and its `-u` means something else, so use the name `unix2dos` for the other direction. It reports each file it
converts, and skips binary files on its own:

```
dos2unix: converting file pack.sh to Unix format...
```

It also removes the invisible mark (BOM) that some Windows programs put at the beginning of a file.

## Usual mistakes

- **`dos2unix: command not found`.** It's rarely there from the start. Install it, or use `sed -i 's/\r$//' FILE`, which is on
  every Linux system.
- **The line endings are right, but a program doesn't recognise the first word or column.** The file may begin with a [BOM](/guides/characters-and-bytes/#a-mark-at-the-beginning-the-bom):
  `head -c 3 FILE | xxd` shows `efbb bf`. `sed -i '1s/^\xEF\xBB\xBF//' FILE` removes it.
- **Strange signs instead of `ä` or `é`.** That's the encoding, not the line endings. See [`iconv`](/commands/iconv/).
- **The `\r` keeps coming back.** Your editor or Git writes it again. How to stop that is under
  [How do I remove Windows line endings?](/howto/windows-line-endings/)
