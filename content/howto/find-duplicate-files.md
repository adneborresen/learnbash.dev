---
title: How do I find duplicate files?
description: Find files with the same contents under different names by comparing checksums, and delete the extra copies safely.
category: Files and folders
keywords: [duplicate files, same content, identical files, find double files, remove duplicate photos, fdupes, checksum duplicates]
related: [commands/sha256sum, commands/uniq, commands/find, howto/compare-two-folders, commands/cmp]
exercises: [same-content, is-it-intact]
setup: |
  mkdir -p photos/2025
  printf 'red lamp' > 'photos/desk lamp.jpg'
  cp 'photos/desk lamp.jpg' 'photos/desk lamp (1).jpg'
  cp 'photos/desk lamp.jpg' photos/2025/IMG_2041.jpg
  printf 'oak shelf' > photos/shelf.jpg
  cp photos/shelf.jpg photos/shelf-copy.jpg
  printf 'tray' > photos/tray.jpg
---

```sh
find photos -type f -exec sha256sum {} + | sort |
  uniq -w 64 --all-repeated=separate | cut -c 67-
```

`sha256sum` calculates a fingerprint of each file: files with the same contents have the same one. `sort` puts them
next to each other. `uniq -w 64` compares only the fingerprint, which has 64 characters, and prints all lines that
repeat, with an empty line between the groups. `cut` removes the fingerprint.

```run
find photos -type f -exec sha256sum {} + | sort |
  uniq -w 64 --all-repeated=separate | cut -c 67-
```

```output
photos/2025/IMG_2041.jpg
photos/desk lamp (1).jpg
photos/desk lamp.jpg

photos/shelf-copy.jpg
photos/shelf.jpg
```

The names don't matter, only the contents. Nothing has been changed yet.

## Delete the extra copies

The computer doesn't know which copy you want to keep. So write the list to a file and decide yourself. This one
leaves out the first file of each group:

```run
find photos -type f -exec sha256sum {} + | sort |
  awk 'seen[substr($0, 1, 64)]++' | cut -c 67- > extra.txt
cat extra.txt
```

```output
photos/desk lamp (1).jpg
photos/desk lamp.jpg
photos/shelf.jpg
```

Open `extra.txt` in an editor and change it until it contains only what may go. Here the good names would be
deleted, so two lines have to be swapped. Then delete what is in the list, one name per line:

```run
printf '%s\n' photos/2025/IMG_2041.jpg 'photos/desk lamp (1).jpg' \
  photos/shelf-copy.jpg > extra.txt
xargs -d '\n' -r rm -v -- < extra.txt
```

```output
removed 'photos/2025/IMG_2041.jpg'
removed 'photos/desk lamp (1).jpg'
removed 'photos/shelf-copy.jpg'
```

Check that at least one file of each group stays. There is no undo.

## Are these two the same?

For two files, `cmp` is enough. No output means that they are the same:

```sh
cmp 'desk lamp.jpg' 'desk lamp (1).jpg' && echo same
```

## Very many files

The lines above read every file from start to end. The program `fdupes` first compares the sizes and reads only
files of equal size: `fdupes -r photos`. Most systems have it as a package; it isn't on this machine.

## Usual mistakes

- **Empty files are all "the same".** Leave them out with `find photos -type f ! -empty …`.
- **Photos that look the same but aren't listed.** One other byte is enough, for example another size or date in the
  photo's data.
- **Deleting copies that a program needs.** In folders like `node_modules` or `.git`, equal files are normal.
