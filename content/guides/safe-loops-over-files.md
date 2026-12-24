---
title: Loop over files safely
description: "Do something with every file in a folder, or in all folders below it, without tripping over spaces, empty folders or changed names."
category: Write better scripts
keywords: [for each file, iterate over files, loop through directory, process all files, find while read, batch rename, recursive loop, bash for file in folder]
related: [syntax/for-loop, syntax/glob, commands/find, commands/xargs, guides/filenames-with-spaces]
exercises: [every-file, rename-them-all, awkward-names, a-careful-loop, every-folder-down, flatten-the-folders, rename-photos, skipped-files]
setup: |
  mkdir -p photos/2025 photos/2026/march
  printf 'aaaa' > 'photos/desk lamp.jpg'
  printf 'bb' > photos/bookend.jpg
  printf 'c' > photos/notes.txt
  printf 'dddddd' > 'photos/2026/march/pen tray.jpg'
  printf 'eee' > photos/2025/shelf.jpg
---

Three forms cover everything. Choose by where the files are:

| The files are | Use |
|---|---|
| In one folder | `for f in folder/*.jpg` |
| In all folders below | `find … -exec`, or a loop over `find -print0` |
| In a list, one per line | `while IFS= read -r f; do …; done < list` |

## In one folder

```run
for f in photos/*.jpg; do
  echo "$f has $(wc -c < "$f") bytes"
done
```

```output
photos/bookend.jpg has 2 bytes
photos/desk lamp.jpg has 4 bytes
```

Bash replaces `photos/*.jpg` by the matching names, in alphabetical order, and each name stays
whole, whatever is in it. Two things are up to you:

- **Quote `"$f"`** each time you use it.
- **Put a folder in front**, or `./` for the current one: `for f in ./*.jpg`. A name that starts
  with a dash is then no option.

### When there may be no match

A pattern without a match stays as it is, and the loop runs once with a name that doesn't exist:

```run
for f in photos/*.png; do echo "found: $f"; done
```

```output
found: photos/*.png
```

Either skip it in the loop, or tell Bash to drop such patterns:

```run
for f in photos/*.png; do
  [[ -e $f ]] || continue
  echo "found: $f"
done
shopt -s nullglob
for f in photos/*.png; do echo "found: $f"; done
shopt -u nullglob
```

```output
```

Nothing is printed, as it should be. Use `nullglob` in scripts, and only around the loop: with it,
`ls *.png` without a match becomes `ls`, which lists everything.

### Only files, no folders

`*` also matches folders. Test what you've got:

```run
for f in photos/*; do
  [[ -f $f ]] || continue
  echo "${f##*/}"
done
```

```output
bookend.jpg
desk lamp.jpg
notes.txt
```

`${f##*/}` is the name without the folder. `for d in photos/*/` does the opposite: only folders.

Files that start with a dot aren't matched by `*`. `shopt -s dotglob` includes them.

## Rename or convert

Make the new name from the old one with a [string operation](/syntax/parameter-expansion/), and look
at the result first:

```run
for f in photos/*.jpg; do
  echo mv -n -- "$f" "${f%.jpg}-small.jpg"
done
```

```output
mv -n -- photos/bookend.jpg photos/bookend-small.jpg
mv -n -- photos/desk lamp.jpg photos/desk lamp-small.jpg
```

If that's right, remove `echo`. `-n` keeps `mv` from replacing a file that has the new name already.
The names are collected before the loop starts, so the new files don't join in.

## In all folders below

For a single command, `find` needs no loop:

```run
find photos -name '*.jpg' -exec wc -c {} + | sort -n
```

```output
 2 photos/bookend.jpg
 3 photos/2025/shelf.jpg
 4 photos/desk lamp.jpg
 6 photos/2026/march/pen tray.jpg
15 total
```

`{} +` hands over as many names as possible at once. Use `{} \;` if the command takes only one file
at a time.

When you need several steps or Bash's own features, loop over the names. `-print0` ends each with a
zero byte, and `read -d ''` reads up to one:

```run
total=0
while IFS= read -r -d '' f; do
  size=$(wc -c < "$f")
  total=$(( total + size ))
done < <(find photos -name '*.jpg' -print0)
echo "$total bytes"
```

```output
15 bytes
```

It looks odd, and each part has a reason:

| Part | Without it |
|---|---|
| `IFS=` | Spaces at the beginning and end of a name are lost |
| `-r` | Backslashes in a name are lost |
| `-d ''` | A name with a line break becomes two |
| `< <(find …)` instead of `find … \|` | The loop runs in its own shell, and `total` is lost afterwards |

`find` lists files in no particular order. For a fixed one, sort: `find … -print0 | sort -z`.

### With `**`

Bash can go down by itself. It's shorter, and good for a few thousand files:

```run
shopt -s globstar
for f in photos/**/*.jpg; do echo "$f"; done
shopt -u globstar
```

```output
photos/2025/shelf.jpg
photos/2026/march/pen tray.jpg
photos/bookend.jpg
photos/desk lamp.jpg
```

Folders whose name starts with a dot are left out. It needs Bash 4, so it doesn't work with the old
version on macOS.

## From a list

```run
printf '%s\n' 'photos/bookend.jpg' 'photos/desk lamp.jpg' > selection.txt
while IFS= read -r f; do
  if [[ ! -e $f ]]; then echo "missing: $f" >&2; continue; fi
  echo "packing $f"
done < selection.txt
```

```output
packing photos/bookend.jpg
packing photos/desk lamp.jpg
```

If a command in the loop reads its input, such as `ssh` or `ffmpeg`, it swallows the rest of the
list. Give it another one: `ssh host … < /dev/null`.
[Many pictures](/howto/convert-pictures/) and [many films](/howto/convert-audio-and-video/#a-whole-folder) have pages of their own.

## Keep the names for later

An array holds a list of names properly:

```run
shopt -s nullglob
images=(photos/*.jpg)
shopt -u nullglob
echo "${#images[@]} images, the first is ${images[0]}"
```

```output
2 images, the first is photos/bookend.jpg
```

Now you can say "nothing to do" before you start, count them, and hand them over with
`"${images[@]}"`. For the output of `find`, since Bash 4.4:
`mapfile -d '' images < <(find … -print0)`.

## When something fails half-way

A loop carries on after a failed round. Decide what you want: stop, or go on and report at the end.

```run
failed=0
for f in photos/bookend.jpg photos/gone.jpg 'photos/desk lamp.jpg'; do
  cp -- "$f" /tmp/ || failed=$(( failed + 1 ))
done
echo "$failed failed"
```

```output
cp: cannot stat 'photos/gone.jpg': No such file or directory
1 failed
```

In a script, end with `(( failed == 0 ))`, so that the exit status says whether all went well.

## What not to write

- **`for f in $(ls)`**, `for f in $(find …)`: names are cut at spaces, and a `*` in a name is
  expanded.
- **`ls | while read f`**: better, but it fails with line breaks and spaces at the ends, and `ls`
  isn't needed for it.
- **`find … | xargs rm`** without `-print0` and `-0`: deletes the wrong files when a name contains a
  space.
- **`rm` at the first try.** Run the same line with `echo` or `-print` first, read the list, and only
  then delete.
