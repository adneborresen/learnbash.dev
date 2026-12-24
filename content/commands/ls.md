---
title: ls
description: Lists the files and folders in a folder, with sizes, dates and permissions if you ask for them.
category: Files and folders
keywords: [list files, show files, folder contents, hidden files, file size, directory listing, dir, list files sorted by date, list hidden files, list files one per line, who owns this file, file owner]
usage: ls [OPTION]... [FILE]...
options:
  - flags: ["-l"]
    text: Show one entry per line with its permissions, owner, size and date.
  - flags: ["-a", "--all"]
    text: Show hidden entries too, those whose name starts with a dot.
  - flags: ["-A", "--almost-all"]
    text: Show hidden entries too, but leave out . and .. (this folder and the one above).
  - flags: ["-h", "--human-readable"]
    text: With -l, show sizes with a unit, such as 48K or 1.2M.
  - flags: ["-t"]
    text: Sort by date of the last change, newest first.
  - flags: ["-S"]
    text: Sort by size, largest first.
  - flags: ["-r", "--reverse"]
    text: Turn the order around, so that names go from z to a, and with -t the newest file comes last.
  - flags: ["-R", "--recursive"]
    text: List the folders inside too, and everything in them.
  - flags: ["-d", "--directory"]
    text: Show folders themselves instead of what is in them.
  - flags: ["-1"]
    text: Show one name per line.
  - flags: ["-F", "--classify"]
    text: Mark the kind of each entry with a character, such as / for folders and * for programs.
  - flags: ["-i", "--inode"]
    text: Show the inode number of each file; names with the same number are the same file.
  - flags: ["-n", "--numeric-uid-gid"]
    text: Show details like -l, with numbers instead of the names of owner and group.
  - flags: ["-p"]
    text: Put a / after the names of folders.
  - flags: ["-L", "--dereference"]
    text: For a symbolic link, show the details of the file it points to instead of the link.
  - flags: ["-u"]
    text: With -t, sort by the date a file was last read; with -l, show that date.
  - flags: ["-X"]
    text: Sort by the ending of the name, such as .jpg or .txt.
  - flags: ["-v"]
    text: Sort numbers inside names by value, so that page-9 comes before page-10.
  - flags: ["--group-directories-first"]
    text: List folders before files.
  - flags: ["--color"]
    arg: WHEN
    text: Colour the names by kind; WHEN is always, auto (only on a screen) or never.
  - flags: ["--time-style"]
    arg: STYLE
    text: With -l, write dates in another way, such as long-iso for 2025-06-01 17:05.
related: [commands/cd, commands/tree, commands/stat, commands/find, syntax/glob]
exercises: [look-around, read-the-permissions, hidden-config, newest-file]
setup: |
  mkdir -p shop/images shop/css
  printf 'API_KEY=example\n' > shop/.env
  printf '#!/bin/bash\necho "deployed"\n' > shop/deploy.sh
  chmod +x shop/deploy.sh
  printf '<h1>Shop</h1>\n' > shop/index.html
  printf 'h1 { color: navy }\n' > shop/css/main.css
  head -c 48213 /dev/zero > shop/images/desk-lamp.jpg
  head -c 9120 /dev/zero > shop/images/chair.jpg
  touch -d '2025-06-01 17:05' shop/images/desk-lamp.jpg shop/deploy.sh
  touch -d '2025-03-04 09:30' shop/images/chair.jpg shop/index.html shop/.env shop/css/main.css
  touch -d '2025-06-01 17:05' shop/images shop/css
  touch -d '2025-06-01 17:06' shop
---

## See what is in a folder

Without a name, `ls` lists the folder you are in. With a name, it lists that folder.

```run
ls
ls shop
```

```output
shop
css  deploy.sh  images  index.html
```

Names are sorted alphabetically, here with capital letters before small ones. On most systems folders,
programs and links have their own colours.

## Hidden files

A name that starts with a dot is hidden. `-a` shows those too, along with `.` (this folder) and `..`
(the folder above). `-A` leaves these two out:

```run
ls -a shop
ls -A shop
```

```output
.  ..  .env  css  deploy.sh  images  index.html
.env  css  deploy.sh  images  index.html
```

## Sizes, dates and permissions

`-l` prints one entry per line with details. `-h` makes large sizes readable.

```run
ls -lh shop/images
```

```output
total 60K
-rw-r--r-- 1 learner learner 9.0K Mar  4  2025 chair.jpg
-rw-r--r-- 1 learner learner  48K Jun  1  2025 desk-lamp.jpg
```

From left to right:

| Column | Meaning |
|---|---|
| `-rw-r--r--` | the kind (`-` file, `d` folder, `l` link), then who may read, write and execute |
| `1` | number of names (hard links) the file has |
| `learner learner` | the owner and the group |
| `9.0K` | the size |
| `Mar  4  2025` | the last change; a time instead of the year for the last six months |
| `chair.jpg` | the name |

The `total` line is the space these files take on the disk.

For a folder, the size is not the size of what is in it. Use `du -sh shop/images` for that.

## Newest or largest

`-t` puts the newest first, `-S` the largest. Add `-r` to turn the order around: in a long list, the
newest file is then at the bottom, right above your prompt.

```run
ls -ltr shop
```

```output
total 8
-rw-r--r-- 1 learner learner 14 Mar  4  2025 index.html
drwxr-xr-x 2 learner learner 80 Jun  1  2025 images
-rwxr-xr-x 1 learner learner 28 Jun  1  2025 deploy.sh
drwxr-xr-x 2 learner learner 60 Jun  1  2025 css
```

## The folder itself, or only some files

Given a folder, `ls` shows what is in it. `-d` shows the folder's own line, for example to check its
permissions. `*/` matches only folders:

```run
ls -ld shop
ls -d shop/*/
```

```output
drwxr-xr-x 4 learner learner 140 Jun  1  2025 shop
shop/css/  shop/images/
```

To list files of one kind, let the shell fill in the names:

```run
ls shop/images/*.jpg
```

```output
shop/images/chair.jpg  shop/images/desk-lamp.jpg
```

## Usual mistakes

- **`ls *` shows more than expected.** The shell replaces `*` with every name, and `ls` then lists the
  contents of each folder among them. Use `ls`, or `ls -d *`.
- **Quotes around a name**, like `'may report.txt'`: they aren't part of the name. `ls` adds them on
  the screen when a name has spaces or other special characters. A pipe or a file gets the plain names.
- **Reading `ls` in a script.** Names with spaces or line breaks fall apart. Loop over the files
  directly: `for f in *.jpg; do ...; done`.
- **`No such file or directory`** for a name you can see: check capitals and spaces, or press Tab to
  let Bash complete the name.
