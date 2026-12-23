---
title: bzip2
description: Compresses and unpacks .bz2 files. Smaller than gzip but slower, and today mostly needed for older downloads.
category: Archives and copies
keywords: [extract .bz2, open bz2 file, bunzip2, bzcat, tar.bz2, tbz2, unpack bz2, decompress bzip2, compress file]
usage: bzip2 [OPTION]... [FILE]...
options:
  - flags: ["-d"]
    text: Unpack the file, like bunzip2.
  - flags: ["-k"]
    text: Keep the original file as well.
  - flags: ["-c"]
    text: Print the result instead of writing a file, and keep the original.
  - flags: ["-t"]
    text: Check that a compressed file is complete and undamaged.
  - flags: ["-f"]
    text: Replace a file that has the new name already, instead of stopping.
  - flags: ["-9"]
    text: Compress as well as possible, which is what it does anyway.
  - flags: ["-1"]
    text: Use less memory, which gives a larger file.
related: [commands/tar, commands/xz, commands/gzip, commands/zstd, howto/unpack-any-archive]
exercises: [squeeze-the-logs, pack-it-up]
setup: |
  awk 'BEGIN { for (i = 1; i <= 4000; i++)
    print 1000 + i ";2025-03-" (i % 28 + 1) ";" (i * 37 % 97) ";" (i * 7 % 13 ? "paid" : "open") }' > sales-2025.csv
  cp sales-2025.csv sales.csv
  bzip2 sales.csv
  mkdir invoices
  echo 'desk lamp 29' > invoices/1001.txt
  tar -cjf invoices.tar.bz2 invoices
  rm -r invoices
---

## Unpack a file

```run
bunzip2 sales.csv.bz2
ls sales.csv*
```

```output
sales.csv
```

`bunzip2`, or `bzip2 -d`, writes the file without `.bz2` and **removes** the compressed one. `-k` keeps both.

A name that ends in `.tar.bz2` or `.tbz2` is a whole folder. `tar` unpacks it in one step, and recognises the compression by
itself:

```run
tar -tf invoices.tar.bz2
tar -xf invoices.tar.bz2
```

```output
invoices/
invoices/1001.txt
```

`-t` lists what is inside, `-x` unpacks it. More under [`tar`](/commands/tar/).

## Read it without unpacking

`bzcat` prints the contents and leaves the file alone:

```run
bzip2 sales.csv
bzcat sales.csv.bz2 | head -n 2
bzcat sales.csv.bz2 | grep -c open
```

```output
1001;2025-03-2;37;paid
1002;2025-03-3;74;paid
307
```

Most systems also have `bzless` to read page by page and `bzgrep` to search. This machine has the small version of `bzip2` from
BusyBox, without them.

## Compress a file

```run
bzip2 -k sales-2025.csv
ls sales-2025.csv*
bzip2 -t sales-2025.csv.bz2 && echo "intact"
```

```output
sales-2025.csv  sales-2025.csv.bz2
intact
```

Like `gzip`, it takes single files, and replaces the original unless you add `-k`. For a folder, use
`tar -cjf invoices.tar.bz2 invoices`: `-j` is the option for `bzip2`.

## Is it the right one to use?

For files you make yourself, usually not. It was the better `gzip` around the year 2000. Since then there are programs that are
smaller or faster:

```run
gzip -k sales-2025.csv
xz -k sales-2025.csv
stat -c '%s %n' sales-2025.csv* | sort -rn
```

```output
94302 sales-2025.csv
17192 sales-2025.csv.gz
10787 sales-2025.csv.bz2
9964 sales-2025.csv.xz
```

| | Good for |
|---|---|
| [`gzip`](/commands/gzip/) | files for others, because everybody can unpack them |
| [`xz`](/commands/xz/) | the smallest result, packed once and downloaded often |
| [`zstd`](/commands/zstd/) | large backups, because it's fast in both directions |
| `bzip2` | archives and programs that expect `.bz2` |

`bzip2` is slow in **both** directions: unpacking a large file takes several times as long as with `gzip`. `pbzip2` and
`lbzip2` use all processor cores and read the same files.

## Usual mistakes

- **`bzip2: command not found`**, or `tar (child): bzip2: Cannot exec`: many small systems and containers don't have it.
  `sudo apt install bzip2`.
- **`unknown suffix`** or `Can't guess original name`: the name doesn't end in `.bz2`. Here the file is left alone; the usual
  version unpacks it to a name with `.out` at the end. `bzip2 -dc FILE > NEWNAME` works with both.
- **`invalid magic`** or `is not a bzip2 file`: the content is something else, often an error page saved by a download.
  `head -n 5 FILE` shows it.
- **`File exists`** or `already exists`: the file without `.bz2` is there already. `-f` replaces it.
- **`-z` with `tar` for a `.tar.bz2`** ends in `not in gzip format`. Leave the letter out when you unpack: `tar -xf`.
