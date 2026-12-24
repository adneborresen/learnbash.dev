---
title: "Not a directory"
description: A path or a command needs a folder at this point, but there is a file, or nothing at all. Often the destination folder is missing.
category: Files and permissions
keywords: ["cd: Not a directory", "target is not a directory", "cannot create regular file: Not a directory", ENOTDIR, "cp several files", "mv multiple files"]
related: [commands/cd, commands/cp, commands/mv, errors/is-a-directory, errors/no-such-file-or-directory]
exercises: [find-your-desk, the-interns-logs]
setup: |
  mkdir -p shop/photos
  printf 'lamp,2\n' > shop/orders.csv
  printf 'ring the bank\n' > notes.txt
  printf 'x\n' > lamp.jpg
  printf 'x\n' > desk.jpg
---

## What it means

"Directory" is another word for folder. You can only go into a folder:

```run
cd shop/orders.csv
```

```output
-bash: cd: shop/orders.csv: Not a directory
```

`orders.csv` is a file. To read it, use `cat` or `less`. To go to the folder it's in, leave out the last
part. `dirname` does that for you, for example with a path you pasted:

```run
cd "$(dirname shop/orders.csv)"
pwd
cd ..
```

```output
/home/learner/shop
```

## In the middle of a path

Everything in front of a `/` has to be a folder. If one part is a file, the path can't go on:

```run
cat notes.txt/today
ls notes.txt/
```

```output
cat: notes.txt/today: Not a directory
ls: cannot access 'notes.txt/': Not a directory
```

In the second line, only the `/` at the end is wrong: it says "this is a folder". Check which part is
the file by listing the path piece by piece. A letter at the start of the line tells you: `d` for a
folder, `-` for a file.

```run
ls -ld shop shop/orders.csv
```

```output
drwxr-xr-x … shop
-rw-r--r-- … shop/orders.csv
```

## Several files need a folder to go to

With more than two names, `cp` and `mv` take the last one for the destination, and it has to be a
folder:

```run
mv lamp.jpg desk.jpg notes.txt
```

```output
mv: target 'notes.txt': Not a directory
```

Nothing was moved. The usual reasons are that the destination was forgotten, or that a `*` matched more
than you thought. `echo` shows what a pattern becomes, without running anything:

```run
echo mv *.jpg
```

```output
mv desk.jpg lamp.jpg
```

With exactly two files and no destination, there would be no message at all: `mv *.jpg` would replace
`lamp.jpg` by `desk.jpg`. Give the destination a `/` at the end, and `mv` refuses anything that isn't a
folder:

```run
mv *.jpg shop/photos/
ls shop/photos
```

```output
desk.jpg  lamp.jpg
```

Older versions word it `target 'notes.txt' is not a directory`.

## The destination doesn't exist

With a `/` at the end, `cp` also gives this message when there is nothing of that name:

```run
cp notes.txt archive/
```

```output
cp: cannot create regular file 'archive/': Not a directory
```

Create the folder first:

```run
mkdir -p archive
cp notes.txt archive/
ls archive
```

```output
notes.txt
```

Without the `/`, `cp notes.txt archive` would have created a file called `archive`. `mv` may say
`No such file or directory` instead; the remedy is the same.

## Usual mistakes

- **A space in the destination.** In `mv lamp.jpg desk.jpg my photos`, the last name is `photos`. Write
  `'my photos'`.
- **A file in the way.** After `cp report.txt backup` without such a folder, `backup` is a file, and
  later `cp report.txt backup/` fails with `cannot stat 'backup/'`. Look with `ls -ld backup`, then
  rename the file and create the folder.
- **A program that expects a folder** in its settings, such as `PATH` or a backup's destination, and
  gets the name of a file.
