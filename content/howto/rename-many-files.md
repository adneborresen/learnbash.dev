---
title: How do I rename many files at once?
description: Change the ending, replace spaces or put a text in front of many file names with a short Bash loop, and see the new names first.
category: Files and folders
keywords: [batch rename, bulk rename, rename multiple files, change file extension, mass rename, replace spaces in file names, mv several files, remove spaces from filenames, lowercase filenames, add prefix to file names]
related: [guides/safe-loops-over-files, commands/rename, commands/mv, syntax/parameter-expansion, guides/filenames-with-spaces]
exercises: [rename-them-all, spaces-to-dashes, lower-case-names]
setup: |
  mkdir -p 2025
  printf 'a' > 'img_desk lamp.jpeg'
  printf 'b' > img_shelf.jpeg
  printf 'c' > img_tray.jpeg
  printf 'd' > '2025/old chair.jpeg'
---

```run
for f in *.jpeg; do
  echo mv -n -- "$f" "${f%.jpeg}.jpg"
done
```

```output
mv -n -- img_desk lamp.jpeg img_desk lamp.jpg
mv -n -- img_shelf.jpeg img_shelf.jpg
mv -n -- img_tray.jpeg img_tray.jpg
```

This only prints the commands. `${f%.jpeg}` is the name without its ending, and `-n` never replaces a file that
already has the new name. `echo` doesn't show the quotes, but `mv` gets exactly two names each time.

If the list is right, run it again without `echo`:

```run
for f in *.jpeg; do
  mv -n -- "$f" "${f%.jpeg}.jpg"
done
ls
```

```output
 2025  'img_desk lamp.jpg'   img_shelf.jpg   img_tray.jpg
```

## Other new names

Only the last part of the line changes. Always try it with `echo` first.

| You want | New name |
|---|---|
| Another ending | `"${f%.jpeg}.jpg"` |
| A text in front | `"2026-$f"` |
| Without the text in front | `"${f#img_}"` |
| `lamp` instead of `desk` | `"${f/desk/lamp}"` |
| Dashes instead of all spaces | `"${f// /-}"` |
| Everything in lower case | `"${f,,}"` |

[Parameter expansion](/syntax/parameter-expansion/) explains these forms.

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
mv -n -- img_desk lamp.jpg photo-001.jpg
mv -n -- img_shelf.jpg photo-002.jpg
mv -n -- img_tray.jpg photo-003.jpg
```

## In all folders below

With `globstar`, `**/` stands for this folder and all folders inside it. `$f` then contains the folder too:

```run
shopt -s globstar
for f in ./**/*.jp*g; do
  echo mv -n -- "$f" "${f%/*}/shop-${f##*/}"
done
shopt -u globstar
```

```output
mv -n -- ./2025/old chair.jpeg ./2025/shop-old chair.jpeg
mv -n -- ./img_desk lamp.jpg ./shop-img_desk lamp.jpg
mv -n -- ./img_shelf.jpg ./shop-img_shelf.jpg
mv -n -- ./img_tray.jpg ./shop-img_tray.jpg
```

`${f%/*}` is the folder and `${f##*/}` the name, so only the name changes. Don't leave out the `./` at the beginning:
a file right here would have no folder to cut off. For a new ending, `"${f%.jpeg}.jpg"` works as before.

## Usual mistakes

- **`mv *.jpeg *.jpg`** can't work: the shell replaces the patterns before `mv` starts, and `mv` takes the last name for
  a folder: `target '*.jpg': No such file or directory`. With exactly one `.jpeg` and one `.jpg`, the second file is
  overwritten.
- **A file kept its old name.** `-n` skips it without a message when the new name exists. `mv -nv` prints what was
  renamed.
- **`mv: cannot stat '*.jpeg'`**: no file matched. Check the folder and the capitals: `.JPEG` is another ending.
- **`rename` from a web page doesn't work.** There are two programs with this name, and they take different patterns.
  See [rename](/commands/rename/).
