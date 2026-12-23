---
title: How do I rename many files at once?
description: Change the ending, replace spaces or put a text in front of many file names with a short Bash loop, and see the new names first.
category: Files and folders
keywords: [batch rename, bulk rename, rename multiple files, change file extension, mass rename, replace spaces in file names, mv several files]
related: [guides/safe-loops-over-files, commands/rename, commands/mv, syntax/parameter-expansion, guides/filenames-with-spaces]
exercises: [rename-them-all, spaces-to-dashes, lower-case-names]
setup: |
  mkdir -p photos/2025
  printf 'a' > 'photos/IMG_desk lamp.jpeg'
  printf 'b' > photos/IMG_shelf.jpeg
  printf 'c' > photos/IMG_Tray.jpeg
  printf 'd' > 'photos/2025/old chair.jpeg'
---

```sh
for f in *.jpeg; do
  echo mv -n -- "$f" "${f%.jpeg}.jpg"
done
```

This only prints the commands. Read them, then run it again without `echo`. `${f%.jpeg}` is the name without its
ending, and `-n` never replaces a file that already has the new name.

```run
cd photos
for f in *.jpeg; do echo mv -n -- "$f" "${f%.jpeg}.jpg"; done
```

```output
mv -n -- IMG_Tray.jpeg IMG_Tray.jpg
mv -n -- IMG_desk lamp.jpeg IMG_desk lamp.jpg
mv -n -- IMG_shelf.jpeg IMG_shelf.jpg
```

`echo` doesn't show the quotes, but `mv` gets exactly two names each time. So now for real:

```run
for f in *.jpeg; do mv -n -- "$f" "${f%.jpeg}.jpg"; done
ls
```

```output
 2025  'IMG_desk lamp.jpg'   IMG_shelf.jpg   IMG_Tray.jpg
```

## Other new names

Only the last part of the line changes. Always try it with `echo` first.

| You want | New name |
|---|---|
| Another ending | `"${f%.jpeg}.jpg"` |
| A text in front | `"2026-$f"` |
| Without the text in front | `"${f#IMG_}"` |
| `lamp` instead of `desk` | `"${f/desk/lamp}"` |
| Dashes instead of all spaces | `"${f// /-}"` |
| Everything in lower case | `"${f,,}"` |

```run
for f in *.jpg; do mv -n -- "$f" "${f// /-}"; done
for f in *.jpg; do mv -n -- "$f" "${f#IMG_}"; done
ls
```

```output
2025  desk-lamp.jpg  shelf.jpg  Tray.jpg
```

## Number the files

`printf -v` puts the text into a variable, here with a number of three digits:

```run
n=1
for f in *.jpg; do
  printf -v new 'photo-%03d.jpg' "$n"
  echo mv -n -- "$f" "$new"
  n=$((n + 1))
done
```

```output
mv -n -- Tray.jpg photo-001.jpg
mv -n -- desk-lamp.jpg photo-002.jpg
mv -n -- shelf.jpg photo-003.jpg
```

## In all folders below

With `globstar`, `**/` stands for this folder and all folders inside it:

```run
shopt -s globstar
for f in **/*.jpeg; do echo mv -n -- "$f" "${f%.jpeg}.jpg"; done
shopt -u globstar
```

```output
mv -n -- 2025/old chair.jpeg 2025/old chair.jpg
```

Here `$f` contains the folder too. A change of the ending is fine. The others in the table would change the
folder's name as well: use `"${f%/*}/"` for the folder and `"${f##*/}"` for the name.

## Usual mistakes

- **`mv *.jpeg *.jpg`** can't work: the shell replaces both patterns before `mv` starts. With exactly one `.jpeg`
  and one `.jpg`, it overwrites the second file.
- **A file kept its old name.** With `-n`, `mv` skips it silently when the new name exists. `mv -nv` prints what was
  renamed.
- **`mv: cannot stat '*.jpeg'`**: no file matched. Check the folder and capital letters: `.JPEG` is another ending.
