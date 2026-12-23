---
title: How do I get the newest file in a folder?
description: Find the file that was changed last, on the screen or in a script, also in all folders below, and check how old it is.
category: Files and folders
keywords: [latest file, most recent file, last modified file, newest backup, ls -t head -1, most recently changed, last file in directory]
related: [commands/ls, commands/find, syntax/file-tests, howto/delete-old-files, howto/date-in-a-file-name]
exercises: [newest-file, changed-lately]
setup: |
  mkdir -p 'backups/before the move'
  for n in 3 2 1; do
    printf 'x' > "backups/shop 2026-03-0$n.tar.gz"
    touch -d "2026-03-0$n 03:30" "backups/shop 2026-03-0$n.tar.gz"
  done
  printf 'notes\n' > backups/README.txt
  touch -d '2026-03-05 09:00' backups/README.txt
  printf 'x' > 'backups/before the move/shop.tar.gz'
  touch -d '2026-04-01 12:00' 'backups/before the move/shop.tar.gz' 'backups/before the move'
---

```sh
ls -t backups | head -n 1
```

`-t` sorts by the last change, the newest first. That's quick, but takes everything into account, folders too. For one
kind of file, let the shell choose the names:

```run
ls -t backups | head -n 1
ls -t backups/*.tar.gz | head -n 1
```

```output
before the move
backups/shop 2026-03-03.tar.gz
```

To look at the newest ones with their dates, use `ls -ltr backups`: the newest is at the bottom, above your prompt.

## In a script

`-nt` means "newer than". This loop needs no output of `ls`, works with every name, and notices when there is no file:

```run
newest=
for f in backups/*.tar.gz; do
  if [[ -f $f && ( -z $newest || $f -nt $newest ) ]]; then
    newest=$f
  fi
done
echo "The newest is '$newest'."
```

```output
The newest is 'backups/shop 2026-03-03.tar.gz'.
```

If `$newest` is empty at the end, nothing matched.

## The date is in the name

Then the names in alphabetical order are in the right order too, and the last one is the newest. That's still true after
the files have been copied and all have a new date:

```run
files=(backups/shop*.tar.gz)
echo "${files[-1]}"
```

```output
backups/shop 2026-03-03.tar.gz
```

It works for dates like `2026-03-01`, not for `1.3.2026`. When no file matches, you get the pattern itself: test the
result with `[[ -f … ]]` before you use it.

## In all folders below

```run
find backups -type f -printf '%TF %TH:%TM  %p\n' | sort | tail -n 2
```

```output
2026-03-05 09:00  backups/README.txt
2026-04-01 12:00  backups/before the move/shop.tar.gz
```

`%TF` is the date of the last change, `%TH:%TM` the time.

## Is it new enough?

For a backup, that's the real question. `-mmin -1500` finds what was changed in the last 25 hours:

```run
if [ -z "$(find backups -name '*.tar.gz' -mmin -1500)" ]; then
  echo "No backup since yesterday."
fi
```

```output
No backup since yesterday.
```

## Usual mistakes

- **The folder is missing in the name.** `ls -t backups` prints names without `backups/`. In a command, write
  `"backups/$(ls -t backups | head -n 1)"`.
- **Quotes forgotten.** `cp $newest /srv` falls apart at the spaces. Write `cp "$newest" /srv`.
- **Newest means changed last**, not created last. A copy made with `cp` counts as changed now.
