---
title: "File exists"
description: "The name is already taken, by a file, a folder or a link. mkdir and ln refuse to replace it."
category: Files and permissions
keywords: ["mkdir: cannot create directory: File exists", "ln: failed to create symbolic link: File exists", "cannot overwrite existing file", EEXIST, noclobber, "folder already exists", "ln: Already exists"]
related: [commands/mkdir, commands/ln, commands/rm, syntax/redirect-output]
exercises: [make-room, safe-to-repeat, a-shortcut]
setup: |
  mkdir -p reports releases/v1 releases/v2
  printf 'March: 41 orders\n' > reports/march.txt
  printf 'to do\n' > archive
  ln -s releases/v1 current
---

## What it means

```run
mkdir reports
```

```output
mkdir: cannot create directory ‘reports’: File exists
```

In [Ubuntu 26.04](/guides/ubuntu-26-04/) it's shorter: `mkdir: reports: File exists`, and `ln` says `Already exists`.

There is already something called `reports` in this place. "File" includes folders and links. Nothing
was changed, and what's inside is safe.

## See what is there

```run
ls -ld reports archive current
```

```output
-rw-r--r-- … archive
lrwxrwxrwx … current -> releases/v1
drwxr-xr-x … reports
```

The first letter tells the kind: `d` is a folder, `-` a file, `l` a link.

## It's the folder you wanted

Then there's nothing to do. In a script, `mkdir -p` creates the folder if it's missing and is content if
it's already there:

```run
mkdir -p reports && echo "ready"
```

```output
ready
```

## A file has the name

Here even `-p` can't help, because a file and a folder can't share a name:

```run
mkdir -p archive
```

```output
mkdir: cannot create directory ‘archive’: File exists
```

This often comes from an earlier `cp notes.txt archive`: when there is no such folder, `cp` creates a
file of that name. Rename the file, then create the folder:

```run
mv archive archive.txt
mkdir archive
mv archive.txt archive/notes.txt
```

## A link

`ln -s` doesn't replace anything either:

```run
ln -s reports/march.txt archive.txt
ln -s reports/march.txt archive.txt
```

```output
ln: failed to create symbolic link 'archive.txt': File exists
```

`-f` replaces the old link. Take care, it also replaces an ordinary file. If the link leads to a folder,
add `-n`, otherwise the new link ends up inside that folder:

```run
ln -sfn releases/v2 current
readlink current
```

```output
releases/v2
```

## Bash refuses to overwrite

```run
set -o noclobber
echo 'new' > reports/march.txt
```

```output
-bash: reports/march.txt: cannot overwrite existing file
```

Somebody switched on this protection, usually in `~/.bashrc`. (In zsh, the message is
`file exists: reports/march.txt`.) `>|` overwrites this one time, and `set +o noclobber` switches it off:

```run
echo 'March: 42 orders' >| reports/march.txt
set +o noclobber
cat reports/march.txt
```

```output
March: 42 orders
```

## In scripts

The message can be useful. Only one of two scripts that run `mkdir lock` at the same time succeeds, so
the other one knows that it has to wait. For a temporary file or folder, `mktemp` or `mktemp -d` finds a
name that isn't taken yet.

## Usual mistakes

- **Deleting first.** `rm -rf reports; mkdir reports` gets rid of the message, and of everything in the
  folder.
- **Hiding it with `2> /dev/null`.** That also hides `Permission denied`. `mkdir -p` is the right way.
