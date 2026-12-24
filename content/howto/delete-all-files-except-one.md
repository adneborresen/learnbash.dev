---
title: How do I delete all files except one?
description: Delete everything in a folder but one file, several files or one kind of file, with find or with !(…), after a look at the list.
category: Files and folders
keywords: [delete everything except, rm exclude, remove all but one, rm except file, delete all other files, keep only one file, extglob rm, inverse match]
related: [commands/find, commands/rm, syntax/shopt, howto/empty-a-folder, howto/delete-old-files]
exercises: [clear-out-the-old, but-not-those]
setup: |
  mkdir -p export/photos cleanup
  touch export/prices.csv export/orders.csv export/notes.txt 'export/old prices.txt' export/.draft
  touch export/photos/lamp.jpg
  touch cleanup/keep.txt cleanup/a.log cleanup/b.log
---

```sh
find . -maxdepth 1 -type f ! -name prices.csv
find . -maxdepth 1 -type f ! -name prices.csv -delete
```

Go into the folder first. The first line only lists what would be deleted: all files but `prices.csv`. If the list is
right, run it again with `-delete` at the end. There is no undo.

```run
cd ~/export
find . -maxdepth 1 -type f ! -name prices.csv | sort
```

```output
./.draft
./notes.txt
./old prices.txt
./orders.csv
```

`!` means "not". `-maxdepth 1` stays in this folder and `-type f` takes only files, so the folder `photos` and everything
in it isn't touched. Hidden files such as `.draft` are included. If you want to keep them, add `! -name '.*'`.

If you aren't sure that nobody needs the files, only move them away: `mkdir ../old`, and then
`-exec mv -t ../old {} +` instead of `-delete`.

## Keep several files

Repeat `! -name`. A pattern goes in quotes:

```run
find . -maxdepth 1 -type f ! -name '*.csv' ! -name '.*' | sort
find . -maxdepth 1 -type f ! -name '*.csv' ! -name '.*' -delete
ls -A
```

```output
./notes.txt
./old prices.txt
.draft  orders.csv  photos  prices.csv
```

To keep the newest files, whatever they're called, see
[deleting old files](/howto/delete-old-files/).

## Delete the other folders too

`-delete` can't remove a folder that has something in it. `rm -r` can. Again, look first:

```run
find . -mindepth 1 -maxdepth 1 ! -name prices.csv | sort
find . -mindepth 1 -maxdepth 1 ! -name prices.csv -exec rm -r {} +
ls -A
```

```output
./.draft
./orders.csv
./photos
prices.csv
```

`-mindepth 1` leaves out the folder itself, the dot.

## Shorter: `!(…)`

Bash has a pattern for "everything except". Try it with `ls` before `rm`:

```run
cd ~/cleanup
shopt -s extglob
ls -d !(keep.txt)
rm -- !(keep.txt)
ls
```

```output
a.log  b.log
keep.txt
```

`!(keep.txt|*.csv)` keeps several. Compared with `find`, hidden files stay, and `rm` refuses folders with a message. The
`--` makes sure that `rm` doesn't take a file name with a dash in front for an option.

`shopt -s extglob` switches these patterns on. At the prompt they often are already. In a script, put it on a line of its
own, before the first such pattern.

## Usual mistakes

- **Without `-maxdepth 1`**, `find` goes through all folders below and deletes there too.
- **`-delete` at the beginning** deletes everything: `find` works from left to right.
- **`-name` with a path**, as in `! -name ./prices.csv`, matches no file, so the one you want to keep is deleted as well.
  `find` warns that `-name` "matches against basenames only", and goes on. Write only the name.
- **`-bash: !: event not found`**, or in a script ``syntax error near unexpected token `('``: `extglob` is off.
- **`rm !(keep.txt)` in the wrong folder.** `pwd` shows where you are. In a script, stop when `cd` fails or
  when the variable is empty: `cd "${dir:?}" || exit 1`.
