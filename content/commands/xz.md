---
title: xz
description: Compresses a file more than gzip does, but takes longer. unxz unpacks it, and xzcat reads it without unpacking.
category: Archives and copies
keywords: [extract .xz, unxz, decompress xz, tar.xz, compress more, lzma, xzcat, better than gzip, smallest file]
usage: xz [OPTION]... [FILE]...
options:
  - flags: ["-d", "--decompress"]
    text: Unpack the file, like unxz.
  - flags: ["-k", "--keep"]
    text: Keep the original file as well.
  - flags: ["-c", "--stdout"]
    text: Print the result instead of writing a file, and keep the original.
  - flags: ["-T", "--threads"]
    arg: NUM
    text: Use this many processor cores; 0 means all of them.
  - flags: ["-l", "--list"]
    text: Show the size before and after compression.
  - flags: ["-t", "--test"]
    text: Check that a compressed file is complete and undamaged.
  - flags: ["-v", "--verbose"]
    text: Show the progress and how much smaller the file became.
  - flags: ["-f", "--force"]
    text: Replace a file that has the new name already, instead of stopping.
  - flags: ["-0"]
    text: Compress as quickly as possible, which gives a larger file.
  - flags: ["-6"]
    text: Compress with the usual level, between -0 and -9.
  - flags: ["-9"]
    text: Compress very large files as well as possible, which needs about 700 MB of memory.
  - flags: ["-e", "--extreme"]
    text: Spend more time to make the file a little smaller.
related: [commands/gzip, commands/tar, commands/zip, commands/sha256sum]
exercises: [squeeze-the-logs, pack-it-up]
setup: |
  awk 'BEGIN { for (i = 1; i <= 3000; i++)
    print "2026-03-0" (i % 7 + 1) " 09:00:00 INFO request " i " answered in " (i * 7 % 90) " ms" }' > access.log
  mkdir photos
  printf 'desk lamp, front view\n' > photos/lamp.txt
  printf 'standing desk, side view\n' > photos/desk.txt
---

## Unpack a file

`unxz`, or `xz -d`, writes the file without `.xz` and removes the compressed one:

```sh
unxz shop-2026-03.sql.xz
```

For a name that ends in `.tar.xz`, use `tar`, which does both steps: `tar -xf photos.tar.xz`.

## Compress a file

```run
gzip -k access.log
xz -k access.log
ls -s --block-size=1 access.log*
```

```output
167936 access.log   16384 access.log.gz    8192 access.log.xz
```

The file from `xz` is the smallest. `-k` keeps the original. Without it, `xz` **replaces** the file: only
`access.log.xz` is left.

Did you notice the wait? `xz` needs much more time to compress than `gzip`. Unpacking is fast. So it's worth it for what's
packed once and downloaded or stored many times, such as software, and not for a backup that must be done quickly.

## Read it without unpacking

```run
xzcat access.log.xz | head -n 1
xzgrep -c 'request 29' access.log.xz
xz -l access.log.xz
```

```output
2026-03-02 09:00:00 INFO request 1 answered in 7 ms
111
Strms  Blocks   Compressed Uncompressed  Ratio  Check   Filename
    1       1       … B    162.7 KiB  0.04…  CRC64   access.log.xz
```

`xzless` shows it page by page.

## A whole folder

`xz` compresses single files. `tar` packs the folder, and its option `-J` calls `xz`:

```run
tar -cJf photos.tar.xz photos
tar -tf photos.tar.xz
```

```output
photos/
...
```

`tar -czf` with `gzip` stays the better choice for archives you give to others, because it can be unpacked everywhere.

## More speed or smaller

`xz -T0` uses all processor cores, which helps with files of many megabytes. Since version 5.6 that's the default. The levels
`-0` to `-9` choose between fast and small, 6 is the usual one. `-7` to `-9` only help if the file is larger than 8 MB, and
they need a lot of memory. On this small machine, there isn't enough:

```run
xz -9 -k -f access.log
```

```output
xz: access.log: Out of memory
```

| | Speed | Size | Found on |
|---|---|---|---|
| `gzip` | fast | large | every system |
| `xz` | slow to compress, fast to unpack | smallest | nearly every Linux |
| `zstd` | very fast | about in between | newer systems |

## Usual mistakes

- **`xz: photos: Is a directory, skipping`**: pack a folder with `tar -cJf`.
- **`File exists`**: there's an `.xz` with this name already. `-f` replaces it.
- **`File format not recognized`** when unpacking: the name ends in `.xz`, but the content is something else, often an
  error page saved by a download. `head -n 5 NAME` shows it.
- **`xz: command not found`**, or `tar (child): xz: Cannot exec`: on Debian and Ubuntu, `sudo apt install xz-utils`.
- **Compressing photos or videos.** They are compressed already and hardly become smaller.
