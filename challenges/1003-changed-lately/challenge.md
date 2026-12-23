---
id: changed-lately
title: Changed lately
module: many-files
concept: "Finding files by when they were changed"
introduces: ["find -mtime"]
reuses: ["find -type", ">", "ls -l"]
check: state
---

## Story

Two weeks ago the shop's website was fine. Today a customer sent a picture of it: half of the prices
are missing. Solveig says she has "only changed one or two little things" this week, but she doesn't
remember where. The website is a folder with 30 files, and the names tell you nothing about their age.

## Goal

Write the path of every **file** in `~/website` that was changed **within the last 7 days** into
`~/changed.txt`, one per line and in any order. Folders and older files don't belong in the list.

`ls -l` shows the date of each file. Look at one or two folders that way first, and you will see why
you don't want to go through all of them.

## Hint 1

Linux remembers for every file when its contents last changed. `find` can compare that with today, just
as it compares names and sizes.

## Hint 2

The test is `-mtime` (modification time), followed by a number of days. As with sizes, `-` in front of
the number means less than and `+` means more than.

## Hint 3

```sh
find ~/website -type f -mtime -7
```

Less than 7 days ago: that is the minus. Check that the list looks right, then send it to
`~/changed.txt`.

## Explanation

**`-mtime`** looks at the time a file's contents were last changed, counted in days from now:

| Test | Last changed |
|---|---|
| `-mtime -7` | less than 7 days ago |
| `-mtime 7` | between 7 and 8 days ago |
| `-mtime +7` | at least 8 days ago |

The sign is where most mistakes happen. `-mtime 7` without one looks as if it meant "in the last
7 days", but it finds only a single day, a week ago. Here it finds nothing at all.

A day is 24 hours, counted back from this moment and not from midnight. Only full days count, which is
why `+7` begins at 8: a file that is seven and a half days old counts as 7, and 7 isn't more than 7.

Two relatives are just as useful:

- **`-mmin -90`** does the same in minutes: changed in the last hour and a half.
- **`-newer FILE`** compares with another file instead of the clock. `~/last-backup.txt` was written when
  the last backup finished, so this prints what isn't in the backup yet:

```sh
find ~/website -type f -newer ~/last-backup.txt
```

Why `-type f`? A folder has a date too. It changes whenever something in the folder is created, renamed
or deleted. Without `-type f`, the folders of this website would be in the list as well, although they
tell you nothing about Solveig's changes.

The date says when a file was changed, not what was changed. For that you compare it with an older copy,
for example with `diff` and the backup. And a copy made with `cp` counts as new: it gets today's date,
however old the original is.
