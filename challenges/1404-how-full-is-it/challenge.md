---
id: how-full-is-it
title: "How full is it?"
module: storage
concept: "Free space on each file system"
introduces: ["df"]
reuses: ["ls", "absolute path", "grep", "|"]
check: answer
answer_label: "Used, in percent"
expected_answer: "93"
---

## Story

Rosa has photographed the new scarves. The website keeps product pictures in
`/srv/media/products/scarves`, and yesterday an upload to that folder stopped half-way: `No space left
on device`. Her colleague doesn't believe it: there is still room on `/`, he says, and `/srv/media` isn't even
half full. Both are true, and neither helps.

## Goal

Find out how full the disk is that `/srv/media/products/scarves` is on. Enter the percentage that is
used.

This server has several disks. A disk has no letter here, as it would on Windows. It is attached to
a folder, and everything below that folder is on this disk, unless another disk is attached further
down. (On this practice machine they are tiny. Where you see `M` or `K` here, a real server shows `G`
or `T`.)

## Hint 1

The folder itself won't tell you: `ls -l` shows its files, not the room around them. You need the
command that asks each disk how much of it is used. There will be several answers. Which one is about
this folder?

## Hint 2

`df` ("disk free") lists the disks with their size and what is used. `-h` prints the numbers in a
readable form. The last column, `Mounted on`, is the folder a disk is attached to. Start at the end of
your path and walk back, folder by folder, until you find one that is in this column.

Or let `df` do that: give it the path.

## Hint 3

Run `df -h /srv/media/products/scarves`. It prints one line, only for the disk this folder is on. Enter
the number under `Use%`.

## Explanation

**`df`** asks every file system how full it is. A file system is the part of a disk that files are
stored in, and attaching it to a folder is called **mounting**. With `-h` the numbers are
human-readable:

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/vdb1       2.0M  824K  1.2M  41% /srv/media
/dev/vdc1       1.0M  952K   72K  93% /srv/media/products
```

| Column | Meaning |
|---|---|
| `Filesystem` | the disk, or the part of it; names like `/dev/sda1` or `/dev/nvme0n1p2` belong to real disks |
| `Avail` | what you can still use |
| `Use%` | how full it is, rounded up |
| `Mounted on` | the folder where it is attached |

All disks together form **one** tree of folders that starts at `/`. The path doesn't tell you where one
disk ends and the next begins, `df` does. `/srv/media/products/scarves` is inside `/srv/media`, but the
products have a disk of their own, attached further down. The mount point closest to the end of your
path counts.

So the usual mistake is to look at the line for `/`, or at the fullest disk, and draw the wrong
conclusion. Give `df` the path you care about, and it picks the right line for you:

```sh
df -h /srv/media/products/scarves
df -h .            # the disk you are on right now
```

You will also see lines such as `tmpfs` and `devtmpfs`. They aren't disks: their files are kept in
memory and are gone after a restart. On a server, `df -h -x tmpfs -x devtmpfs` leaves them out. (Not on
this machine: its small practice disks are made of memory too, and would be left out as well.)

If a disk is full although `df -h` shows room, try `df -i`. A file system can also run out of **inodes**,
the numbers from the last exercise. Each file needs one, so millions of tiny files can use them up.
