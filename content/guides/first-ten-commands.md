---
title: The first ten commands
description: "Ten commands are enough to look around, read files and tidy up: a short tour you can type along with."
category: Start here
keywords: [basic linux commands, bash for beginners, essential commands, getting started, most used commands, linux commands for beginners, learn linux command line]
related: [guides/get-help, guides/keyboard-shortcuts, guides/cheat-sheet, guides/linux-folders, guides/glossary, guides/your-first-script]
exercises: [look-around, find-your-desk, make-a-backup, rename-and-clean]
setup: |
  mkdir -p shop/orders shop/photos
  printf 'Order 1041\nDesk lamp, 2 pieces\nTo: Ada Lind, Harbour Street 4\n' > shop/orders/1041.txt
  printf 'Order 1042\nBookend, 1 piece\nTo: Noor Khan, Mill Lane 12\n' > shop/orders/1042.txt
  printf 'Opening hours\nMon-Fri 9 to 17\n' > shop/notice.txt
  printf 'old draft\n' > shop/draft.txt
---

A command line is a conversation: you type a line and press Enter, the computer does it and shows
the prompt again. This tour uses a small folder called `shop`. Press Run, or type the lines
yourself.

## 1. Where am I? `pwd`

The shell is always in one folder, the *current folder*. `pwd` prints which one:

```run
pwd
```

```output
/home/learner
```

This is your *home folder*, where your own files are. The slashes separate folders: `learner` is
inside `home`, and `home` is at the top of the whole system.

## 2. What is here? `ls`

```run
ls
ls shop
```

```output
shop
draft.txt  notice.txt  orders  photos
```

Without a name, `ls` lists the current folder. With a name, it lists that one.

Most commands take *options* that change what they do. They start with a dash. `-l` shows a long
list, with sizes and dates, and `-F` marks folders with a slash:

```run
ls -F shop
```

```output
draft.txt  notice.txt  orders/  photos/
```

## 3. Go somewhere: `cd`

```run
cd shop/orders
pwd
ls
```

```output
/home/learner/shop/orders
1041.txt  1042.txt
```

`cd ..` goes one folder up, `cd` alone goes home, and `cd -` goes back to where you were before.

```run
cd ..
pwd
```

```output
/home/learner/shop
```

Type the first letters of a name and press Tab: Bash completes it. It saves typing and it can't
misspell.

## 4. Read a file: `cat`

```run
cat orders/1041.txt
```

```output
Order 1041
Desk lamp, 2 pieces
To: Ada Lind, Harbour Street 4
```

The name can include the way to the file, as here. That way is called a *path*. This one starts from
the current folder. A path that starts with `/` starts from the top.

## 5. Read a long file: `less`

`cat` prints everything at once, which is no use for a thousand lines. `less` shows one screen at a
time:

```sh
less notice.txt
```

Move with the arrow keys and the space bar, search with `/` and a word, and leave with `q`.

## 6. Make a folder: `mkdir`

```run
mkdir archive
ls
```

```output
archive  draft.txt  notice.txt  orders  photos
```

It worked, so `mkdir` said nothing. That's how most commands behave: they speak when they have a
result or a problem.

## 7. Copy: `cp`

First what, then where to:

```run
cp notice.txt archive
ls archive
```

```output
notice.txt
```

If the second name is a folder that exists, the copy goes into it. Otherwise the copy gets that
name: `cp notice.txt notice-old.txt`. For a folder with everything in it, use `cp -r`.

## 8. Move or rename: `mv`

There's no separate command for renaming. Moving a file to a new name in the same folder is the same
thing:

```run
mv notice.txt opening-hours.txt
mv opening-hours.txt archive
ls archive
```

```output
notice.txt  opening-hours.txt
```

`cp` and `mv` replace a file that already has the new name, without asking. With `-i` they ask
first.

## 9. Delete: `rm`

There's no waste bin on the command line: what `rm` deletes is gone. Look first, then delete:

```run
ls draft.txt
rm draft.txt
ls
```

```output
draft.txt
archive  orders  photos
```

`rm -r` deletes a folder with everything in it. `rmdir` deletes a folder only if it's empty, so it's
the safer one to try first:

```run
rmdir orders
rmdir photos
```

```output
rmdir: failed to remove 'orders': Directory not empty
```

`orders` is still there. `photos` was empty and is gone.

## 10. How does it work again? `man`

Nobody knows all options. `man cp` opens the manual page of `cp` (leave it with `q`), and most
commands print a summary themselves:

```run
rmdir --help | head -n 2
```

```output
Usage: rmdir [OPTION]... DIRECTORY...
Remove the DIRECTORY(ies), if they are empty.
```

[How to get help](/guides/get-help/) explains how to read these texts.

## When something goes wrong

- **`command not found`**: a typo, in most cases. Commands are in lower case and need a space after
  them: `cd ..` rather than `cd..`. See [command not found](/errors/command-not-found/).
- **`No such file or directory`**: the name is wrong, or you're in another folder. `pwd` and `ls`
  tell you.
- **Capital letters count.** `Notice.txt` and `notice.txt` are two different files.
- **A name with spaces needs quotes:** `cat "opening hours.txt"`. See [file names with
  spaces](/guides/filenames-with-spaces/).
- **The prompt doesn't come back.** The command is waiting for something. Ctrl+C stops it.

## What to learn next

| To | Learn |
|---|---|
| write a file | [nano](/commands/nano/), an editor inside the terminal |
| find text in files | [grep](/commands/grep/) |
| find files | [find](/commands/find/) |
| save what a command prints | [`>`](/syntax/redirect-output/) |
| give one command's result to the next | [the pipe](/syntax/pipe/) |
| put several commands into a file | [your first script](/guides/your-first-script/) |
| read what others have written | [what the symbols mean](/guides/symbols/) |

The [course](/) teaches these one at a time, with an exercise for each.
