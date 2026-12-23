---
id: look-before-you-unpack
title: Look before you unpack
module: storage
concept: "Listing and unpacking an archive"
introduces: ["tar -x"]
reuses: ["tar -c", "mkdir", "ls", "cd"]
check: state
---

## Story

The shop has a stand at the spring fair. The organisers have sent everything about it in one archive,
`~/downloads/fair-pack.tar.gz`. Baraka got the same archive this morning and unpacked it right away.
Now his own list of prices is gone, and he has been picking up files from all over his home folder
since ten o'clock.

## Goal

First look at what is in the archive, without unpacking it. Then unpack it into a new folder,
`~/fair/pack`:

- Everything from the archive is directly in `~/fair/pack`, in the same folders as in the archive.
- Your own files in the home folder and in `~/fair` stay as they are.
- Nothing from the archive lies around anywhere else.

## Hint 1

There are two things to find out from the list. Do all the names begin with the same folder, or are
they loose? And do you have files with the same names yourself? The answer decides where it is safe to
unpack.

## Hint 2

`tar` uses the same letters as for packing, with a different first one: `-t` lists the names in an archive,
`-x` extracts them. It puts them into the folder you are in, or into the one you name after `-C`. That
folder has to exist.

## Hint 3

```sh
tar -tzf ~/downloads/fair-pack.tar.gz
mkdir ~/fair/pack
tar -xzf ~/downloads/fair-pack.tar.gz -C ~/fair/pack
```

Look at the result with `ls ~/fair/pack`.

## Explanation

The first letter says what `tar` should do, the rest stays the same:

| Command | What it does |
|---|---|
| `tar -czf fair.tar.gz fair` | **c**reate an archive |
| `tar -tzf fair.tar.gz` | list what is in it: its **t**able of contents |
| `tar -xzf fair.tar.gz` | e**x**tract everything into the current folder |
| `tar -xzf fair.tar.gz -C DIR` | extract everything into the folder `DIR` |

`tar` creates exactly the names in the list, starting from the current folder. If they all begin with one
folder, as in the archive you made in the last exercise, you get that folder and nothing else. In this
one, they are loose:

```
README.txt
forms/
forms/electricity.txt
forms/parking.txt
hall-plan.txt
logos/
logos/fair-small.svg
logos/fair.svg
prices.txt
todo.txt
```

If a file with such a name is there already, `tar` **replaces it without asking**. That's what happened to
Baraka's `prices.txt`. And there is no undo: the loose files are mixed with his own, and he has to find
out which are which. (The list from `-t` helps with that, too.)

So the habit is: look at the list, make an empty folder, unpack there. `tar -xzkf …`, with a `k` for "keep",
doesn't replace anything and reports the files it left alone.

`-C` changes to a folder before unpacking. It doesn't create it:

```
tar: /home/learner/fair/pack: Cannot open: No such file or directory
```

If you need only one file, name it after the archive, exactly as it is in the list:
`tar -xzf fair-pack.tar.gz forms/electricity.txt`.

When it reads an archive, `tar` finds out by itself how it is compressed, so `tar -tf` and `tar -xf` work
as well. For `.zip` files there is a command of its own, `unzip`, and `unzip -l` shows the list.
