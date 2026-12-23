---
id: pack-it-up
title: Pack it up
module: storage
concept: "A folder in one compressed file"
introduces: ["tar -c"]
reuses: ["cd", "relative path", "ls -l", "du"]
check: state
---

## Story

The winter catalogue is ready to be printed: the folder `~/catalogue`, with 37 files in several folders.
The print shop has a form on its website where you can upload **one** file, of 100 KB at most. Hoa has
begun to send the pages one by one, and the print shop has asked her to stop.

## Goal

Pack the folder into one compressed archive, `~/catalogue.tar.gz`.

- Everything in `~/catalogue` is in it. One file there is hidden, and the printers need it.
- When the print shop unpacks the archive, anywhere, they get exactly one folder, `catalogue`, and
  everything is in that.
- It is smaller than 100 KB. The folder has about 350 KB, so it has to be compressed.
- `~/catalogue` itself stays as it is.

## Hint 1

One program puts many files and folders into a single file and remembers which folder each of them was
in. It can compress the result at the same time. The names it stores are the names you type, so think
about where you are when you start it.

## Hint 2

The program is `tar`. Its options are written together: `-c` creates an archive, `-z` compresses it, and
`-f` says that the name of the archive comes next. After that name comes what goes in.

Be in the folder that **contains** `catalogue`, and name the folder, not the files in it.

## Hint 3

```sh
cd ~
tar -czf catalogue.tar.gz catalogue
```

The archive comes first, then the folder. `ls -lh catalogue.tar.gz` shows the size, and
`tar -tzf catalogue.tar.gz` the names in it. They should all begin with `catalogue/`.

## Explanation

**`tar`** collects files and folders in one file, the archive. The letters are its options:

| Option | Meaning |
|---|---|
| `-c` | create an archive |
| `-z` | compress it with gzip |
| `-f NAME` | the archive's name; it follows right after the `f`, so `f` is the last letter (`-cfz` makes an archive called `z`) |

The order is different from `cp`: `tar -czf ARCHIVE WHAT…`, first the new file, then what goes in.

`tar` stores the names as you type them, and unpacking creates exactly these. It makes a difference to the
person who gets the archive:

| Typed | Stored as | They get |
|---|---|---|
| `tar -czf … catalogue` | `catalogue/pages/…` | one folder, `catalogue` |
| `tar -czf … ~/catalogue` | `home/learner/catalogue/…` | your folders `home` and `learner` around it |
| `tar -czf … *`, inside the folder | `pages/…` | loose files, all over the folder they are in |

In the second case you see a message, ``Removing leading `/' from member names``. It isn't an error, but a
sign that you have typed a full path.

The third case has another problem: `*` leaves out names that begin with a dot, here `.print-settings`.
Name the folder, and everything in it is packed, hidden or not.

Without `-z` you get an archive as well, only it isn't compressed. `tar` doesn't look at the name you
choose, so a `catalogue.tar.gz` made with `-cf` is much too large, and some programs refuse
it. (With `-a` in place of `-z`, `tar` does choose the compression by the name.) A common short form
of the ending is `.tgz`.

Text gets much smaller: a letter to about half, long lists and web pages often to a tenth. Photos, films and music are compressed already, so
packing them saves hardly any space. It's still practical, because it makes one file out of many.
