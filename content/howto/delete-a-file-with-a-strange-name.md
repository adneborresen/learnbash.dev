---
title: How do I delete a file with a strange name?
description: "Delete files whose names begin with a dash or contain spaces, stars, line breaks or invisible characters, without hitting others."
category: Files and folders
keywords: [file name starts with dash, remove file with special characters, "rm: invalid option", file with spaces, delete by inode, weird filename, file named -rf]
related: [guides/filenames-with-spaces, commands/rm, syntax/quoting, commands/find]
exercises: [names-that-bite, names-with-spaces]
setup: |
  mkdir -p inbox
  cd inbox
  printf 'keep\n' > report.txt
  touch -- '-draft.txt' '*' 'price list (old).csv' '~'
  touch "$(printf 'new\nline.txt')" "$(printf 'notes \t.txt')"
  cd ..
---

```sh
rm ./-draft.txt
rm './price list (old).csv'
```

Write `./` in front, so that a dash at the beginning isn't taken for an option, and put the name into single quotes, so
that the shell leaves every character alone.

```run
cd inbox
rm -draft.txt
rm ./-draft.txt
```

```output
rm: invalid option -- 'a'
Try 'rm ./-draft.txt' to remove the file '-draft.txt'.
Try 'rm --help' for more information.
```

You don't have to type the name: write `rm ./` and the first letters, and press Tab. Bash completes it with everything
that's needed.

## What is the name exactly?

`ls -b` shows spaces with a backslash, and characters such as a line break or a tab as codes, here `\n` and `\t`:

```run
ls -b1
```

```output
*
new\nline.txt
notes\ \t.txt
price\ list\ (old).csv
report.txt
~
```

`$'…'` understands the same codes. So write the name like that:

```run
rm $'./new\nline.txt' $'./notes \t.txt'
ls -b1
```

```output
*
price\ list\ (old).csv
report.txt
~
```

Some characters look like an ordinary space or like nothing even then, for example a space copied from a web page.
`ls | cat -A` gives them away with signs like `M-BM-`. In a pattern, `?` stands for any one character:
`rm -i ./price?list.csv`.

## A file called * or ~

Without quotes, `rm *` deletes all files here, and `rm -r ~` your home folder. Look at the command with `echo` first:

```run
echo rm './*' './~'
rm './*' './~'
ls -b1
```

```output
rm ./* ./~
price\ list\ (old).csv
report.txt
```

## Nothing works: by number

Every file has a number, its inode. `ls -i` shows it, and `find` can look for it. First see that it finds the right
file:

```sh
ls -ib
find . -maxdepth 1 -inum 4711
find . -maxdepth 1 -inum 4711 -delete
```

This helps with names that contain broken characters, for example from an old Windows archive.

## Usual mistakes

- **`rm *` in a folder with a file called `-rf`** takes that name for options, and deletes the folders too. `rm ./*`
  doesn't.
- **A pattern matches more than you think.** `rm -i ./price*` asks before each file, and `y` deletes it.
- **`rm "-draft.txt"`** doesn't help. The quotes are gone before `rm` sees the name. The dash needs `./` or `--`:
  `rm -- -draft.txt`.
- **Quotes in the output of `ls`** aren't part of the name. `ls` adds them on the screen to show where it begins and
  ends.
- **`Permission denied`** has nothing to do with the name. You need write permission for the folder.
