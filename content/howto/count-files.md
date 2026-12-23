---
title: How do I count the files in a folder?
description: Count the files in one folder or in all folders below it, only those of one kind, or for each folder on its own.
category: Files and folders
keywords: [number of files, count files in directory, how many files, ls wc -l, count files recursively, files per folder, count jpg files]
related: [commands/wc, commands/find, howto/biggest-files-and-folders, howto/is-the-folder-empty, syntax/arrays]
exercises: [the-right-kind, count-by-extension]
setup: |
  mkdir -p 'photos/desk lamps' photos/2025
  touch photos/shelf.jpg photos/tray.jpg photos/notes.txt photos/.hidden
  touch 'photos/desk lamps/'{red,blue,green}' lamp.jpg' photos/2025/chair.jpg
---

```sh
find photos -type f | wc -l
```

`find` prints one line for each file, in this folder and all folders inside it, and `wc -l` counts the lines.
`-type f` means only files, not folders. `-maxdepth 1` stays in the folder itself:

```run
find photos -type f | wc -l
find photos -maxdepth 1 -type f | wc -l
```

```output
8
4
```

The second number contains `.hidden`. `ls photos | wc -l` is shorter, but counts something else: folders too, and
no hidden files.

```run
ls photos | wc -l
```

```output
5
```

## Only one kind

```run
find photos -type f -name '*.jpg' | wc -l
```

```output
6
```

`-iname` counts `.JPG` too. How many there are of each kind is number 4 of the
[one-liners](/guides/one-liners/).

## For each folder

```run
for d in photos/*/; do
  printf '%5d  %s\n' "$(find "$d" -type f | wc -l)" "$d"
done
```

```output
    1  photos/2025/
    3  photos/desk lamps/
```

If a disk is full of small files, `du --inodes` finds the folder they are in:
`du --inodes -x /var 2> /dev/null | sort -rn | head`.

## In a script

For the files of one folder, Bash can do it alone, with an array. `nullglob` makes the array empty when nothing
matches:

```run
shopt -s nullglob
images=(photos/*.jpg)
shopt -u nullglob
echo "${#images[@]} images"
```

```output
2 images
```

## Usual mistakes

- **One too many** with `ls -l | wc -l`: the first line of `ls -l` is the `total`.
- **The array has 1 element, but there is no such file.** Without `nullglob`, the pattern itself stays in it.
- **A line break in a name** counts twice. Such names are rare. If you must be exact, print one character for each
  file and count those: `find photos -type f -printf '.' | wc -c`.
