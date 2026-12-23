---
title: mv
description: Moves files and folders to another place, or gives them a new name.
category: Files and folders
keywords: [rename, move, rename file, move file, rename folder, move folder, change file name, "cannot move to a subdirectory of itself"]
usage: mv [OPTION]... SOURCE... DEST
options:
  - flags: ["-i", "--interactive"]
    text: Ask before overwriting a file.
  - flags: ["-n", "--no-clobber"]
    text: Don't overwrite existing files; leave those sources where they are.
  - flags: ["-f", "--force"]
    text: Overwrite without asking, even files you have no write permission for.
  - flags: ["-v", "--verbose"]
    text: Print the old and new name of each file.
  - flags: ["-u"]
    text: Overwrite a file only when the source is newer.
  - flags: ["--update"]
    arg: WHICH
    text: "Choose which existing files are overwritten: all, none, none-fail or older."
  - flags: ["-t", "--target-directory"]
    arg: DIR
    text: Move everything into this folder. Useful when the list of files comes last.
  - flags: ["-T", "--no-target-directory"]
    text: Take the destination as the exact new name, even if a folder with that name exists.
  - flags: ["-b"]
    text: Keep an existing file by renaming it with a ~ at the end before it is overwritten.
  - flags: ["--backup"]
    arg: HOW
    text: Keep existing files under another name before overwriting; numbered gives name.~1~, name.~2~.
related: [commands/cp, commands/rename, commands/rm, syntax/glob]
exercises: [rename-and-clean, the-interns-logs, lower-case-names, only-the-pictures, rename-photos]
setup: |
  mkdir -p done scans/may
  printf 'invoice draft\n' > invoice-draft.txt
  printf 'total 120\n' > report.txt
  printf 'total 95\n' > report-old.txt
  printf 'order\n' | tee order-1.txt order-2.txt order-3.txt > /dev/null
---

## Rename a file

Give the old name, then the new one. A folder is renamed the same way.

```run
mv invoice-draft.txt invoice.txt
mv scans receipts
ls
```

```output
done         order-1.txt  order-3.txt  report-old.txt
invoice.txt  order-2.txt  receipts     report.txt
```

`mv` prints nothing when it worked. `-v` shows each step.

## Move files into a folder

If the last name is an existing folder, the files go into it and keep their names:

```run
mv -v order-*.txt done/
```

```output
renamed 'order-1.txt' -> 'done/order-1.txt'
renamed 'order-2.txt' -> 'done/order-2.txt'
renamed 'order-3.txt' -> 'done/order-3.txt'
```

The slash at the end is a useful habit. If `done` doesn't exist, `mv file done/` fails, while
`mv file done` would rename the file to `done`.

Moving and renaming can happen in one step: `mv report.txt done/june.txt`. To move something back to where
you are, use the dot:

```run
mv done/order-3.txt .
```

Folders need no extra option: `mv` always moves them with everything in them.

## Don't overwrite by accident

If the new name already belongs to a file, `mv` replaces that file without asking. The old contents
are gone. `-i` asks first, `-n` leaves both files as they are:

```run
mv -n report-old.txt report.txt
cat report.txt report-old.txt
```

```output
total 120
total 95
```

`mv` says nothing about the file it left alone. Some versions do, such as the one in Ubuntu 24.04: `mv: not replacing 'report.txt'`, with
exit status 1.

With `--backup=numbered` the file that would be lost gets another name:

```run
mv --backup=numbered report-old.txt report.txt
ls report*
```

```output
report.txt  report.txt.~1~
```

## Rename many files

`mv *.txt *.md` doesn't work: the shell replaces `*.txt` with the names before `mv` starts, and nothing matches
`*.md`. The answer is `target '*.md': No such file or directory`. Use a loop. With `echo` in front it only shows
what it would do:

```run
cd done
for f in *.txt; do echo mv -- "$f" "${f%.txt}.md"; done
for f in *.txt; do mv -- "$f" "${f%.txt}.md"; done
ls
cd ..
```

```output
mv -- order-1.txt order-1.md
mv -- order-2.txt order-2.md
order-1.md  order-2.md
```

`${f%.txt}` is the name without `.txt` at the end. Another way is the `rename` command.

## Usual mistakes

- **`cannot stat 'raport.txt': No such file or directory`.** There is no file with the old name. Check the
  spelling, capitals and the folder you are in.
- **`missing destination file operand`.** Only one name was given. To move something here, add a dot
  at the end.
- **`target 'done': No such file or directory`** or `Not a directory`. With three or more names the
  last must be an existing folder. Create it first with `mkdir`.
- **The folder ended up inside the other one.** If `backup` exists, `mv site backup` makes
  `backup/site`. Delete or rename the old `backup` first, or use `-T`, which fails if it isn't empty.
- **`cannot move 'a' to a subdirectory of itself`.** You tried to put a folder into itself. That also happens with
  `mv * old`, because `*` finds the folder `old` too. Everything else was moved, so you can ignore the message there.
- **`Permission denied`.** To move a file you need write permission in both folders, the old and the new,
  not on the file itself.
- **Moving to another disk takes long.** On the same file system `mv` only changes names. Between two, it
  copies everything and then deletes the originals.
