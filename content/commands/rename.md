---
title: rename
description: Renames many files at once by replacing a part of their names.
category: Files and folders
keywords: [rename multiple files, batch rename, bulk rename, change extension, replace in file names]
usage: rename [OPTION]... EXPRESSION REPLACEMENT FILE...
options:
  - flags: ["-n", "--no-act"]
    text: Change nothing; with -v, show what would be renamed.
  - flags: ["-v", "--verbose"]
    text: Print the old and new name of each file.
  - flags: ["-a", "--all"]
    text: Replace the text everywhere in each name, not only the first time it occurs.
  - flags: ["-l", "--last"]
    text: Replace the text only where it occurs last in each name.
  - flags: ["-o", "--no-overwrite"]
    text: Don't overwrite existing files.
  - flags: ["-i", "--interactive"]
    text: Ask before overwriting an existing file.
  - flags: ["-s", "--symlink"]
    text: Change where symbolic links point to, not their names.
related: [commands/mv, commands/basename, syntax/for-loop, syntax/string-operations, syntax/glob]
exercises: [rename-them-all]
setup: |
  mkdir -p photos scans
  touch photos/IMG_01.jpeg photos/IMG_02.jpeg photos/IMG_03.jpeg
  touch 'scans/may invoice 1.pdf' 'scans/may invoice 2.pdf'
---

## Two programs called rename

There are two, and they are used differently. `rename --version` tells you which one you have.

| | `rename` from util-linux | `rename` written in Perl |
|---|---|---|
| Usually on | Fedora, Red Hat, Arch | Debian, Ubuntu |
| Call | `rename old new files` | `rename 's/old/new/' files` |

This page describes the first, which is on this machine. The Perl version is shown further down.

## See what would happen

Give the text to replace, the new text, then the files. `-n` changes nothing, `-v` shows the new names:

```run
cd photos
rename -nv .jpeg .jpg *.jpeg
```

```output
`IMG_01.jpeg' -> `IMG_01.jpg'
`IMG_02.jpeg' -> `IMG_02.jpg'
`IMG_03.jpeg' -> `IMG_03.jpg'
```

If the list is right, run it again without `-n`:

```run
rename .jpeg .jpg *.jpeg
rename IMG_ lamp- *.jpg
ls
```

```output
lamp-01.jpg  lamp-02.jpg  lamp-03.jpg
```

The text is taken literally: a dot is a dot, and there are no patterns.

## Replace every space

Only the first occurrence in each name is replaced. `-a` replaces all:

```run
cd ../scans
rename -a ' ' '-' *.pdf
ls
```

```output
may-invoice-1.pdf  may-invoice-2.pdf
```

An empty replacement removes the text: `rename lamp- '' *.jpg`.

## Don't overwrite existing files

If two files would get the same name, or the new name already exists, the existing file is overwritten and its
contents are gone. `-o` skips such files:

```run
touch june.pdf july.pdf
rename -vo july june july.pdf
ls
```

```output
Skipping existing file: `june.pdf'
july.pdf  june.pdf  may-invoice-1.pdf  may-invoice-2.pdf
```

## The Perl version

On Debian and Ubuntu, install it with `sudo apt install rename`. It takes a substitution like the one in `sed`,
with regular expressions, and also has `-n` to try it first:

```sh
rename -n 's/\.jpeg$/.jpg/' *.jpeg
rename 's/ /-/g' *.pdf
```

## Without rename

A loop with `mv` works everywhere, and lets you see each command first with `echo`:

```run
for f in *.pdf; do echo mv -- "$f" "2025-$f"; done
```

```output
mv -- july.pdf 2025-july.pdf
mv -- june.pdf 2025-june.pdf
mv -- may-invoice-1.pdf 2025-may-invoice-1.pdf
mv -- may-invoice-2.pdf 2025-may-invoice-2.pdf
```

## Usual mistakes

- **`rename *.jpeg *.jpg`** doesn't do what it seems to say. The shell replaces both patterns with file
  names before `rename` starts.
- **Nothing happens, and there is no message.** The text must match exactly, including capitals: `.JPG` is not
  `.jpg`. A command for the other version, such as `rename 's/a/b/' *`, does nothing here either.
- **`rename txt md *`** changes the first `txt` in each name, also in the middle of it. Include the dot, and
  add `-l` to change only the last one.
