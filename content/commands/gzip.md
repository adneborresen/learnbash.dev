---
title: gzip
description: Compresses a file, such as an old log. gunzip unpacks it, and zcat reads it without unpacking.
category: Archives and copies
keywords: [compress file, uncompress, gunzip, zcat, "unzip .gz", read compressed log, zgrep, decompress]
usage: gzip [OPTION]... [FILE]...
options:
  - flags: ["-d", "--decompress"]
    text: Unpack the file, like gunzip.
  - flags: ["-k", "--keep"]
    text: Keep the original file as well.
  - flags: ["-c", "--stdout"]
    text: Print the result instead of writing a file, and keep the original.
  - flags: ["-l", "--list"]
    text: Show the size before and after compression.
  - flags: ["-t", "--test"]
    text: Check that a compressed file is complete and undamaged.
  - flags: ["-r", "--recursive"]
    text: Compress every file in a folder, each on its own.
  - flags: ["-v", "--verbose"]
    text: Show how much smaller each file became.
  - flags: ["-f", "--force"]
    text: Overwrite an existing compressed file without asking.
  - flags: ["-9", "--best"]
    text: Compress as well as possible, which takes longer.
  - flags: ["-1", "--fast"]
    text: Compress as quickly as possible, which gives a larger file.
related: [commands/tar, commands/zip, commands/cat, guides/disk-full, guides/read-logs]
exercises: [squeeze-the-logs]
setup: |
  for i in $(seq 400); do
    echo "2025-03-02 09:00:00 INFO request $i answered in 12 ms"
  done > access.log.1
  sed -i '77s/INFO.*/ERROR payment refused/' access.log.1
  cp access.log.1 orders.log
  touch -d '2025-03-02 09:00' access.log.1 orders.log
---

## Compress a file

```run
ls -s --block-size=1 access.log.1
gzip access.log.1
ls -s --block-size=1 access.log*
```

```output
24576 access.log.1
4096 access.log.1.gz
```

`gzip` **replaces** the file: `access.log.1` is gone, `access.log.1.gz` is there. Text such as logs
shrinks a lot. Photos, videos and archives are compressed already and hardly change.

To keep the original as well, use `-k`:

```run
gzip -k orders.log
ls orders*
```

```output
orders.log  orders.log.gz
```

## Unpack it

`gunzip`, or `gzip -d`, brings the file back and removes the `.gz`:

```run
gunzip access.log.1.gz
ls access*
```

```output
access.log.1
```

## Read it without unpacking

`zcat` prints the contents and leaves the file alone. `zless` shows it page by page, and `zgrep`
searches it:

```run
zcat orders.log.gz | head -n 2
zgrep -n ERROR orders.log.gz
```

```output
2025-03-02 09:00:00 INFO request 1 answered in 12 ms
2025-03-02 09:00:00 INFO request 2 answered in 12 ms
77:2025-03-02 09:00:00 ERROR payment refused
```

`zgrep` also reads ordinary files, so `zgrep ERROR orders.log*` searches old and new logs in one go.

## Whole folders

`gzip` compresses single files. For a folder, pack it with `tar -czf folder.tar.gz folder`, which
runs `gzip` for you.

```run
mkdir reports
gzip reports
```

```output
gzip: reports is a directory -- ignored
```

`gzip -r reports` would compress each file in it separately.

## Is the file intact?

`-t` says nothing when all is well, and fails when the file is damaged or cut off:

```run
gzip -t orders.log.gz && echo "intact"
head -c 500 orders.log.gz > broken.gz
gzip -t broken.gz
```

```output
intact

gzip: broken.gz: unexpected end of file
```

## In a pipe

Without a file name, `gzip` reads its input and writes to its output. A copy of a database can be
compressed while it's made, without storing the large version:

```sh
pg_dump shop | gzip > shop-2025-03-02.sql.gz
```

## Usual mistakes

- **Compressing a log that's in use.** The program goes on writing to the old, deleted file. Compress
  only logs that have been rotated, such as `access.log.1`.
- **"already has .gz suffix -- unchanged"**: it's compressed already. A second round gains nothing.
- **"not in gzip format"**: the name ends in `.gz`, but the content is something else, often an error
  page saved by a download. `head -n 5 NAME` shows it.
- **`cat file.gz`** fills the terminal with nonsense. Use `zcat`. On macOS, `zcat` wants a name
  ending in `.Z`; there, use `gzip -dc file.gz`.
