---
title: rm
description: Deletes files, and with -r whole folders. There is no recycle bin.
category: Files and folders
keywords: [delete, remove, delete file, remove file, delete folder, remove directory, erase, rm -rf]
usage: rm [OPTION]... FILE...
options:
  - flags: ["-r", "-R", "--recursive"]
    text: Delete folders with everything in them.
  - flags: ["-f", "--force"]
    text: Never ask, and don't complain about files that don't exist.
  - flags: ["-i"]
    text: Ask before every single deletion.
  - flags: ["-I"]
    text: Ask once before deleting more than three files, or a folder with -r.
  - flags: ["-v", "--verbose"]
    text: Print the name of each file that is deleted.
  - flags: ["-d", "--dir"]
    text: Delete empty folders too.
  - flags: ["--one-file-system"]
    text: With -r, don't go into folders that are on another disk or file system.
  - flags: ["--no-preserve-root"]
    text: Switch off the protection that stops rm -r from deleting /, the whole system.
related: [commands/rmdir, commands/mv, commands/find, syntax/glob, errors/permission-denied]
exercises: [remove-the-junk, names-that-bite, clear-out-the-old]
setup: |
  mkdir -p logs old-site/css
  printf 'note\n' > note.txt
  printf 'junk\n' > junk.txt
  for i in 1 2 3; do printf 'log\n' > "logs/app-$i.log"; done
  printf 'keep\n' > logs/README
  printf 'old\n' > old-site/index.html
  printf 'old\n' > old-site/css/main.css
  printf 'odd\n' > ./-draft.txt
---

## Delete a file

```run
rm junk.txt
ls
```

```output
-draft.txt  logs  note.txt  old-site
```

The file is gone at once. There is no recycle bin and no undo: without a backup it can't be brought
back. If you may still need the file, move it to another folder with `mv` instead.

## Look before you delete

With a pattern such as `*.log`, first show what it matches. The shell gives `ls` and `rm` the same names:

```run
ls logs/*.log
rm -v logs/*.log
```

```output
logs/app-1.log  logs/app-2.log  logs/app-3.log
removed 'logs/app-1.log'
removed 'logs/app-2.log'
removed 'logs/app-3.log'
```

`-v` prints what was deleted. `-i` asks before each file, `-I` asks once when there are more than three.

## Delete a folder

`rm` refuses a folder. `-r` deletes it with everything in it, so look inside first:

```run
rm old-site
ls -R old-site
rm -r old-site
```

```output
rm: cannot remove 'old-site': Is a directory
old-site:
css  index.html

old-site/css:
main.css
```

If the folder should be empty, use `rmdir`: it stops when something is left.

## What -f does

`-f` never asks and stays silent about files that don't exist. That is useful in scripts that clean up:

```run
rm missing.txt
rm -f missing.txt; echo "exit status: $?"
```

```output
rm: cannot remove 'missing.txt': No such file or directory
exit status: 0
```

`-f` doesn't give you more permissions, and most folders can be deleted with `-r` alone. Adding it by
habit only takes away the last question. Without `-f`, `rm` asks about files you have no write
permission for:

```
rm: remove write-protected regular file 'prices.csv'?
```

`y` deletes the file, anything else keeps it.

## A name that starts with a dash

`rm` takes it for an option. Put `--` before the names, or write the name with `./` in front:

```run
rm -- -draft.txt
ls
```

```output
logs  note.txt
```

In a script, always write `rm -- "$file"`.

## Usual mistakes

- **A space too many.** `rm -r logs/ *` deletes `logs` and then everything else in the folder.
  `rm -r logs/*` deletes only what is in `logs`. Read the line again before you press Enter.
- **An empty variable in a script.** If `dir` isn't set, `rm -rf "$dir"/*` becomes `rm -rf /*`. Write
  `rm -rf "${dir:?}"/*`: Bash then stops with an error instead.
- **`Permission denied`.** Deleting changes the folder, so you need write permission in the folder.
  The file's own permissions don't matter.
- **`rm -r *` leaves hidden files.** `*` doesn't match names that start with a dot.
- **`Argument list too long`.** The pattern matches more names than fit on one command line. Let `find` delete
  them. `find logs -maxdepth 1 -name '*.log' -print` shows them; with `-delete` instead of `-print` it deletes them.
  Without `-maxdepth 1`, it goes through the folders inside too.
- **The disk is still full.** A deleted file takes up space until the last program that has it open closes it.
  `lsof +L1` lists such files.
