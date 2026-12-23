---
title: ln
description: Creates links, so that one file or folder can be reached under another name.
category: Files and folders
keywords: [symbolic link, symlink, soft link, hard link, shortcut, create link, alias for a file, create a symbolic link, delete a symbolic link, overwrite a symbolic link, "Invalid cross-device link"]
usage: ln [OPTION]... TARGET LINK_NAME
options:
  - flags: ["-s", "--symbolic"]
    text: Create a symbolic link, a small file that points to a path. Without it, ln makes a hard link.
  - flags: ["-f", "--force"]
    text: Replace an existing file or link that has the new name.
  - flags: ["-n", "--no-dereference"]
    text: With -f, replace a link to a folder instead of creating the new link inside that folder.
  - flags: ["-r", "--relative"]
    text: With -s, work out the relative path from the link to the target for you.
  - flags: ["-v", "--verbose"]
    text: Print each link that is created.
  - flags: ["-i", "--interactive"]
    text: Ask before replacing a file.
  - flags: ["-T", "--no-target-directory"]
    text: Take the last name as the link's exact name, even if a folder with that name exists.
  - flags: ["-t", "--target-directory"]
    arg: DIR
    text: Create the links in this folder.
related: [commands/cp, commands/ls, commands/realpath, commands/stat, errors/file-exists]
exercises: [a-shortcut, the-broken-link, two-names-one-file]
setup: |
  mkdir -p releases/v41 releases/v42 bin
  printf 'version 41\n' > releases/v41/version.txt
  printf 'version 42\n' > releases/v42/version.txt
  printf 'lamp 4\nchair 9\n' > stock.txt
  touch -d '2025-06-01 17:05' stock.txt
---

## Create a symbolic link

First what already exists, then the new name. That is the same order as with `cp`.

```run
ln -s releases/v41 current
cat current/version.txt
```

```output
version 41
```

A symbolic link (or symlink) is a small file that contains a path. Programs that open it end up at that path.
`ls -l` shows where it points:

```run
ls -l current
```

```output
lrwxrwxrwx 1 learner learner 12 … current -> releases/v41
```

## Point it somewhere else

`ln` doesn't replace an existing name. `-f` allows it, and `-n` is needed when the link points to a
folder. Otherwise the new link is created *inside* that folder.

```run
ln -sfn releases/v42 current
cat current/version.txt
```

```output
version 42
```

Many websites are updated like this: the new version is put in its own folder, then the link is switched. GNU `ln` renames the new link
over the old one, so there is always one. The `ln` of a Mac and of Ubuntu 26.04 delete the old link first: for a very short
time, there is none. If that matters, make the link under another name and rename it with `mv -T next current`.

## The target is seen from the link

A relative path is looked up from the folder the **link** is in, not from the folder you are in.
Here `bin/stock` would need `bin/stock.txt`:

```run
ln -s stock.txt bin/stock
cat bin/stock
```

```output
cat: bin/stock: No such file or directory
```

`ln` doesn't check. Use `-r`, which works out the right path, or give an absolute path:

```run
ln -sfr stock.txt bin/stock
cat bin/stock
readlink bin/stock
```

```output
lamp 4
chair 9
../stock.txt
```

`readlink` prints what a link contains. To find broken links in a folder, use `find . -xtype l`.

## Hard links

Without `-s`, `ln` gives the same file a second name. Neither is the original: both lead to the same
contents, and a change through one name is seen through the other. `ls -li` shows the same number (inode) in
front of both, and `2` as the number of names:

```run
ln stock.txt stock-link.txt
ls -li stock*
```

```output
… -rw-r--r-- 2 learner learner 15 Jun  1  2025 stock-link.txt
… -rw-r--r-- 2 learner learner 15 Jun  1  2025 stock.txt
```

| | Symbolic link | Hard link |
|---|---|---|
| Works for folders | yes | no |
| Works across disks | yes | no |
| When the original name is deleted | the link is broken | the contents are still there |

Use symbolic links unless you have a reason not to: you can see where they lead.

## Remove a link

`rm current` removes the link and leaves the target alone.

Don't put a slash at the end. `current/` means the folder behind the link, and `rm -r current/` deletes
everything in that folder, although it ends with an error message.

## Usual mistakes

- **`failed to create symbolic link 'current': File exists`.** The name is taken. If it's an old link, use
  `ln -sfn`. Often the two names are in the wrong order.
- **`Invalid cross-device link`.** Hard links work only within one file system. Between two disks, use `ln -s`.
- **`hard link not allowed for directory`.** The `-s` is missing.
- **`No such file or directory` for a link that `ls` shows.** The link is broken: its path is wrong as seen from
  the link's folder, or the target was moved or deleted. Look at the path with `readlink`, then create the link
  again with `-sfr`.
