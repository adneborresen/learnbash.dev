---
title: How do I move files up one folder?
description: Move everything from a folder into the one above it, hidden files too, without overwriting, or gather files from many subfolders.
category: Files and folders
keywords: [move files to parent directory, move contents of folder up, mv parent folder, remove extra folder level, flatten directory, move from subfolders into one, mv hidden files, merge folders]
related: [commands/mv, commands/find, syntax/shopt, howto/rename-many-files, commands/rsync]
exercises: [flatten-the-folders, rename-and-clean]
setup: |
  mkdir -p site/shop-main/css site/shop-main/photos site/css
  printf 'new\n' | tee site/shop-main/index.html site/shop-main/.htaccess site/shop-main/css/main.css > /dev/null
  printf 'new\n' > site/shop-main/photos/lamp.jpg
  printf 'old\n' | tee site/index.html site/css/print.css > /dev/null
  mkdir -p album/market/hall album/fair
  printf '1\n' > album/market/1.jpg
  printf '2\n' > album/market/hall/2.jpg
  printf '3\n' > album/fair/1.jpg
---

```sh
shopt -s dotglob
mv -n shop-main/* .
shopt -u dotglob
rmdir shop-main
```

This moves what is in `shop-main` into the folder you're in, the dot. `*` normally leaves out hidden files such as
`.htaccess`; `dotglob` includes them. `-n` never replaces a file that exists already. `rmdir` only deletes an empty
folder, so it tells you whether something was left behind:

```run
cd ~/site
shopt -s dotglob
mv -n shop-main/* .
shopt -u dotglob
rmdir shop-main
```

```output
rmdir: failed to remove 'shop-main': Directory not empty
```

Two names existed here before, and `mv -n` skipped them. This version doesn't say so; the one in Ubuntu 24.04 prints
`mv: not replacing './css'`. Look what is still there:

```run
ls -A shop-main .
```

```output
.:
.htaccess  css  index.html  photos  shop-main

shop-main:
css  index.html
```

If you're inside the folder already, the one above is called `..`: `mv -n * ..`, with `dotglob` as before.

## Names that exist already

For a file, decide which one you want. With `--backup=numbered`, the old one stays under another name:

```run
mv --backup=numbered shop-main/index.html .
ls index*
```

```output
index.html  index.html.~1~
```

`mv` can't merge two folders with the same name. It says `Directory not empty`, or skips them with `-n`. `rsync` puts them
together, and `--ignore-existing` leaves alone the files that you have already:

```run
rsync -a --ignore-existing --remove-source-files shop-main/ ./
find shop-main -type d -empty -delete
ls css
```

```output
main.css  print.css
```

`rsync` deletes only the files that it has moved. The empty folders are left for the second line. If `shop-main` still
exists after that, it holds the files that were in both places.

## From many subfolders into one

`find` collects the files from all folders below. `-mindepth 2` leaves out those that are in `album` already:

```run
cd ~
find album -mindepth 2 -type f -name '*.jpg' -exec mv -n -t album {} +
find album -type d -empty -delete
find album -type f | sort
```

```output
album/1.jpg
album/2.jpg
album/…/1.jpg
```

There were two photos called `1.jpg`. The second one is still in its folder. To avoid that, put the folder into the
name:

```sh
for f in album/*/*.jpg; do
  name=${f#album/}
  mv -n -- "$f" "album/${name//\//-}"
done
```

`album/market/1.jpg` becomes `album/market-1.jpg`. Put `echo` in front of `mv` to see the names first. This takes only the
folders directly in `album`. For all levels, type `shopt -s globstar` before, and `album/*/**/*.jpg` in the loop.

## Usual mistakes

- **Without `-n`**, `mv` replaces files with the same name and says nothing. The old contents are gone.
- **`mv shop-main/.* .`** for the hidden files tries to move `.` and `..` too in Bash before 5.2, and complains. Use
  `dotglob`.
- **`cannot overwrite './shop-main': Directory not empty`**: a folder inside has the same name, `shop-main/shop-main`.
  Rename the outer one first: `mv shop-main old`.
- **A program that was unpacked** needs no moving: `tar --strip-components=1 -xf shop.tar.gz` leaves out the top folder.
