---
title: zstd
description: Compresses files very fast and quite small, for backups, database copies and other large files. Its files end in .zst.
category: Archives and copies
keywords: [extract .zst, open zst file, unzstd, zstdcat, tar.zst, zstandard, fast compression, compress backup, decompress zstd, better than gzip]
usage: zstd [OPTION]... [FILE]...
options:
  - flags: ["-d", "--decompress"]
    text: Unpack the file, like unzstd.
  - flags: ["-T", "--threads"]
    arg: NUM
    text: Use this many processor cores; 0 means all of them.
  - flags: ["-o"]
    arg: FILE
    text: Write the result to this file.
  - flags: ["-c", "--stdout"]
    text: Print the result instead of writing a file.
  - flags: ["--rm"]
    text: Delete the original after it has been compressed or unpacked.
  - flags: ["-k", "--keep"]
    text: Keep the original, which zstd does anyway.
  - flags: ["-3"]
    text: Compress with the usual level. The levels go from -1, the fastest, to -19, the smallest.
  - flags: ["-19"]
    text: Compress as well as the usual levels can, which takes much longer.
  - flags: ["--ultra"]
    text: Allow the levels 20 to 22, which also need much more memory for unpacking.
  - flags: ["--long"]
    text: Look for repeated parts far away from each other, which helps with large files.
  - flags: ["-r"]
    text: Compress every file in a folder, each on its own.
  - flags: ["-t", "--test"]
    text: Check that a compressed file is complete and undamaged.
  - flags: ["-l", "--list"]
    text: Show the size before and after compression.
  - flags: ["-f", "--force"]
    text: Replace existing files without asking.
  - flags: ["-q", "--quiet"]
    text: Show no progress and no summary.
related: [commands/tar, commands/gzip, commands/xz, howto/unpack-any-archive, guides/backups]
exercises: [pack-it-up, squeeze-the-logs]
---

`zstd` isn't on this machine, so the examples here can't be run. On Debian and Ubuntu it comes with `sudo apt install zstd`, on
Fedora with `sudo dnf install zstd`, on a Mac with `brew install zstd`.

## Unpack a file

```sh
unzstd orders.csv.zst        # one file, the same as zstd -d
tar -xf photos.tar.zst       # an archive with a whole folder
```

`tar` recognises the compression by itself, but it calls `zstd` for the work, so the program must be installed. To look inside first:
`tar -tf photos.tar.zst`.

To read a file without unpacking it:

```sh
zstdcat orders.csv.zst | head
zstdgrep 'open' orders.csv.zst
zstdless orders.csv.zst
```

## Compress a file

```sh
zstd orders.csv
```

```
orders.csv           : 20.94%   (  92.1 KiB =>   19.3 KiB, orders.csv.zst)
```

The result is 21 % of the original size. Unlike `gzip`, `bzip2` and `xz`, `zstd` **keeps** the original. Add `--rm` to delete it afterwards.
Unpacking keeps the `.zst` file as well.

## A whole folder

```sh
tar --zstd -cf photos.tar.zst photos
```

`tar -caf photos.tar.zst photos` does the same: `-a` chooses the program by the end of the name. To pass options on to `zstd`, name it with
`-I`:

```sh
tar -I 'zstd -T0 -10' -cf photos.tar.zst photos
```

## In a pipe

This is where the speed counts, because the program before it doesn't have to wait. A copy of a database, compressed while it's made:

```sh
pg_dump shop | zstd -T0 > shop-2026-03-02.sql.zst
zstdcat shop-2026-03-02.sql.zst | psql shop
```

`-T0` uses all processor cores.

## Fast or small

Text of 41 MB, manual pages and documentation, compressed on one computer. The times are the work of one processor core:

| | Size | Compress | Unpack |
|---|---|---|---|
| `zstd` | 9.8 MB | 0.1 s | 0.04 s |
| `gzip` | 11.5 MB | 0.9 s | 0.2 s |
| `bzip2` | 9.4 MB | 2.4 s | 1.0 s |
| `zstd -19` | 6.9 MB | 11 s | 0.04 s |
| `xz` | 6.7 MB | 11 s | 0.3 s |

Your numbers will differ, but the order stays much the same. With the usual level, `zstd` is both smaller and several times faster than
`gzip`. The high levels only make the packing slow; unpacking stays as fast as before. So choose `-19` for what is packed once and
unpacked often.

For large files, such as disk images and copies of databases, try `--long`. It finds repeated parts that are far apart.

## When not to use it

For a file that you give to somebody else, `gzip` or `zip` is safer: not everybody has `zstd`. On your own servers, and between them, that's
no problem.

## Usual mistakes

- **`tar (child): zstd: Cannot exec: No such file or directory`**: `tar` is there, `zstd` isn't. Install it.
- **`tar: unrecognized option '--zstd'`**: `tar` is older than version 1.31. Use `zstd -dc photos.tar.zst | tar -xf -`.
- **`zstd: photos is a directory -- ignored`**: pack a folder with `tar --zstd`.
- **`already exists; overwrite (y/n) ?`** `zstd` asks before it replaces a file. In a cron job nobody can answer,
  and it stops with `Not overwritten`. Use `-f` there.
- **`unsupported format`** when unpacking: the content is something else, often an error page saved by a download.
  `head -n 5 FILE` shows it.
- **The disk is full although everything is compressed.** The originals are still there. Look at them, then delete them, or use `--rm` from
  the start.
- **Compressing photos or videos.** They are compressed already and hardly become smaller.
