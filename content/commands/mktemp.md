---
title: mktemp
description: Creates a temporary file or folder with a name nobody else uses, and prints that name.
category: Files and folders
keywords: [temporary file, temp folder, unique file name, scratch file, tmp, temp file]
usage: mktemp [OPTION]... [TEMPLATE]
options:
  - flags: ["-d", "--directory"]
    text: Create a folder instead of a file.
  - flags: ["-p", "--tmpdir"]
    arg: DIR
    text: Create it in this folder instead of /tmp.
  - flags: ["--suffix"]
    arg: SUFFIX
    text: Put this at the end of the name, such as .csv.
  - flags: ["-t"]
    text: Create it in /tmp (or $TMPDIR) with a name made from your template. Outdated; use --tmpdir.
  - flags: ["-u", "--dry-run"]
    text: Only print a name and create nothing. Unsafe, because someone else can take the name first.
  - flags: ["-q", "--quiet"]
    text: Print no error message when it fails.
related: [commands/trap, syntax/trap, commands/mv, guides/script-template]
exercises: [a-private-scratch-file, clean-up-after-yourself]
setup: |
  printf 'chair,120\nlamp,49\nbulb,3\n' > prices.csv
---

## Create a temporary file

`mktemp` creates an empty file and prints its name. Save the name in a variable:

```run
tmp=$(mktemp)
echo "$tmp"
ls -l "$tmp"
```

```output
/tmp/tmp.…
-rw------- 1 learner learner 0 … /tmp/tmp.…
```

The random part makes sure that two scripts running at the same time don't write to the same file. Only
you can read it, so it's also a fair place for data that others shouldn't see.

## Use it, then delete it

Nothing deletes the file for you when your script ends. In a script, `trap` does it, whatever happens:

```run
cat > sort-prices.sh <<'SCRIPT'
#!/bin/bash
tmp=$(mktemp) || exit 1
trap 'rm -f -- "$tmp"' EXIT
sort prices.csv > "$tmp"
cat "$tmp" > prices.csv
SCRIPT
bash sort-prices.sh
cat prices.csv
```

```output
bulb,3
chair,120
lamp,49
```

`|| exit 1` stops the script when no file could be created, for example because the disk is full.

## A folder for several files

One folder is easier to clean up than many files. Create what you need in it and delete it with `rm -r`:

```run
dir=$(mktemp -d)
touch "$dir/errors.log" "$dir/report.txt"
ls "$dir"
rm -r -- "$dir"
```

```output
errors.log  report.txt
```

## Choose the name or the place

In a template, a row of `X` stands for random characters. At least three are needed; six are usual. A template
creates the file in the current folder, `--tmpdir` puts it in `/tmp`:

```run
mktemp backup.XXXXXX
mktemp --tmpdir backup.XXXXXX
mktemp --suffix=.csv
```

```output
backup.…
/tmp/backup.…
/tmp/tmp.….csv
```

If you replace a file with the temporary one, create it in the same folder: `mktemp prices.csv.XXXXXX`. Then
`mv` only has to change a name, and nobody ever sees a half-written file. The new file has the
permissions `600`; change them with `chmod` first if others must read it.

## Usual mistakes

- **A fixed name such as `/tmp/output`.** Two runs overwrite each other's data, and on a shared machine
  somebody else may have created that file or a link with that name.
- **`too few X's in template`.** Without a row of at least three `X`, the word after `mktemp` isn't a template.
  For a file with a fixed name you don't need `mktemp`.
- **`$tmp` without quotes.** Quote it like every variable: a template or `TMPDIR` may contain spaces.
