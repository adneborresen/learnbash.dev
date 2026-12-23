---
id: same-content
title: The same file twice
kind: drill
level: Hard
topics: [search, pipes]
check: state
other_ways:
  groups-apart: "`-print0` and `-0` hand over any name safely, and `--all-repeated=separate` puts an empty line between the groups. An MD5 checksum has only 32 characters. It's fine for finding copies, but not for anything to do with security."
---

## Task

`~/documents` has copies of copies. Somebody saved a file under a new name, put it in another
folder, or got it back by mail. Find them all.

Write to `~/twins.txt` the path of every file under `~/documents` whose contents also exist in
another file there. One path per line. Files with the same contents stand directly below each other:

```
/home/learner/documents/a.txt
/home/learner/documents/archive/copy of a.txt
/home/learner/documents/b.txt
/home/learner/documents/new b.txt
/home/learner/documents/old b.txt
```

- Only the contents count, down to the last byte. Name, folder and date don't.
- An empty line between two groups is fine. Apart from that, only paths are in the file. The order
  of the groups doesn't matter.
- Leave the documents as they are.

## Hint 1

Comparing every file with every other takes ages. Give each file a fingerprint instead that depends
only on its contents. Equal contents have equal fingerprints, and equal lines are easy to find once
they are next to each other.

## Hint 2

`sha256sum` prints a fingerprint of 64 characters, two more characters, then the name.
`find … -exec … {} +` runs it on all files. After `sort`, twins are neighbours. `uniq` can compare
only the first characters of a line (`-w`) and print all lines of a group (`-D`). At the end, cut
the fingerprint off without touching the spaces in the names.

## Explanation

```sh
find ~/documents -type f -exec sha256sum {} + | sort | uniq -w 64 -D | cut -c 67- > ~/twins.txt
```

Step by step:

1. `sha256sum` makes a checksum of each file. If one byte differs, the checksum is completely
   different. Two different files with the same one have never been found.
2. `sort` puts equal checksums next to each other, because every line begins with one.
3. `uniq -w 64` compares only the first 64 characters, the checksum. `-D` prints *all* lines that
   have an equal neighbour. (`-d` would print one per group.)
4. `cut -c 67-` keeps the line from character 67 on, which is the path with all its spaces.
   `awk '{ print $2 }'` would stop at the first space.

With `--all-repeated=separate` instead of `-D`, `uniq` puts an empty line between the groups.

Size and first line are only hints. `invoice 1041.txt` and `invoice 1042.txt` have the same size,
and `notes.txt` and `notes copy.txt` look the same on the screen: one of them has no newline at its
end. The size is good for saving time, though. Files of different sizes can't be equal, so with very
many large files you would only make checksums where a size occurs twice.

`awk` can do the last two steps as well. It keeps the previous line and compares the first field:

```sh
… | sort | awk '{ path = substr($0, 67) }
  $1 == last { if (!shown) print first; print path; shown = 1; next }
  { last = $1; first = path; shown = 0 }'
```

Before you delete one of two twins, ask yourself which one others use. Equal contents doesn't mean
that one of them is superfluous.
