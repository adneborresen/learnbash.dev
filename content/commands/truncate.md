---
title: truncate
description: "Sets the size of a file: empties a log, cuts bytes off the end, or creates a large file. fallocate also reserves the space."
category: Files and folders
keywords: [empty a file, clear log file, fallocate, create file of size, shrink file, cut off end of file, remove last character, swap file, sparse file, empty a file without deleting, clear file content]
usage: truncate -s SIZE FILE...
options:
  - flags: ["-s", "--size"]
    arg: SIZE
    text: Set the file to this size, such as 0, 10M or 1G; with + or - in front, make it that much larger or smaller.
  - flags: ["-c", "--no-create"]
    text: Do not create the file if it does not exist.
  - flags: ["-r", "--reference"]
    arg: FILE
    text: Take the size of this other file.
related: [guides/disk-full, howto/file-of-a-certain-size, commands/df, commands/split, commands/dd]
exercises: [disk-is-full]
setup: |
  allow_sudo
  mkdir -p uploads
  for i in {1..400}; do printf '%05d GET /lamps/%d 200\n' "$i" "$((i % 7))"; done > access.log
  printf 'desk lamp,floor lamp,bulb,' > items.txt
  yes 'DEBUG nothing happened' | head -n 500 > /var/log/shop-debug.log
---

## Empty a file

```run
ls -l access.log
truncate -s 0 access.log
ls -l access.log
```

```output
-rw-r--r-- 1 learner learner 9200 … access.log
-rw-r--r-- 1 learner learner 0 … access.log
```

The contents are gone at once, without a question and without an undo. The file stays, with its owner and
permissions, and a program that has it open can go on writing to it. That's why a full log is emptied
rather than deleted: see [what to do when the disk is full](/guides/disk-full/).

For your own files, `: > access.log` does the same. For a file that belongs to root it doesn't, because
your shell opens the file, not `sudo`. `truncate` works:

```run
sudo truncate -s 0 /var/log/shop-debug.log
```

If you need the last lines, save them first: `tail -n 1000 access.log > last-lines.log`.

## Cut off the end

A size with `-` in front takes away that many bytes. Look at the end first:

```run
tail -c 5 items.txt; echo
truncate -s -1 items.txt
cat items.txt; echo
```

```output
bulb,
desk lamp,floor lamp,bulb
```

Everything is counted in bytes. A letter such as `é` has two of them in UTF-8, and a file normally ends
with a newline, which is one too.

## All the ways to say a size

| `-s` | Result |
|---|---|
| `0` | empty |
| `10M` | exactly 10 MiB: longer files are cut, shorter ones filled up |
| `10MB` | the same with 10,000,000 bytes |
| `+1K` | 1024 bytes longer |
| `-1` | one byte shorter |
| `'<10M'` | at most this size: only longer files change |

The quotes in the last line are necessary. Without them, `<` is a redirect. What's added when a file grows
is zero bytes.

## A large file at once: truncate or fallocate

Both make a file of a given size without writing it. The difference is on the disk, which `-s` shows in the
first column:

```run
truncate -s 3M uploads/looks-large.img
fallocate -l 3M uploads/is-large.img
ls -lsh uploads
```

```output
total 3.0M
3.0M -rw-r--r-- 1 learner learner 3.0M … is-large.img
   0 -rw-r--r-- 1 learner learner 3.0M … looks-large.img
```

- `truncate` only writes down the size. The file takes no space until something is written to it. Good for
  tests and for the disks of virtual machines.
- `fallocate -l` reserves the space. If there isn't enough, it fails now with "No space left on device", and
  not in the middle of the work later. Delete the file then: on ext4, it has taken all the space there was.

A swap file needs the second kind:

```sh
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
swapon --show
```

The last line shows whether it's in use. After a restart it isn't, unless `/etc/fstab` has the line
`/swapfile none swap sw 0 0`.

With a file made by `truncate`, `swapon` refuses: "it appears to have holes". On Btrfs, use
`btrfs filesystem mkswapfile` instead.

`fallocate` works on ext4, XFS, Btrfs and in memory. Elsewhere it can fail with "Operation not supported".
Then write the zeros: `head -c 2G /dev/zero > FILE`.

## Usual mistakes

- **The log is as large as before, a minute later.** The program opened it with `>` instead of `>>`, and
  goes on writing at its old position. `ls -l` shows the old size again, but `du -h` shows that little
  space is used. The gap in front reads as zero bytes, so `grep` may call it a binary file.
- **"you must specify either '--size' or '--reference'"**: `-s` is missing. `truncate access.log` alone
  doesn't mean "empty it".
- **A typing mistake in the name** creates a new, empty file and says nothing. `-c` prevents that.
- **`truncate -s 1M` to keep the newest part of a log.** It keeps the beginning. For the end, use `tail`.
- **Shortening a table by size** cuts the last line in the middle. `head -n 1000` keeps whole lines.
- **On a Mac**, older versions have no `truncate`. `: > FILE` works everywhere.
