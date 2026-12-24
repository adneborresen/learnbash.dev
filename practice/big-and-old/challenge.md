---
id: big-and-old
title: Big and old
kind: drill
level: Medium
topics: [search, disk]
check: state
---

## Task

The shared folder `~/share` is filling up. Before anything is deleted, everybody gets a list of what
takes space and hasn't been touched for a while.

Write it to `~/clean-up.txt`: every file under `~/share`, also in the folders inside it, that

- is larger than 1 MB (1048576 bytes), and
- was last changed more than 30 days ago.

One file per line: its size in bytes, a space, and its path. The largest comes first:

```
52428800 /home/learner/share/films/party.mp4
4194304 /home/learner/share/films/dance hall.mp4
```

Paths that start with `share/` are fine too. Delete nothing. (The large files are only pretending:
they have a size, but nothing in them, so they take no space on this small machine.)

## Hint 1

One command can search the folders, test the size and test the age. It can also print the size
together with the path, so there is nothing to look up afterwards. Then put the lines in order.

## Hint 2

`find` has the tests `-size` and `-mtime`; a `+` in front of the number means "more than". Its
action `-printf` takes a format: `%s` is the size in bytes, `%p` the path, and `\n` ends the line.
The sizes don't all have the same number of digits, so sort them as numbers.

## Explanation

```sh
find ~/share -type f -size +1M -mtime +30 -printf '%s %p\n' | sort -nr > ~/clean-up.txt
```

Tests that stand next to each other must all be true. `-size +1M` is "more than 1 MB", `-mtime +30`
is "last changed more than 30 days ago". `-printf` prints what you ask for, here size and path.

Both numbers have a rule that is easy to get wrong. `find` rounds sizes *up* to whole units before
it compares: `-size 1M` fits every file from 1 byte to 1 MB, and `-size +1M` starts at one byte
more. Ages are rounded *down* to whole days: a file from 30 and a half days ago counts as 30, so
`-mtime +30` starts at 31 full days.

`sort -nr` compares the sizes as numbers, largest first. With plain `sort -r`, `10485760` comes last
here, because it starts with `10` and the others with `11` or more.

`-atime` asks when a file was last *read*, and `-ctime` when its permissions, owner or contents were
last changed. For "nobody has worked on this", `-mtime` is the one.

`-printf` belongs to GNU `find`. Where it is missing, let another program print the size, here
`stat`:

```sh
find ~/share -type f -size +1M -mtime +30 -exec stat -c '%s %n' {} + | sort -nr
```
