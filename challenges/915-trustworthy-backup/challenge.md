---
id: trustworthy-backup
title: "Review: a backup to trust"
module: robust-scripts
concept: "Review: a script that works or says that it doesn't"
introduces: []
reuses: ["set -e", "set -u", "usage message", mktemp, trap, "mkdir -p", "--", "|| exit", "${ ##}", "${ %}", arrays, "[ ]", quoted variables]
check: state
edit: [backup.sh]
---

## Story

In November a disk broke, and the shop needed its backups for the first time. For eleven folders all went
well. In the twelfth, half of the contracts were missing: one file couldn't be read, the copying had
stopped there, and nobody had been told. What was worse, this half had replaced a complete backup from
the day before.

## Goal

Write `~/backup.sh`, so that `./backup.sh FOLDER` keeps a copy of a folder that people can rely on.

- **Everything goes well:** all files in the folder are in `~/backups/NAME`, where NAME is the name of the
  folder without the path before it. The script prints `Backup complete: 3 files`, with the right number,
  and ends with status 0.
- **There is an older backup** of the folder: the new one takes its place. A file that is no longer in the
  folder isn't in the backup either.
- **A file can't be copied**, because you aren't allowed to read it or because the disk is full: no
  `Backup complete`, and an exit status other than 0. An older backup stays exactly as it was. If there
  was none, there is still none, and not half of one.
- **It isn't called with exactly one folder:** the line `Usage: ./backup.sh FOLDER` appears on the error
  output, the exit status is 2, and nothing changes.

File and folder names can contain spaces or begin with a dash. The folder may be given with a slash at
the end, as the <kbd>Tab</kbd> key writes it: `./backup.sh invoices/`. If `~/backups` doesn't exist, the
script creates it. After each run, no scratch files are left. The folders contain at least one file, no
hidden files and no other folders.

There are two folders to try it on. `invoices` is easy. In `contracts` there is a file that you aren't
allowed to read, and an older backup exists.

## Hint 1

The order decides everything. As long as something can go wrong, the old backup must not be touched. So
where could the new one grow until it is complete?

## Hint 2

Begin with what can be wrong about the call. Then collect the files in a private place that disappears
by itself if the script ends early. Only when every file has arrived there, make room and put the new
backup in its place.

## Hint 3

Go through the awkward cases one by one: no argument, a file instead of a folder, a slash at the end, a
name with a space, a file called `-r`, a folder called `-old desk`, a file you can't read, with an older
backup and without, and the same folder twice in a row. After each, look into `~/backups` and `/tmp`, and at
the exit status.

## Explanation

The heart of the script is its order: **collect, then replace**.

```sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -- "${files[@]}" "$work"/      # may fail: nothing has been touched yet

rm -rf ~/backups/"$name"          # from here on, the new backup is complete
mv -- "$work" ~/backups/"$name"
```

If `cp` can't copy a file, `set -e` ends the script on that line, the trap removes the half-filled
scratch folder, and the old backup never notices. You can use this pattern wherever a result must be
whole or not there at all: write to a scratch file first, then `mv` it to its real name.

What each part of the script protects you from:

| Part | Without it |
|---|---|
| `set -e` | "Backup complete" after a failed copy |
| Checking `$#` and `-d` | a backup of nothing, under a strange name |
| `mktemp`, `trap` | half a backup, or scratch folders that fill the disk |
| `rm -rf` before `mv` | `mv` puts the new folder **into** the old one, because it exists |
| `folder=${1%/}` | with `invoices/`, `${1##*/}` is empty, and `rm -rf ~/backups/""` deletes all backups |
| `--` or `./*`, and quotes | a file called `-r` or `wide saw.txt` stops it |

The last but one is the accident from the beginning of this part once more. That's why many people write
`rm -rf ~/backups/"${name:?}"`: it stops if the name is empty for any reason.

If `/tmp` is on another disk, `mv` has to copy the files again, which takes time and can fail. Then make
the scratch folder beside its destination: `mktemp -d ~/backups/new.XXXXXX` replaces the `X`s with
random characters.

Why not look first whether every file can be read, and then replace the old backup right away? Because
a copy can also fail half way, for example when the disk is full. Only a finished copy proves that it
could be made.

The script has a limit, too: `*` leaves out hidden files, whose names begin with a dot.
`cp -r -- "$folder"/. "$work"/` takes them along, and `find "$work" -type f | wc -l` counts them as well.

A script like this is worth ten that work on good days. And try it out once more from the other end: a
backup is only a backup when you have taken a file back out of it.
