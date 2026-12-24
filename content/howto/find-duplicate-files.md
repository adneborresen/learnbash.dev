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

```run
find photos -type f -exec sha256sum {} + | sort |
  uniq -w 64 --all-repeated=separate | cut -c 67-
```

```output
photos/shelf-copy.jpg
photos/shelf.jpg

photos/2025/IMG_2041.jpg
photos/desk lamp (1).jpg
photos/desk lamp.jpg
```

`sha256sum` calculates a fingerprint of each file: files with the same contents have the same one. `sort` puts them
next to each other. `uniq -w 64` compares only the fingerprint, which has 64 characters, and prints all lines that
repeat, with an empty line between the groups. `cut` removes the fingerprint.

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
photos/shelf.jpg
photos/desk lamp (1).jpg
photos/desk lamp.jpg
```

Open `extra.txt` in an editor and change it until it contains only what may go. Here
the best names would go, so two of the lines need changing. Then delete what is in the list, one name per line:

```run
cat > extra.txt <<'END'
photos/shelf-copy.jpg
photos/desk lamp (1).jpg
photos/2025/IMG_2041.jpg
END
xargs -d '\n' -r rm -v -- < extra.txt
```

```output
removed 'photos/shelf-copy.jpg'
removed 'photos/desk lamp (1).jpg'
removed 'photos/2025/IMG_2041.jpg'
```

Check that at least one file of each group stays. There is no undo.

## Are these two the same?

For two files, `cmp` is enough. No output means that they are the same:

```sh
cmp 'desk lamp.jpg' 'desk lamp (1).jpg' && echo same
```

## Very many files

The lines above read every file from start to end. The program `fdupes` first compares the sizes and reads only
files of equal size: `fdupes -r photos`. Most systems have it as a package; it isn't on this machine. It's also the way
on a Mac, where `uniq` has no `-w`.

## Usual mistakes

- **Empty files are all "the same".** Leave them out with `find photos -type f ! -empty …`.
- **Photos that look the same but aren't listed.** One other byte is enough, for example another size or date in the
  photo's data.
- **Deleting copies that a program needs.** In folders like `node_modules` or `.git`, equal files are normal.
