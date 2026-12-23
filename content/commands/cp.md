---
title: cp
description: Copies files, and with -r whole folders, to another place or another name.
category: Files and folders
keywords: [copy, copy file, copy folder, duplicate file, backup file, copy directory, copy recursively, copy hidden files]
usage: cp [OPTION]... SOURCE... DEST
options:
  - flags: ["-r", "-R", "--recursive"]
    text: Copy folders with everything in them.
  - flags: ["-a", "--archive"]
    text: Copy folders with everything in them and keep dates, permissions, owners and links.
  - flags: ["-i", "--interactive"]
    text: Ask before overwriting a file.
  - flags: ["-n", "--no-clobber"]
    text: Skip files that already exist at the destination instead of overwriting them.
  - flags: ["-u"]
    text: Overwrite a file only when the source is newer than the copy.
  - flags: ["--update"]
    arg: WHICH
    text: "Choose which existing files are overwritten: all, none, none-fail or older."
  - flags: ["-v", "--verbose"]
    text: Print the name of each file that is copied.
  - flags: ["-p"]
    text: Keep the permissions, owner and dates of the original.
  - flags: ["--preserve"]
    arg: LIST
    text: Keep the listed properties of the original, such as mode,timestamps or all.
  - flags: ["-t", "--target-directory"]
    arg: DIR
    text: Copy everything into this folder. Useful when the list of files comes last.
  - flags: ["-T", "--no-target-directory"]
    text: Take the destination as the copy's exact name, even if a folder with that name exists.
  - flags: ["-b"]
    text: Keep an existing file by renaming it with a ~ at the end before it is overwritten.
  - flags: ["--backup"]
    arg: HOW
    text: Keep existing files under another name before overwriting; numbered gives name.~1~, name.~2~.
  - flags: ["-f", "--force"]
    text: Delete a destination file that can't be opened for writing, and try again.
  - flags: ["-L", "--dereference"]
    text: Copy the files that symbolic links point to instead of the links.
  - flags: ["-P", "--no-dereference"]
    text: Copy symbolic links as links.
  - flags: ["-d"]
    text: Copy symbolic links as links, and keep hard links between the copied files.
  - flags: ["-l", "--link"]
    text: Make hard links instead of copies.
  - flags: ["-s", "--symbolic-link"]
    text: Make symbolic links instead of copies.
  - flags: ["-x", "--one-file-system"]
    text: Don't go into folders that are on another disk or file system.
  - flags: ["--parents"]
    text: Recreate the source's whole path inside the destination folder.
related: [commands/mv, commands/rsync, commands/ln, syntax/brace-expansion, guides/backups]
exercises: [make-a-backup, names-with-spaces]
setup: |
  mkdir -p site/css archive
  printf 'port=80\n' > shop.conf
  printf 'lamp,49\n' > prices.csv
  printf '<h1>Shop</h1>\n' > site/index.html
  printf 'h1 { color: navy }\n' > site/css/main.css
  printf 'SECRET=example\n' > site/.env
  printf 'port=8080\n' > new.conf
  touch -d '2025-03-04 09:30' shop.conf prices.csv
---

## Copy a file

The original comes first, the copy second.

```run
cp shop.conf shop.conf.bak
ls
```

```output
archive  new.conf  prices.csv  shop.conf  shop.conf.bak  site
```

If the second name is an existing folder, the copy goes into it and keeps its name. With several
files, the last name has to be a folder:

```run
cp -v shop.conf prices.csv archive
```

```output
'shop.conf' -> 'archive/shop.conf'
'prices.csv' -> 'archive/prices.csv'
```

A dot stands for the current folder: `cp /etc/hosts .` copies the file to where you are.

## Copy a folder

`cp` leaves folders out unless you add `-r`:

```run
cp site site-backup
cp -r site site-backup
ls site-backup
```

```output
cp: -r not specified; omitting directory 'site'
css  index.html
```

What happens next depends on whether the destination exists. The first time, `site-backup` was created as a
copy of `site`. The second time it exists, so the copy goes *into* it:

```run
cp -r site site-backup
ls site-backup
```

```output
css  index.html  site
```

A slash after the source, `cp -r site/ site-backup`, makes no difference here. On macOS and in `rsync` it does:
there it means the contents of the folder.

To copy the contents of a folder into an existing one, put `/.` after the source. That includes
hidden files, which `site/*` would leave out:

```run
mkdir release
cp -r site/. release
ls -A release
```

```output
.env  css  index.html
```

## Don't overwrite by accident

`cp` replaces an existing file without asking, and there is no undo. `-i` asks first:

```sh
cp -i new.conf shop.conf
```

```
cp: overwrite 'shop.conf'?
```

Type `y` and Enter to overwrite; anything else keeps the file. Other ways to be careful: `-n` skips
files that exist, and `--backup=numbered` keeps the old version:

```run
cp --backup=numbered new.conf shop.conf
ls shop.conf*
cat shop.conf
```

```output
shop.conf  shop.conf.bak  shop.conf.~1~
port=8080
```

## Keep dates and permissions

A copy belongs to you and gets the current time. `-p` keeps the original's date, permissions and,
if you are root, its owner. For whole folders use `-a`, which includes `-r` and also keeps links:

```run
cp -p prices.csv prices-kept.csv
cp prices.csv prices-now.csv
ls -l prices*
```

```output
-rw-r--r-- 1 learner learner 8 Mar  4  2025 prices-kept.csv
-rw-r--r-- 1 learner learner 8 … prices-now.csv
-rw-r--r-- 1 learner learner 8 Mar  4  2025 prices.csv
```

## A quick backup copy

Braces save typing the name twice. `cp shop.conf{,.old}` becomes `cp shop.conf shop.conf.old`:

```run
cp -v shop.conf{,.old}
```

```output
'shop.conf' -> 'shop.conf.old'
```

## Usual mistakes

- **`cannot stat 'shop.cfg': No such file or directory`.** There is no original with this name. Check the
  spelling, and with `pwd` whether you are in the right folder.
- **`missing destination file operand`.** Only one name was given. To copy to the current folder, add
  the dot at the end.
- **`target 'c.txt': Not a directory`** or `No such file or directory`. With three or more names, the last must
  be an existing folder. An unquoted name with spaces also counts as several names.
- **Two source files with the same name** can't both go into one folder. `cp` keeps the first and
  reports `will not overwrite just-created`.
- **Large folders, or a copy that was interrupted.** `rsync -a` copies only what is missing or changed.
