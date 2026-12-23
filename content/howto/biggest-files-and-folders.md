---
title: How do I find the biggest files and folders?
description: See which folders and which single files take the most space, with du and find, the largest first.
category: Files and folders
keywords: [largest files, largest directories, what takes up space, disk usage by folder, find large files, folder sizes sorted, du sort]
related: [commands/du, guides/find-step-by-step, guides/disk-full, commands/find, commands/sort, howto/delete-old-files]
exercises: [what-takes-the-space, the-big-ones]
setup: |
  mkdir -p shop/photos 'shop/old exports' shop/.cache
  head -c 700K /dev/zero > 'shop/photos/desk lamp.png'
  head -c 200K /dev/zero > shop/photos/shelf.png
  head -c 400K /dev/zero > 'shop/old exports/orders 2025.csv'
  head -c 120K /dev/zero > shop/.cache/pages.bin
  echo 'port = 8080' > shop/shop.conf
---

```sh
# Folders
du -h --max-depth=1 shop | sort -rh | head
# Files
find shop -type f -printf '%s %p\n' | sort -rn | head | numfmt --to=iec
```

`du` adds up what is in each folder. `find` goes through all folders and prints the size and the path of every
file. `sort` puts the largest first, and `head` keeps ten lines.

## Folders

```run
du -h --max-depth=1 shop | sort -rh | head
```

```output
1.4M	shop
900K	shop/photos
400K	shop/old exports
120K	shop/.cache
```

The first line is the folder itself, with everything in it. Go on in the largest: `du -h --max-depth=1 shop/photos`.
For the whole machine, start at the top and stay on one disk (`-x`):

```sh
sudo du -xh --max-depth=1 / 2> /dev/null | sort -rh | head
```

The program [`ncdu`](/guides/modern-tools/#what-fills-the-disk-ncdu) shows the same as a list in which you go from folder to folder with the arrow keys. Most systems
have it as a package; it isn't on this machine.

## Files

```run
find shop -type f -printf '%s %p\n' | sort -rn | head -n 3 |
  numfmt --to=iec
```

```output
700K shop/photos/desk lamp.png
400K shop/old exports/orders 2025.csv
200K shop/photos/shelf.png
```

`%s` is the size in bytes. `numfmt` turns the first number on each line into a readable size, after the sorting.

All files above a limit:

```run
find shop -type f -size +300k -exec ls -lhS {} + | cut -d ' ' -f 5-
```

```output
700K … shop/photos/desk lamp.png
400K … shop/old exports/orders 2025.csv
```

`-size +300k` means more than 300 KiB; `M` and `G` work the same way. `ls -S` lists the largest first.

## Before you delete something

Look at what it is: a large file may be a database that the shop needs. Logs of a running program are best emptied
or rotated, not deleted: the guide [Disk full](/guides/disk-full/) shows how, step by step.

## Usual mistakes

- **`du -sh *` misses hidden folders** such as `.cache`. `--max-depth=1` shows them.
- **`sort -n` with sizes like `900K` and `1.4M`** gives a wrong order. `sort -h` understands the letters.
- **The sum doesn't explain why the disk is full.** A deleted file takes up space as long as a program has it open.
  `sudo lsof +L1` lists those.
- **On a Mac**, `du` wants `-d 1` instead of `--max-depth=1`, and `find` has no `-printf`.
