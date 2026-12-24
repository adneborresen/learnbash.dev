---
id: one-file-from-the-archive
title: One file from the archive
kind: drill
level: Easy
topics: [archives]
check: state
---

## Task

Somebody deleted `~/shop/prices/cups.csv` by mistake. Last night's backup still has it:
`~/backups/shop-2026-12-22.tar.gz`, an archive of the whole folder `~/shop`.

Bring the file back to its place, with the contents from the backup. People have been working in
`~/shop` since then, so nothing else in it may change.

## Hint 1

First look at what is in the archive. How exactly is the file called there? More than one of them
has a similar name.

## Hint 2

After the archive's name, you can tell `tar` which file to unpack. Write its path as the list shows
it. `tar` puts it below the folder you are in, so be in the right one, or name it with `-C`.

## Explanation

```sh
tar -tzf ~/backups/shop-2026-12-22.tar.gz
tar -xzf ~/backups/shop-2026-12-22.tar.gz -C ~ shop/prices/cups.csv
```

`-t` lists the archive and `-x` unpacks it. Without any names after the archive, `-x` unpacks
everything and overwrites the files that are there without asking. The orders of today would be
gone. With a name, it takes only that one.

The name has to be exactly the one in the list. `tar` knows the file as `shop/prices/cups.csv`; for
`cups.csv` or `/home/learner/shop/prices/cups.csv` it says `Not found in archive`.

The path in the archive begins with `shop/`, so it has to be unpacked in the folder that contains
`shop`. `-C ~` makes `tar` go there first. If you are in `~/shop/prices` and leave out `-C`, you get
`~/shop/prices/shop/prices/cups.csv`.

A careful way is to unpack into an empty folder first, look at the file, and then copy it. You can
also print it without unpacking anything, with `-O`:

```sh
tar -xzf ~/backups/shop-2026-12-22.tar.gz -O shop/prices/cups.csv
```
