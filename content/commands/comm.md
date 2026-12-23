---
title: comm
description: Compares two sorted lists and shows what is only in the first, only in the second, or in both.
category: Working with text
keywords: [compare two lists, common lines, lines only in one file, difference between lists, missing lines, intersection, lines not in other file]
usage: comm [OPTION]... FILE1 FILE2
options:
  - flags: ["-1"]
    text: Leave out the lines that are only in the first file.
  - flags: ["-2"]
    text: Leave out the lines that are only in the second file.
  - flags: ["-3"]
    text: Leave out the lines that are in both files.
  - flags: ["--total"]
    text: Print at the end how many lines there are of each kind.
  - flags: ["--output-delimiter"]
    arg: TEXT
    text: Print this text between the columns instead of a tab.
  - flags: ["--nocheck-order"]
    text: Don't complain when the files aren't sorted.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines.
related: [commands/diff, commands/sort, commands/uniq, commands/join, syntax/process-substitution]
exercises: [compare-without-files, in-both-lists, missing-number, only-in-the-first]
setup: |
  printf '%s\n' ada@example.com ben@example.com chen@example.com > may.txt
  printf '%s\n' chen@example.com ada@example.com dora@example.com > june.txt
---

## Compare two lists

Both lists must be sorted. `<(sort …)` does that on the way:

```run
comm <(sort may.txt) <(sort june.txt)
```

```output
		ada@example.com
ben@example.com
		chen@example.com
	dora@example.com
```

The first column holds the lines that are only in the first list, the second those only in the
second, and the third those in both.

## Only one of the columns

The options say what to **leave out**, so you give the two columns you don't want:

| Options | What is left |
|---|---|
| `-23` | only in the first list |
| `-13` | only in the second list |
| `-12` | in both |
| `-3` | in one of them, but not in both |

Who bought something in May, but not in June?

```run
comm -23 <(sort may.txt) <(sort june.txt)
```

```output
ben@example.com
```

And who came back?

```run
comm -12 <(sort may.txt) <(sort june.txt)
```

```output
ada@example.com
chen@example.com
```

## What is it good for?

```sh
# Files that are in one folder, but missing from the other
comm -23 <(cd photos && find . -type f | sort) <(cd backup && find . -type f | sort)
# How many lines the lists have in common
comm -12 <(sort a.txt) <(sort b.txt) | wc -l
```

`comm` is for lists where the order doesn't matter. To see what changed in a text or a settings file,
use `diff`.

## Usual mistakes

- **`file 1 is not in sorted order`**, or a line appears in both the first and the second column: sort
  the files first. Sort them as text, without `-n`.
- **Equal lines are treated as different.** They differ in upper and lower case, or in something you
  can't see, such as a space at the end or a Windows line ending. `cat -A FILE` shows it.
- **Repeated lines** are paired off one by one: twice in the first file and once in the second leaves one
  over. Use `sort -u` if only the different values matter.
