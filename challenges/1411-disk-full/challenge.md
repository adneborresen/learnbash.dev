---
id: disk-full
title: "Review: the disk is full"
module: storage
concept: "Review: links, archives and disk space"
introduces: []
reuses: ["df", "du", "sort -h", "ls -l", "cat", "rsync", "sha256sum", "rm", "ln -s", "readlink"]
check: state
---

## Story

The scanner at the goods-in desk has stopped this morning: `No space left on device`. It saves every
invoice and delivery note on the shop's disk, `/srv/shop`, and there is a pile of paper waiting next to
it. Selam, who looks after the disks, is on a train. She says there is a `README.txt` that explains
everything.

## Goal

Make room on `/srv/shop`, so that Rohan can go on scanning. In the end:

- At least 1 MB of `/srv/shop` is free. (Its size is 2.7 MB. On this practice machine, that is a disk.)
- Every scan and every order can still be opened under the path it has now, with the same contents. The
  bookkeeping program looks for them there.
- The folder `/srv/shop/scans/2026` stays on this disk. The scanner writes into it.

Read `/srv/shop/README.txt` before you delete anything. The tools don't matter, only the result.

## Hint 1

There are three things to find out. Is there another disk with room? What on this one takes the most
space? And which of that may be deleted, which may move, and which has to stay?

## Hint 2

What may be deleted isn't enough for 1 MB. The largest folder has to be kept, but not on this disk, and
Selam has solved the same problem before. Look closely at what is in `/srv/shop/scans` now.

Before you delete an original, make sure that the copy is complete. There is a list to compare with.

## Hint 3

The scans of 2025 belong on the other disk, next to those of 2024. In their old place there should be
something small that leads to them, under the old name. At the end, open one of those scans under its
old path, look at the number of files there, and measure the free space once more.

## Explanation

The way through it, from the question to the result:

```sh
df -h                                           # /srv/shop is full, /srv/archive isn't
du -h /srv/shop | sort -h                       # scans/2025 is the largest folder
cat /srv/shop/README.txt
ls -l /srv/shop/scans                           # 2024 is a link to /srv/archive/scans/2024

rsync -a /srv/shop/scans/2025 /srv/archive/scans/
cd /srv/archive/scans/2025 && sha256sum --quiet -c SHA256SUMS
rm -r /srv/shop/scans/2025
ln -s /srv/archive/scans/2025 /srv/shop/scans/2025
df -h /srv/shop
```

**First look, then act.** `df` names the disk, `du` the folder, and the notes say what it is good for. The
folder that takes the most space is often the one that somebody needs. Here the law wants it kept.

**Copy, compare, delete, link.** In this order there is a complete copy at every moment. `mv` does it in one
step and is fine, too. But between two disks it isn't the quick renaming you know: it copies everything and
then deletes the original. If the second disk gets full half-way, you have to sort out what is where.

**The link keeps the old path alive.** The bookkeeping program opens
`/srv/shop/scans/2025/0001-invoice.txt` and notices nothing. It has to be a symbolic link: a hard link can
neither lead to a folder nor to another disk. And the path in it should be a full one, or correct as seen
from `/srv/shop/scans`.

What doesn't work here:

- **Only deleting `thumbnails`.** That is allowed, and gives you half of what is needed.
- **Compressing the scans.** The program finds `0001-invoice.txt.gz` and doesn't know what to do with it. On a
  completely full disk, `gzip` doesn't even start well: it needs room for the small file before it can
  delete the large one.
- **Moving everything without a link.** All scans are safe, and the bookkeeping says they are missing.

One month from now this disk will be full again, unless somebody watches it. A script that looks at `df`
every night and sends a message at 80 percent is short. Part 16 shows how to run it on a schedule.
