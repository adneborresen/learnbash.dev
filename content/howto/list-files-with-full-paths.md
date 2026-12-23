---
title: How do I list files with their full paths?
description: Show files with the complete path, beginning with /, for one file, one folder or everything below it, and turn a list of names into paths.
category: Files and folders
keywords: [absolute path, ls full path, ls with path, list absolute paths, copy path of a file, print full file name, find absolute path, readlink -f]
related: [commands/realpath, commands/find, commands/ls, howto/last-part-of-a-path, commands/pwd]
exercises: [back-on-track, the-right-kind]
setup: |
  mkdir -p shop/photos
  touch shop/index.html 'shop/price list.csv' shop/photos/lamp.jpg shop/.htaccess
  printf 'index.html\nphotos/lamp.jpg\n' > shop/changed.txt
---

```sh
ls -d "$PWD"/*            # what is in this folder
find "$PWD" -type f       # all files, also in the folders below
realpath index.html       # one file
```

`$PWD` is the full path of the folder you're in. The shell puts it in front of every name before `ls` starts. `find`
begins each line with the starting folder as you wrote it, so a full path there gives full paths everywhere. `realpath`
works out the path of a single file. To paste it somewhere, see
[copying to the clipboard](/howto/copy-to-the-clipboard/).

```run
cd shop
ls -1d "$PWD"/*
```

```output
/home/learner/shop/changed.txt
/home/learner/shop/index.html
/home/learner/shop/photos
'/home/learner/shop/price list.csv'
```

`-d` shows the folder `photos` as a name. Without it, `ls` would list what is in it. `-1` writes one name per line. The
quotes belong to `ls`, which adds them on the screen when a name has a space. `printf` doesn't:

```run
printf '%s\n' "$PWD"/*.csv
```

```output
/home/learner/shop/price list.csv
```

## With all folders below

```run
find "$PWD" -type f | sort
```

```output
/home/learner/shop/.htaccess
/home/learner/shop/changed.txt
/home/learner/shop/index.html
/home/learner/shop/photos/lamp.jpg
/home/learner/shop/price list.csv
```

`find` also shows hidden files, whose names begin with a dot; `*` leaves them out. For this folder only, but with hidden
files, add `-maxdepth 1` after `"$PWD"`.

## Another folder

Write its path beginning with `/` or `~`. If you only have a path like `..` or `../shop`, let `realpath` work it out:

```run
cd photos
find ~/shop -name '*.jpg'
find "$(realpath ..)" -name '*.csv'
cd ..
```

```output
/home/learner/shop/photos/lamp.jpg
/home/learner/shop/price list.csv
```

## A list of names that you have already

`realpath` takes as many names as you give it. `xargs -d '\n'` hands over the lines of a file, spaces included:

```run
xargs -d '\n' realpath < changed.txt
```

```output
/home/learner/shop/index.html
/home/learner/shop/photos/lamp.jpg
```

## The other way round: without the folder

`%P` is the path below the starting folder, and `%f` only the name:

```run
find ~/shop -name '*.jpg' -printf '%P\n'
find ~/shop -name '*.jpg' -printf '%f\n'
```

```output
photos/lamp.jpg
lamp.jpg
```

## Usual mistakes

- **`ls "$PWD"`** prints the names alone. The `/*` is what makes the shell write out the paths.
- **`ls -R`** never shows full paths. Use `find`.
- **`realpath $(ls)`** falls apart at the spaces in names. Write `realpath -- *`.
- **The path isn't the one you expected.** If a folder on the way is a link, `realpath` shows the real place, and `$PWD`
  the way you came.
- **`realpath` prints a path for a file that doesn't exist.** It only calculates. With `-e`, it fails instead.
