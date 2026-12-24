---
title: "Argument list too long"
description: A * matched so many files that their names don't fit on one command line. Let find or xargs hand them over in portions.
category: Running commands
keywords: ["bash: /bin/rm: Argument list too long", "/usr/bin/rm: argument list too long", "zsh: argument list too long", "too many files", E2BIG, ARG_MAX, "delete thousands of files"]
related: [commands/find, commands/xargs, syntax/glob, syntax/for-loop]
exercises: [clear-out-the-old, do-it-to-each, hand-over-the-names]
setup: |
  mkdir -p uploads
  cd uploads
  seq -f 'basket-of-a-customer-who-never-finished-the-order-2026-03-01-%05g.tmp' 3500 | xargs touch
  touch logo.png
---

## What it means

The shell replaces `*.tmp` by the names of all matching files before it starts the program. Linux limits
how much text a program can be started with, and here the names take more than that. The program never
ran, so nothing was deleted, copied or changed.

The limit is normally about 2 MB, which is tens of thousands of names. To reach it with 3,500 files,
this example lowers it first:

```run
ulimit -S -s 1024
rm uploads/*.tmp
```

```output
-bash: /bin/rm: Argument list too long
```

The path is that of the program, so on your machine it may be `/usr/bin/rm`. A Mac says
`zsh: argument list too long: rm`. The files are all still there:

```run
ls uploads | wc -l
```

```output
3501
```

## Delete them with find

`find` looks for the files itself, so the shell doesn't have to pass their names. Quote the pattern, or
the shell expands it after all. Look first at what it finds:

```run
find uploads -name '*.tmp' | head -n 2 | cut -c 1-60
find uploads -name '*.tmp' | wc -l
```

```output
uploads/basket-…
uploads/basket-…
3500
```

If that's right, run the same command with `-delete` at the end:

```run
find uploads -name '*.tmp' -delete
ls uploads
```

```output
logo.png
```

`find` also searches the folders inside `uploads`. Add `-maxdepth 1` before `-name` to stay in this one.

## Any other command

`-exec COMMAND {} +` starts the command as often as needed, each time with as many names as fit:

```sh
find uploads -name '*.tmp' -exec gzip {} +
find uploads -name '*.jpg' -exec cp -t /srv/photos {} +
```

`cp -t FOLDER` and `mv -t FOLDER` take the destination first, so the names can come last.

To search in all files of a folder, no `*` is needed: `grep -r PATTERN uploads`.

## Or stay in the shell

Only programs have this limit. Loops and built-in commands such as `echo` and `printf` don't, because
the shell doesn't start anything for them:

```sh
for file in uploads/*.tmp; do
  gzip "$file"
done
```

This starts `gzip` once per file, which is slow for thousands of files. `xargs` starts a program only a
few times, with many names each. `\0` keeps names with spaces in one piece:

```sh
printf '%s\0' uploads/*.tmp | xargs -0 rm --
```

## When there's only one argument

A single argument can't be longer than 128 KB, whatever the total. This happens when a whole file
becomes an argument:

```run
seq 30000 > numbers.txt
/bin/echo "$(cat numbers.txt)" | wc -l
```

```output
-bash: /bin/echo: Argument list too long
0
```

Let the program read the file itself: `curl -d @order.json` instead of `curl -d "$(cat order.json)"`, or
connect the two with a pipe or `<`.

## Usual mistakes

- **Raising the limit.** `ulimit -s` changes it for one shell, and the next bigger folder breaks it
  again. Passing the names in portions always works.
- **`find uploads -name *.tmp`** without quotes. If the current folder has several such files, the shell
  puts their names there and `find` complains about them. If it has one, `find` looks for only that name.
- **`find uploads -delete -name '*.tmp'`** deletes everything: `find` works from left to right, so the
  name comes too late. Put `-delete` last.

Exported variables count towards the same limit. If even `ls` without arguments fails with this message,
one of them has become very long. `export -p` lists them; `unset NAME` removes one.
