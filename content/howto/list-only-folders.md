---
title: How do I list only the folders?
description: Show the folders in a folder without the files, with ls -d */ or find, with hidden ones, and loop over them in a script.
category: Files and folders
keywords: [list directories only, show only directories, ls only folders, "ls -d */", subfolders, loop over directories, list only files, run command in all subfolders]
related: [commands/ls, commands/find, commands/tree, syntax/glob, howto/count-files]
exercises: [once-for-each, the-right-kind]
setup: |
  mkdir -p shop/photos/2025 shop/photos/2026 'shop/old orders' shop/.git
  touch shop/index.html shop/prices.csv shop/photos/lamp.jpg
---

```run
cd shop
ls -d */
```

```output
'old orders/'   photos/
```

The slash after the `*` makes the shell choose only folders. `-d` shows the folders themselves; without it, `ls` would
list what is in each of them. For another folder, write its name in front: `ls -d shop/*/`.

With details, one per line: `ls -ld */`.

## With hidden folders

`*` leaves out names that begin with a dot. `find` doesn't:

```run
find . -mindepth 1 -maxdepth 1 -type d | sort
```

```output
./.git
./old orders
./photos
```

`-type d` stands for folders (directories), `-maxdepth 1` stays in this folder, and `-mindepth 1` leaves out the folder
itself.

## All folders below

`tree -d` draws them. Without `tree`, `find . -type d` gives a list:

```run
tree -d
```

```output
.
├── old orders
└── photos
    ├── 2025
    └── 2026

5 directories
```

## In a loop

`${d%/}` is the name without the slash at the end:

```run
for d in */; do
  echo "Folder: ${d%/}"
done
```

```output
Folder: old orders
Folder: photos
```

If there may be no folder at all, begin the loop with `[ -d "$d" ] || continue`. Otherwise it runs once with the name
`*/`.

To run a command in each folder, go into it inside round brackets. After them, the loop is back where it was:

```run
for d in */; do
  (cd "$d" && pwd)
done
```

```output
/home/learner/shop/old orders
/home/learner/shop/photos
```

## The other way round: only files

```run
find . -maxdepth 1 -type f | sort
```

```output
./index.html
./prices.csv
```

## Usual mistakes

- **`ls -d`** without a name shows only a dot: the folder you're in.
- **`ls: cannot access '*/': No such file or directory`** means that there is no folder here.
- **`ls -l | grep '^d'`** is fine for a look. In a script, don't cut names out of it: spaces get in the way.
- **A link to a folder** is listed by `*/` too, but not by `find -type d`.
