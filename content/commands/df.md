---
title: df
description: Shows how much space is used and free on each disk or file system.
category: Disk and system
keywords: [disk space, free space, disk full, how much space is left, disk usage, inodes, check disk space]
usage: df [OPTION]... [FILE]...
options:
  - flags: ["-h", "--human-readable"]
    text: Show sizes in units such as K, M and G.
  - flags: ["-T", "--print-type"]
    text: Also show the type of each file system, such as ext4 or tmpfs.
  - flags: ["-i", "--inodes"]
    text: Show how many files (inodes) can still be created instead of the space.
  - flags: ["-t", "--type"]
    arg: TYPE
    text: Show only file systems of this type.
  - flags: ["-x", "--exclude-type"]
    arg: TYPE
    text: Leave out file systems of this type, such as tmpfs.
  - flags: ["-l", "--local"]
    text: Leave out network drives.
  - flags: ["--output"]
    arg: FIELDS
    text: Show only these columns, such as target,avail,pcent.
  - flags: ["--total"]
    text: Add a line with the sum of all file systems.
  - flags: ["-P", "--portability"]
    text: Keep each file system on one line, in a form that is the same on all systems.
  - flags: ["-k"]
    text: Show sizes in kibibytes (1024 bytes).
  - flags: ["-B", "--block-size"]
    arg: SIZE
    text: Show sizes in this unit, such as M or G.
related: [commands/du, commands/mount, commands/lsblk, guides/disk-full, errors/no-space-left-on-device]
exercises: [how-full-is-it, disk-full, disk-alarm]
setup: |
  mkdir -p /srv/shop
  mount -t tmpfs -o size=2M,nr_inodes=1000 shopdata /srv/shop
  mkdir /srv/shop/photos
  head -c 1536K /dev/zero > /srv/shop/photos/all.tar
  chown -R learner: /srv/shop
---

## How much space is left?

```run
df -h
```

```output
Filesystem      Size  Used Avail Use% Mounted on
...
shopdata        2.0M  1.5M  512K  75% /srv/shop
```

`-h` gives readable sizes. Each line is one file system, usually a part of a disk:

| Column | Meaning |
|---|---|
| Filesystem | the disk or partition, such as `/dev/sda1` |
| Avail | what ordinary users can still write |
| Use% | how full it is |
| Mounted on | the folder where it begins |

The line with `/` in the last column is the main one. Every folder without a line of its own belongs
to it.

## The disk of one folder

Give a folder, and `df` shows only the file system it's on:

```run
df -h /srv/shop/photos
```

```output
Filesystem      Size  Used Avail Use% Mounted on
shopdata        2.0M  1.5M  512K  75% /srv/shop
```

`df -h .` does that for the folder you're in. It answers "why is there no space *here*?", which may be
another disk than you think.

## Only the real disks

Servers list many small entries that live in memory (`tmpfs`) or belong to containers. Leave them out:

```sh
df -h -x tmpfs -x devtmpfs -x overlay
```

## What fills it?

`df` knows the disk, not the folders. Continue with `du`:

```run
du -h --max-depth=1 /srv/shop | sort -h
```

```output
1.5M	/srv/shop
1.5M	/srv/shop/photos
```

## Full, although there is space

A file system can also run out of inodes: it can only hold a certain number of files. Millions of
tiny files do that, and the message is the same, "No space left on device". `-i` shows it:

```run
df -i /srv/shop
```

```output
Filesystem     Inodes IUsed IFree IUse% Mounted on
shopdata         1000     3   997    1% /srv/shop
```

## In scripts

`--output` prints only the columns you need. The number alone:

```run
used=$(df --output=pcent /srv/shop | tail -n 1 | tr -dc '0-9')
if (( used > 70 )); then echo "/srv/shop is $used% full"; fi
```

```output
/srv/shop is 75% full
```

macOS has no `--output`; there, take the column with `awk`.

## Usual mistakes

- **You deleted a large file and nothing changed.** A program still has it open, and the space is only
  free when that program closes it. `sudo lsof +L1` lists such files; restart the program.
- **Used plus Avail is less than Size.** Many Linux disks keep about 5 % back for root, so that the
  system goes on working when users have filled the rest.
- **`df` and `du` disagree.** `du` adds up the files it can see. It misses deleted files that are still
  open, and folders you may not read.
