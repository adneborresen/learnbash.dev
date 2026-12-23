---
title: How do I get a file name without its extension?
description: Remove the ending of a file name in Bash, get the ending itself, or replace it with another one.
category: Text and variables
keywords: [strip extension, remove file extension, filename without extension, get file extension, change file extension, basename without suffix, .tar.gz]
related: [syntax/string-operations, commands/basename, howto/last-part-of-a-path, howto/rename-many-files, commands/dirname, howto/convert-pictures]
exercises: [rename-them-all, count-by-extension, parts-of-a-path]
---

```sh
name=${path##*/}     # without the folders
name=${name%.*}      # without the ending
```

`%.*` removes the last dot and everything after it. A name without a dot stays as it is:

```run
for path in reports/may.csv /srv/backup.tar.gz README; do
  name=${path##*/}
  echo "$path -> ${name%.*}"
done
```

```output
reports/may.csv -> may
/srv/backup.tar.gz -> backup.tar
README -> README
```

Take away the folders first, as here. Otherwise a dot in the name of a folder can be the last one, and
`/etc/cron.d/backup` becomes `/etc/cron`.

## You know the ending

Then name it. This is the safest form, because nothing else can be cut off:

```run
file=backup.tar.gz
echo "${file%.tar.gz}"
echo "${file%.csv}"
```

```output
backup
backup.tar.gz
```

`${file%%.*}` would also give `backup`, but it cuts at the *first* dot: `report-1.2.csv` becomes `report-1`.

## Another ending

```run
path=reports/may.csv
echo "${path%.csv}.pdf"
```

```output
reports/may.pdf
```

To do this with all files in a folder, see [renaming many files](/howto/rename-many-files/).

## The ending itself

`##*.` removes everything up to the last dot. If there's no dot, nothing is removed, and you'd get the whole name.
So ask first:

```run
for name in photo.JPG README; do
  if [[ $name == *.* ]]; then ext=${name##*.}; else ext=""; fi
  echo "$name: [${ext,,}]"
done
```

```output
photo.JPG: [jpg]
README: []
```

`${ext,,}` is the ending in small letters, which makes it easier to compare. It needs Bash 4.

## Usual mistakes

- **Hidden files.** In `.bashrc` the only dot is the first character, so `${name%.*}` is empty, and the ending would be
  `bashrc`. If such names can come up, ask for them first: `[[ $name == .* ]]`.
- **`${name%*.}`** with the star on the wrong side only removes a dot at the very end. For the end of a text, the
  dot comes first: `%.*`.
- **Expecting the variable to change.** `${name%.*}` only gives the shorter text. Store it with `name=${name%.*}`.
