---
title: patch
description: Applies the changes from a diff to your files, and can take them back again.
category: Archives and copies
keywords: [apply patch, apply diff, .patch file, "patch -p1", undo patch, reject file]
usage: patch [OPTION]... [FILE [PATCHFILE]]
options:
  - flags: ["-p", "--strip"]
    arg: NUMBER
    text: Remove this many folders from the start of the file names in the patch.
  - flags: ["-i", "--input"]
    arg: PATCHFILE
    text: Read the patch from this file instead of from the input.
  - flags: ["--dry-run"]
    text: Only show whether the patch fits, without changing anything.
  - flags: ["-R", "--reverse"]
    text: Take the changes of a patch back.
  - flags: ["-b", "--backup"]
    text: Keep each original file as a copy with .orig at the end.
  - flags: ["-N", "--forward"]
    text: Skip changes that seem to be applied already instead of asking.
  - flags: ["-d", "--directory"]
    arg: FOLDER
    text: Go to this folder first.
related: [commands/diff, commands/sed, commands/cp]
exercises: []
setup: |
  mkdir -p shop new/shop
  printf 'desk lamp 29\noffice chair 89\nstanding desk 199\n' > prices.txt
  sed 's/89/95/' prices.txt > prices-new.txt
  touch -d '2025-03-02 09:00' prices.txt
  touch -d '2025-03-03 11:30' prices-new.txt
  printf 'port=8080\ndebug=yes\ncache=60\n' > shop/shop.conf
  sed 's/yes/no/' shop/shop.conf > new/shop/shop.conf
  (cd new && diff -u ../shop/shop.conf shop/shop.conf | sed 's,^--- ../,--- a/,; s,^+++ ,+++ b/,') > debug-off.patch || true
  rm -r new
---

## Make a patch, apply it

`diff -u` describes the difference between two files. `patch` makes the same change to another copy:

```run
diff -u prices.txt prices-new.txt > prices.patch
cat prices.patch
```

```output
--- prices.txt	2025-03-02 09:00:00.000000000 +0000
+++ prices-new.txt	2025-03-03 11:30:00.000000000 +0000
@@ -1,3 +1,3 @@
 desk lamp 29
-office chair 89
+office chair 95
 standing desk 199
```

Lines with `-` go, lines with `+` come, the others show the place. Check first whether it fits, then
apply it:

```run
patch --dry-run prices.txt prices.patch
patch prices.txt prices.patch
cat prices.txt
```

```output
checking file prices.txt
patching file prices.txt
desk lamp 29
office chair 95
standing desk 199
```

`patch` doesn't depend on line numbers alone: it looks for the surrounding lines, so it often still
fits when the file has changed elsewhere.

## Take it back

```run
patch -R prices.txt prices.patch
grep chair prices.txt
```

```output
patching file prices.txt
office chair 89
```

## A patch for a whole folder

Patches from Git and other projects name the files themselves, with an extra folder in front:

```run
head -n 2 debug-off.patch | cut -f 1
```

```output
--- a/shop/shop.conf
+++ b/shop/shop.conf
```

`-p1` removes one folder from the start of each name, here `a/` and `b/`. Go to the project's folder
and send the patch to `patch` with `<`:

```run
patch -p1 < debug-off.patch
cat shop/shop.conf
```

```output
patching file shop/shop.conf
port=8080
debug=no
cache=60
```

In a Git repository, `git apply debug-off.patch` does the same and changes nothing at all if one part
doesn't fit.

## When it doesn't fit

```run
printf 'wall clock 35\nrug 120\n' > other.txt
patch other.txt prices.patch
```

```output
patching file other.txt
Hunk #1 FAILED at 1.
1 out of 1 hunk FAILED -- saving rejects to file other.txt.rej
```

A hunk is one block of changes. Those that fit are applied; the others are saved in the `.rej` file.
Open both files and make that change by hand.

## Usual mistakes

- **"can't find file to patch"**: wrong folder or wrong number. Look at the names in the patch and try
  `-p1` or `-p0` with `--dry-run`.
- **"Reversed (or previously applied) patch detected!"**: the change is in the file already. Answer `n` to
  both questions. In scripts, use `-N`, so that it doesn't ask.
- **`patch file.patch`** waits for input: the single name is taken as the file to change. Write
  `patch < file.patch`, or `patch -i file.patch`.
- **One half is applied, the other isn't.** That's hard to undo with `-R`. Try `--dry-run` first, or keep
  copies with `-b`.
