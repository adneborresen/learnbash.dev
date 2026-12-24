---
title: rmdir
description: Removes empty folders, and refuses to remove anything else.
category: Files and folders
keywords: [remove folder, delete empty folder, delete directory, remove directory]
usage: rmdir [OPTION]... DIRECTORY...
options:
  - flags: ["-p", "--parents"]
    text: Also remove the folders above it in the given path, as long as they are empty.
  - flags: ["-v", "--verbose"]
    text: Print a line for each folder that is removed.
  - flags: ["--ignore-fail-on-non-empty"]
    text: Don't report an error when a folder is not empty; leave it as it is.
related: [commands/rm, commands/mkdir, commands/find, errors/directory-not-empty]
exercises: [empty-folders]
setup: |
  mkdir -p old-photos drafts uploads/2025/june
  printf 'price list\n' > drafts/prices.txt
  touch old-photos/.thumbnails
  mkdir -p cache/a cache/b
  printf 'x\n' > cache/b/page.html
  mkdir empty
---

## Remove an empty folder

```run
rmdir empty
ls
```

```output
cache  drafts  old-photos  uploads
```

`rmdir` never deletes files. If something is left in the folder, it stops and changes nothing:

```run
rmdir drafts
```

```output
rmdir: failed to remove 'drafts': Directory not empty
```

That makes it the safe choice when a folder *should* be empty. `rm -r` would delete the contents too.

## It looks empty, but it isn't

`ls` doesn't show hidden files. `ls -A` does:

```run
ls old-photos
rmdir old-photos
ls -A old-photos
```

```output
rmdir: failed to remove 'old-photos': Directory not empty
.thumbnails
```

If you don't need what it shows, delete those files and try again, or remove everything with
`rm -r old-photos`.

## Remove a path of empty folders

With `-p`, `rmdir` removes the last folder of the path, then the one above it, and so on.

```run
rmdir -pv uploads/2025/june
```

```output
rmdir: removing directory, 'uploads/2025/june'
rmdir: removing directory, 'uploads/2025'
rmdir: removing directory, 'uploads'
```

It stops with an error at the first folder that still contains something else, and leaves that one alone.

## Remove all empty folders inside a folder

`find` finds them. Print them first, then replace `-print` with `-delete`:

```run
find cache -type d -empty -print
find cache -type d -empty -delete
ls cache
```

```output
cache/a
b
```

A folder that only becomes empty because its last subfolder was deleted is removed as well: `-delete`
works from the inside to the outside. If nothing is left in the end, `cache` itself goes too.

## Usual mistakes

- **`Not a directory`.** The name belongs to a file. Delete files with `rm`.
- **`rmdir *` prints many errors.** It tries every name and complains about each file and each folder
  that isn't empty. The empty folders are removed.
