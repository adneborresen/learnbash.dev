---
id: a-shortcut
title: A shortcut
module: storage
concept: "Symbolic links"
introduces: ["ln -s"]
reuses: ["rm", "cat", "ls -l", "~", "relative path"]
check: state
---

## Story

Leila packs the parcels. What the stamps cost is on a list in the office, `~/office/postage.txt`. In
spring she made herself a copy for the packing table. Since then the office has replaced its list
twice, nobody thought of the copy, and last week 40 parcels came back.

A new copy would be right until the next change. The packing table needs a shortcut to the one real
list instead.

## Goal

Make `~/packing-table/postage.txt` a **symbolic link** that leads to `~/office/postage.txt`. That is a
small file that only says "you'll find it over there". Whoever opens it gets the office's list, as it
is at that moment.

- The outdated copy has the same name, so delete it first.
- `~/office/postage.txt` stays as it is.

At the end, `cat ~/packing-table/postage.txt` shows the list of the office, valid from 1 December.

## Hint 1

`cp` makes a second file with its own contents. You need the command that makes a **link**. Like `cp`, it
wants two names: first the file that exists already, then the new name.

## Hint 2

The command is `ln`, and `-s` makes the link a symbolic one: `ln -s EXISTING NEW`. It doesn't replace
anything, so with the old copy still in place it says `File exists`.

Write both paths in full, beginning with `~/`. `ln` doesn't check the first one: with a wrong path you
get a link that leads nowhere.

## Hint 3

After `rm ~/packing-table/postage.txt`, run:

```sh
ln -s ~/office/postage.txt ~/packing-table/postage.txt
```

Then look at the result with `ls -l ~/packing-table` and `cat ~/packing-table/postage.txt`.

## Explanation

A **symbolic link** (or symlink) is a small file that contains a path, nothing else. Every program
that opens the link ends up at that path, without noticing. `ls -l` shows where it leads:

```
lrwxrwxrwx 1 learner learner 32 Dec 14 09:20 postage.txt -> /home/learner/office/postage.txt
```

The `l` at the beginning stands for link. The size is the length of the path, 32 characters.

| | After `cp` | After `ln -s` |
|---|---|---|
| How many lists are there? | two | one |
| The office changes its list | the copy stays old | you see the change |
| The office deletes its list | the copy is still there | the link leads nowhere |

The order is the same as with `cp`: `ln -s EXISTING NEW`. It works for folders too.

The usual mistake is a relative path. It looks right from where you are:

```sh
cd ~
ln -s office/postage.txt packing-table/postage.txt
cat packing-table/postage.txt     # No such file or directory
```

The path in a link is followed from the **folder the link is in**. So this one leads to
`~/packing-table/office/postage.txt`, which doesn't exist. Either give the full path, or write it as
seen from the link: `../office/postage.txt`.

Another one is `ln -s "~/office/postage.txt" …`. In quotes, the shell leaves the `~` alone, and the link
leads to a folder that is really called `~`.

`rm` on a link removes only the link. The file it leads to stays. With a link to a folder, leave out the
slash at the end: `rm shortcut` removes the link, but `rm -r shortcut/` deletes what is in the real
folder.
