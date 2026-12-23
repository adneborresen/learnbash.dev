---
title: How do I create a file of a certain size?
description: Make a test file of exactly 10 MB, or one that only looks large, to try uploads, copies, limits and full disks.
category: Files and folders
keywords: [create large file, dummy file, test file, generate file of size, dd if=/dev/zero, truncate, fallocate, 100mb file]
related: [commands/dd, commands/head, commands/df, howto/biggest-files-and-folders, guides/disk-full]
exercises: [the-big-ones]
setup: |
  mkdir -p uploads
---

```sh
head -c 10M /dev/zero > test.bin
```

`/dev/zero` delivers zero bytes without end, and `head -c 10M` stops after 10 MiB. `K`, `M` and `G` count in steps of
1024, `KB`, `MB` and `GB` in steps of 1000. A number without a letter means bytes.

```run
head -c 100K /dev/zero > uploads/test.bin
head -c 100KB /dev/zero > uploads/smaller.bin
wc -c uploads/*
```

```output
100000 uploads/smaller.bin
102400 uploads/test.bin
202400 total
```

For a limit such as "at most 2 MB", make two files: one with the limit and one with a byte more,
`head -c 2000000` and `head -c 2000001`.

## A file that can't be compressed

Zeros shrink to almost nothing in an archive, and also on the way through the network if it's compressed. To measure
such things, take random bytes:

```run
head -c 100K /dev/urandom > uploads/random.bin
gzip -k uploads/test.bin uploads/random.bin
wc -c uploads/*.gz
```

```output
102449 uploads/random.bin.gz
   142 uploads/test.bin.gz
102591 total
```

## A large file that takes no space

`truncate` only sets the size. The disk stores nothing until something is written to the file:

```run
truncate -s 5G uploads/large.img
ls -lh uploads/large.img
du -h uploads/large.img
```

```output
-rw-r--r-- 1 learner learner 5.0G … uploads/large.img
0	uploads/large.img
```

That's good for testing whether a program accepts large files. To fill a disk, use `fallocate -l 5G FILE`: it takes the
space at once, without writing 5 GiB. Not every file system can do that; `head` always works.

**Careful with a name that exists:** `truncate -s 1K orders.csv` cuts off everything after the first 1,024 bytes.

## A text file

`yes` repeats a line for ever, until `head` has enough:

```run
yes '1007;desk lamp;24.90' | head -n 5000 > uploads/orders.csv
wc -l uploads/orders.csv
```

```output
5000 uploads/orders.csv
```

`head -c 1M` instead of `-n` gives an exact size, but may cut the last line in two.

## Usual mistakes

- **`No space left on device`**: the file was larger than the free space. Look with `df -h .` before you create it, and
  delete it afterwards.
- **`dd if=/dev/zero of=test.bin bs=10M count=1`** does the same as the first line. A slip in `of=` can overwrite a
  whole disk, so `head` is the safer habit.
- **On a Mac**, `head -c` may not know `10M`. The number of bytes always works: `head -c 10485760`.
