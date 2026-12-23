---
title: File names with spaces and other surprises
description: Handle files whose names contain spaces, quotes, leading dashes or even line breaks, at the prompt, in loops and with find.
category: Understand the shell
keywords: [space in filename, special characters in file names, no such file or directory with spaces, find xargs spaces, filename starts with dash, ifs, files with spaces]
related: [guides/quoting, guides/safe-loops-over-files, commands/xargs, commands/find, syntax/word-splitting]
exercises: [names-with-spaces, awkward-names, names-that-bite, a-careful-loop, skipped-files, spaces-to-dashes]
setup: |
  mkdir -p photos
  touch photos/'desk lamp.jpg' photos/'pen tray (blue).jpg' photos/bookend.jpg
  printf 'x' > photos/'desk lamp.jpg'
  mkdir -p inbox
  touch inbox/-r inbox/letter.txt
---

A file name on Linux may contain nearly any character, also a space. Bash uses spaces to separate
words. Those two facts meet as soon as somebody sends you `Invoice March (final).pdf`.

```run
ls photos/desk lamp.jpg
```

```output
ls: cannot access 'photos/desk': No such file or directory
ls: cannot access 'lamp.jpg': No such file or directory
```

`ls` was asked for two files. Three ways to say it's one:

```run
ls "photos/desk lamp.jpg"
ls 'photos/desk lamp.jpg'
ls photos/desk\ lamp.jpg
```

```output
'photos/desk lamp.jpg'
'photos/desk lamp.jpg'
'photos/desk lamp.jpg'
```

You rarely have to type any of them: write `ls photos/des` and press Tab. Bash completes the name
and adds what's needed.

The quotes in the output aren't part of the name. `ls` shows them on the screen so that you can copy
the name back into a command. In a pipe or a file they don't appear.

## In variables

Quote every variable that contains a name. No exceptions, also not for names that you think are
harmless.

```run
file="photos/desk lamp.jpg"
wc -c $file
wc -c "$file"
```

```output
wc: photos/desk: No such file or directory
wc: lamp.jpg: No such file or directory
0 total
1 photos/desk lamp.jpg
```

With `wc` that's a nuisance. With `rm` it deletes other files: `rm $file` removes `photos/desk` and
`lamp.jpg`, if they exist.

## In loops

Let Bash make the list with a wildcard. Each match stays one word:

```run
for f in photos/*.jpg; do
  echo "[$f]"
done
```

```output
[photos/bookend.jpg]
[photos/desk lamp.jpg]
[photos/pen tray (blue).jpg]
```

Never make the list from the output of `ls` or `find`. That output is text, and Bash cuts text at
spaces:

```run
for f in $(ls photos); do echo "[$f]"; done
```

```output
[bookend.jpg]
[desk]
[lamp.jpg]
[pen]
[tray]
[(blue).jpg]
```

Quoting `"$(ls photos)"` doesn't help: then it's one single word with all names in it.

## With find

`find` can start the command itself, and passes each name whole:

```run
find photos -name '*.jpg' -exec wc -c {} +
```

```output
0 photos/bookend.jpg
0 photos/pen tray (blue).jpg
1 photos/desk lamp.jpg
1 total
```

`xargs` splits its input at spaces, like Bash. Give it names that end in a zero byte, which no
name can contain. `find -print0` writes them that way and `xargs -0` reads them:

```run
find photos -name '*lamp*' | xargs ls
find photos -name '*lamp*' -print0 | xargs -0 ls
```

```output
ls: cannot access 'photos/desk': No such file or directory
ls: cannot access 'lamp.jpg': No such file or directory
'photos/desk lamp.jpg'
```

Many tools understand these zero bytes: `grep -Z` with `-l`, `sort -z`, `mapfile -d ''`,
`tar --null -T -`. The guide to [loops over files](/guides/safe-loops-over-files/) has the loop for
this.

## Names that start with a dash

To a command, `-r` looks like an option, even when it comes from a `*`. In the folder `inbox`
there's a file called `-r`:

```run
cd inbox
ls -A
wc -c *
```

```output
-r  letter.txt
wc: invalid option -- 'r'
Try 'wc --help' for more information.
```

With `rm *` there's no error at all: the file name `-r` makes `rm` delete folders too. Put a path in
front, or end the options with `--`:

```run
wc -c ./*
wc -c -- *
cd ..
```

```output
0 ./-r
0 ./letter.txt
0 total
0 -r
0 letter.txt
0 total
```

`./*` works with every command. `--` works with nearly all of them, but not with `echo`, for
example. In scripts, make one of them a habit.

## Remove a file with a name you can't type

Look at the exact name first. `ls -Q` puts it in quotes, `ls -b` shows odd characters as codes:

```run
touch $'photos/new\nline.jpg'
ls -b photos/new*
```

```output
photos/new\nline.jpg
```

Then match it with a wildcard and let `rm` ask:

```sh
rm -i photos/new*
```

If no wildcard fits that file alone, go by its number, which `ls -i` shows. Look first, then delete:

```sh
ls -i photos
find photos -maxdepth 1 -inum 4711
find photos -maxdepth 1 -inum 4711 -delete
```

## Get rid of the spaces

When the names are yours, change them. Print first what would happen:

```run
for f in photos/*\ *.jpg; do
  echo mv -n -- "$f" "${f// /-}"
done
```

```output
mv -n -- photos/desk lamp.jpg photos/desk-lamp.jpg
mv -n -- photos/pen tray (blue).jpg photos/pen-tray-(blue).jpg
```

`echo` doesn't show the quotes, but `mv` will get exactly two names. If it looks right, run it again
without `echo`. `-n` never overwrites a file that exists.

## Good names for new files

Letters, digits, `-`, `_` and `.` never cause trouble. Begin with a letter or a digit. Write dates
as `2026-03-01`, so that they sort in the right order, and numbers with leading zeros: `page-07`.

But scripts should expect the other kind anyway. Somebody will send you one.
