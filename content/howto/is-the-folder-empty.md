---
title: How do I check if a folder is empty?
description: Test in a Bash script whether a folder contains anything, hidden files included, or any file of a certain kind.
category: Files and folders
keywords: [directory empty, check empty directory, test folder has files, if folder is empty, any files in folder, find empty folders]
related: [syntax/file-tests, commands/ls, commands/rmdir, howto/count-files, syntax/glob]
exercises: [is-it-there, empty-folders, every-file]
setup: |
  mkdir -p inbox outbox 'done' archive/2024/march archive/2025
  touch outbox/.keep 'done/order 1.csv' 'done/order 2.csv' archive/2025/list.txt
---

```sh
if [ -d inbox ] && [ -z "$(ls -A inbox)" ]; then
  echo "The folder is empty."
fi
```

`ls -A` lists everything in the folder, also hidden files, and nothing if it's empty. `[ -z … ]` is true when a text is
empty. `[ -d inbox ]` makes sure that the folder exists: for a missing one, `ls` prints no names either.

```run
for folder in inbox outbox; do
  if [ -d "$folder" ] && [ -z "$(ls -A "$folder")" ]; then
    echo "$folder is empty"
  else
    echo "$folder: $(ls -A "$folder")"
  fi
done
```

```output
inbox is empty
outbox: .keep
```

## Is there a file of this kind?

Often the question is whether there is anything to do. Collect the files in an array and look how many there are:

```run
shopt -s nullglob
orders=(done/*.csv)
shopt -u nullglob
if (( ${#orders[@]} == 0 )); then
  echo "Nothing to do."
else
  echo "${#orders[@]} orders, the first is ${orders[0]}"
fi
```

```output
2 orders, the first is done/order 1.csv
```

`nullglob` makes the array empty when nothing matches. Without it, the pattern itself would be in there.

## Delete a folder only if it's empty

You don't need a test. `rmdir` refuses a folder that contains something:

```run
rmdir outbox
```

```output
rmdir: failed to remove 'outbox': Directory not empty
```

## All empty folders

```run
find . -type d -empty | sort
```

```output
./archive/2024/march
./inbox
```

With `-delete` at the end, more goes than the list shows: a folder that becomes empty on the way is deleted as well, here
also `2024`:

```run
find archive -type d -empty -delete
find archive
```

```output
archive
archive/2025
archive/2025/list.txt
```

To delete only what was in the list, use `-exec rmdir {} +` instead of `-delete`.

## Usual mistakes

- **`[ -s inbox ]`** is for files. For a folder it's true on most systems, even when it's empty.
- **`[ -e inbox/* ]`** works with no file or one. With two, it says
  `binary operator expected`, with more `too many arguments`.
- **A folder that you may not read** seems empty, after an error message from `ls`. If that can happen, test it too:
  `[ -r inbox ]`.
