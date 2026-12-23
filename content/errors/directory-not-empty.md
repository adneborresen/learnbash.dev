---
title: "Directory not empty"
description: "rmdir only deletes empty folders, and mv doesn't merge two folders. Look for hidden files, then decide."
category: Files and permissions
keywords: ["rmdir: failed to remove: Directory not empty", "delete folder with files", "remove non-empty folder", "mv: cannot overwrite: Directory not empty", "cannot move: Directory not empty", ENOTEMPTY, "merge folders"]
related: [commands/rmdir, commands/rm, commands/mv, commands/rsync]
exercises: [remove-the-junk, tidy-the-inbox]
setup: |
  mkdir -p export old-photos new/photos photos
  printf 'x\n' > export/.lock
  printf 'x\n' > old-photos/desk.jpg
  printf 'x\n' > photos/lamp.jpg
  printf 'x\n' > new/photos/chair.jpg
---

## What it means

```run
rmdir export
```

```output
rmdir: failed to remove 'export': Directory not empty
```

`rmdir` deletes a folder only when there is nothing in it. That's what makes it safe: it can't delete
anything you've forgotten about.

## The folder looks empty

`ls` doesn't show names that start with a dot. `ls -A` does:

```run
ls export
ls -A export
```

```output
.lock
```

If the hidden files aren't needed, delete them by name, then the folder:

```run
rm export/.lock
rmdir export
```

## Delete the folder with everything in it

Look first at what would go. There is no undo and no recycle bin:

```run
find old-photos
```

```output
old-photos
old-photos/desk.jpg
```

```run
rm -r old-photos
```

If you aren't sure, move it out of the way instead (`mv old-photos /tmp/`), and delete it when nobody
has missed it. The contents of `/tmp` don't survive a restart on many systems.

## mv doesn't merge folders

`mv` can replace a folder only if that is empty. Here both folders have files:

```run
mv new/photos .
```

```output
mv: cannot overwrite './photos': Directory not empty
```

Nothing was moved. Older versions word it `cannot move 'new/photos' to './photos': Directory not empty`.
Move the files instead of the folder. `-n` never replaces a file that's already there:

```run
mv -n new/photos/* photos/
ls photos
rmdir new/photos
```

```output
chair.jpg  lamp.jpg
```

`rmdir` at the end proves that all files were moved: it would refuse if one had stayed behind, because
its name was taken or starts with a dot.

For folders inside folders, `rsync -a new/photos/ photos/` merges them. It copies, so the originals stay
until you delete them.

## It comes back at once

If `rm -r` itself reports `Directory not empty`, something is writing new files while you delete, such
as a running service or an editor. Stop it first; `lsof +D FOLDER` shows which programs have files open
there.

## In scripts

`rmdir --ignore-fail-on-non-empty FOLDER` deletes the folder if it's empty and otherwise says nothing.
To clear away all empty folders, list them first, then add `-delete`:

```run
find . -mindepth 1 -type d -empty
```

```output
./new
```

## Usual mistakes

- **`rm -r *` to empty a folder.** It leaves the hidden files, and it deletes the wrong things if you
  are in the wrong place. Name the folder: `rm -r export`.
- **`.*` for the hidden files.** Before Bash 5.2, it also stands for `..`, the folder above. `rm` refuses
  to delete that, but `chmod -R` or `chown -R` would change everything in it. Delete the folder and
  create it again instead.
