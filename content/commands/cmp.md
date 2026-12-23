---
title: cmp
description: Checks whether two files are exactly the same, byte by byte, and says where the first difference is.
category: Working with text
keywords: [are two files identical, compare binary files, compare bytes, same file]
usage: cmp [OPTION]... FILE1 [FILE2]
options:
  - flags: ["-s", "--quiet", "--silent"]
    text: Print nothing; only the exit status says whether the files are the same.
  - flags: ["-l", "--verbose"]
    text: Print the position and the values of every byte that differs.
  - flags: ["-b", "--print-bytes"]
    text: Show the bytes that differ.
  - flags: ["-n", "--bytes"]
    arg: NUM
    text: Compare only this many bytes from the start.
  - flags: ["-i", "--ignore-initial"]
    arg: NUM
    text: Skip this many bytes at the start of both files.
related: [commands/diff, commands/sha256sum, commands/comm, syntax/if]
exercises: []
setup: |
  printf 'photo of a lamp, 640x480\n' > lamp.jpg
  cp lamp.jpg copy.jpg
  printf 'photo of a desk, 640x480\n' > desk.jpg
  printf 'photo of a lamp' > broken.jpg
---

## Are they the same?

```run
cmp lamp.jpg copy.jpg
cmp lamp.jpg desk.jpg
```

```output
lamp.jpg desk.jpg differ: char 12, line 1
```

No output means that the files are the same, whatever their names and dates. Otherwise `cmp` says where
the first difference is; many systems write `byte 12`. It works for every kind of file: photos, archives,
programs.

If one file ends early, for example after an interrupted copy, it says so:

```run
cmp lamp.jpg broken.jpg
```

```output
cmp: EOF on ‘broken.jpg’ after byte 15, in line 1
```

## In scripts

`-s` prints nothing. The exit status is 0 if the files are the same, 1 if they differ, and 2 if one can't
be read:

```run
if cmp -s lamp.jpg copy.jpg; then echo "the copy is good"; fi
```

```output
the copy is good
```

This is also how to replace a file only when there is something new, so that its date doesn't change
for nothing:

```sh
cmp -s new.conf shop.conf || cp new.conf shop.conf
```

## Which command for which question?

| Question | Command |
|---|---|
| Are these two files the same? | `cmp -s` |
| Which lines changed? | `diff` |
| Is this file the same as one on another machine? | `sha256sum` on both |
| Which files differ in two folders? | `diff -rq` |

## Usual mistakes

- **A missing file counts as "not the same".** `cmp -s a b || …` also runs the second part when `b` doesn't
  exist (exit status 2). In the example above that is what you want. Elsewhere, look at `$?`.
- **Looking for the changed line with `cmp`.** It only knows the position of the first one. `diff` shows
  them all.
