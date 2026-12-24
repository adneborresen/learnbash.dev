---
id: hidden-config
title: A hidden file
kind: drill
level: Easy
topics: [files]
check: state
---

## Task

`~/old-home` is a copy of the home folder on your old computer. The program that prints the parcel
labels kept its settings there, in a **hidden file** with `labels` somewhere in its name.

Copy that file into your new home folder, `~`. It keeps its name, so it is hidden there too.

- Copy nothing else. The old home folder has more hidden files, and your new `~/.bashrc` must not be
  replaced by the old one.
- Leave `~/old-home` as it is.

For example, if the file were called `.printer-labels`, there would be a file `~/.printer-labels` at
the end, with the same contents as `~/old-home/.printer-labels`.

## Hint 1

A file is hidden when its name starts with a dot. A plain list of the folder leaves such names out,
but you can ask for all of them. Look closely: one of the names with `labels` belongs to a folder,
and one isn't hidden.

## Hint 2

`ls -lA ~/old-home` shows every name, and the first character of a line is `d` for a folder. Then
copy the one file by its complete name, dot included: `cp ~/old-home/.NAME ~/`.

## Explanation

```sh
ls -lA ~/old-home
cp ~/old-home/.labels.conf ~/
```

Hidden files are ordinary files. The only special thing is the dot at the start of the name: `ls`
leaves those names out unless you ask for them, with `-a` (all) or `-A` (all except `.` and `..`).
Once you know the name, `cp` treats the file like any other.

The shell leaves them out as well. `*` doesn't match a name that starts with a dot, so
`cp ~/old-home/*labels* ~` copies only `labels.conf`, the sample file next to it. If the pattern
starts with a dot too, it finds the hidden names: `ls -d ~/old-home/.*labels*`.

The usual mistake is copying everything because one file is missing:

```sh
cp -r ~/old-home/. ~
```

This does bring the settings. It also replaces your new `.bashrc` with the old one, without asking.
`cp -i` asks before it overwrites a file, and `cp -n` skips files that already exist.

When you don't know the folder a hidden file is in, `find` helps. It doesn't care about the dot:

```sh
find ~/old-home -type f -name '.*labels*'
```
