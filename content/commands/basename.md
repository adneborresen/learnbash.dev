---
title: basename
description: Prints the last part of a path, the file name without the folders.
category: Files and folders
keywords: [file name from path, remove path, strip extension, remove file extension, filename without folder]
usage: basename NAME [SUFFIX]
options:
  - flags: ["-s", "--suffix"]
    arg: SUFFIX
    text: Also remove this ending, such as .csv. Several paths can be given.
  - flags: ["-a", "--multiple"]
    text: Take every argument as a path, instead of the second one as an ending to remove.
  - flags: ["-z", "--zero"]
    text: End each name with a null character instead of a new line.
related: [commands/dirname, commands/realpath, syntax/string-operations, commands/rename]
exercises: [parts-of-a-path, rename-them-all]
setup: |
  mkdir -p export
  printf 'a\n' | tee export/orders.csv export/returns.csv > /dev/null
---

## Get the file name from a path

```run
basename /var/log/shop/app.log
```

```output
app.log
```

`basename` only works on the text. The file doesn't have to exist.

## Without the ending

Give the ending as a second argument, including the dot:

```run
basename /srv/export/orders.csv .csv
```

```output
orders
```

For several paths at once, use `-s` for the ending, or `-a` when there is none to remove:

```run
basename -s .csv export/*.csv
basename -a export/*.csv
```

```output
orders
returns
orders.csv
returns.csv
```

## In a script

Save the result in a variable. Quote the path, so that names with spaces stay whole:

```run
for file in export/*.csv; do
  name=$(basename "$file" .csv)
  echo "$file -> $name.txt"
done
```

```output
export/orders.csv -> orders.txt
export/returns.csv -> returns.txt
```

Bash can do the same by itself. That is faster in a loop over thousands of files, because no program has
to be started:

```run
path=export/orders.csv
file=${path##*/}
echo "$file"
echo "${file%.csv}"
```

```output
orders.csv
orders
```

`${path##*/}` removes everything up to the last slash, `${file%.csv}` removes `.csv` at the end.

The two differ at the edges: for `export/`, `basename` prints `export`, while `${path##*/}` gives an empty text.

## Usual mistakes

- **`extra operand`.** Three or more names were given without `-a` or `-s`. With exactly two, the second is
  taken as an ending, so `basename *.csv` prints only one name.
- **Any ending.** `basename` removes only the ending you name; `basename photo.jpg '.*'` prints
  `photo.jpg`. To remove whatever comes after the last dot, use `${file%.*}`.
- **Missing quotes.** If `path` contains `may report.csv`, `basename $path` prints only `may`: the second word is
  taken as an ending. Write `basename "$path"`.
