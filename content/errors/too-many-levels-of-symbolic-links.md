---
title: "Too many levels of symbolic links"
description: A symbolic link leads back to itself, directly or through other links. Find it with ls -l and point it to the right place.
category: Files and permissions
keywords: [ELOOP, "Symbolic link loop", "symlink loop", "link points to itself", "circular symlink", "failed (40: Too many levels of symbolic links)", "File system loop detected", "recursive directory loop", "too many symbolic links"]
related: [commands/ln, commands/realpath, commands/ls, commands/find, errors/no-such-file-or-directory]
exercises: [the-broken-link, a-shortcut]
setup: |
  mkdir -p shop/releases/v41 shop/releases/v42 bin
  printf 'version 41\n' > shop/releases/v41/index.html
  printf 'version 42\n' > shop/releases/v42/index.html
  ln -s current shop/current
  ln -s tools.sh bin/tools
  ln -s tools bin/tools.sh
---

## What it means

A symbolic link contains a path, and Linux goes on there. If that is a link too, it follows that one, up to 40 times. Then
it gives up, because the links go round in a circle:

```run
cat shop/current/index.html
```

```output
cat: shop/current/index.html: Symbolic link loop
```

This machine says `Symbolic link loop`, most others `Too many levels of symbolic links`. Hardly anybody has a chain
of 40 links. It's always a circle, and often a very small one.

## Find the link

The message names the whole path, but any part of it can be the link. `ls -l` shows where a link points, after the arrow:

```run
ls -l shop
```

```output
total 0
lrwxrwxrwx 1 learner learner  7 … current -> current
drwxr-xr-x 4 learner learner … releases
```

`current` points to `current`, so to itself.

On a long path, `namei` goes through it step by step. The first link that comes twice is the one:

```run
namei shop/current/index.html 2> /dev/null | head -n 4
```

```output
f: shop/current/index.html
 d shop
 l current -> current
   l current -> current
```

And this lists all links in a folder that lead nowhere, whether in a circle or to something that doesn't exist:

```run
find . -xtype l | sort
```

```output
./bin/tools
./bin/tools.sh
./shop/current
```

## Point it to the right place

First what should be reached, then the name of the link. `-f` replaces the old link, `-n` doesn't follow it:

```run
ln -sfn releases/v42 shop/current
cat shop/current/index.html
```

```output
version 42
```

A circle of two links needs a decision: which of the two should be a real file? If it was overwritten, only a backup has
its contents:

```run
ls -l bin | grep -o 'tools.*'
```

```output
tools -> tools.sh
tools.sh -> tools
```

Remove both with `rm`, which deletes only the links, and put the file back.

## How does it happen?

- **A relative path is seen from the link**, not from your folder. `ln -s current shop/current` was meant to use
  `current` in this folder, but creates a link in `shop` that points to its neighbour of the same name: itself. Use `-r`,
  or an absolute path.
- **The same name twice.** `ln -s config config` works if `config` doesn't exist yet. `ln` doesn't check where it leads.
- **A script that runs twice.** `ln -s /srv/shop/v42 current` creates the link the first time. The second time, `current`
  leads to a folder, so `ln` puts a link inside it: `v42/v42`, which points to its own folder. `ln -sfn` gives the same
  result every time.
- **A folder was moved, and links were put in both places.** `/srv/shop` points to `/data/shop`, and that one back.

## A link to a folder above

Such a link isn't broken, but everything that follows links could go round forever:

```run
ln -s .. shop/releases/all
find -L shop > /dev/null
```

```output
find: File system loop detected; ‘shop/releases/all’ is part of the same file system loop as ‘shop’.
```

`find -L`, `grep -R` and `cp -rL` notice this, skip it and say so. Without following links, there is no problem: use
`find` without `-L`, and `grep -r` with a small `r`. `rsync -L` goes round until the limit of 40 is reached, and copies the
same files many times. Remove the link, or leave it out with `--exclude`.

## In a script

`[ -e PATH ]` is false for such a link, as if nothing were there. `[ -L PATH ]` is true for every link:

```run
file=bin/tools
if [ -L "$file" ] && [ ! -e "$file" ]; then
  echo "$file is a link that leads nowhere: $(readlink "$file")"
fi
```

```output
bin/tools is a link that leads nowhere: tools.sh
```

## Usual mistakes

- **`readlink -f` to look at the link.** In a circle it prints nothing at all. `readlink` without an option shows what is in
  the link.
- **`rm -r shop/current/`** to remove a link. With the slash at the end, `rm` goes through the link and deletes
  everything in the folder behind it. Then it says `Not a directory`, and the link is still there. Write
  `rm shop/current`, without `-r` and without the slash: that can only remove the link.
