---
id: clear-out-the-old
title: Clear out the old
module: many-files
concept: "Deleting what find finds"
introduces: ["find -delete"]
reuses: ["find -mtime", "find -type", find, "*", quoting]
check: state
---

## Story

Three cameras watch the shop. A sign at the entrance promises that their pictures are deleted
after 30 days, because everybody who walks past is in them. Until now, Hamid has done that by hand,
when he thought of it. Some pictures are more than two months old.

## Goal

Delete every picture (`.jpg`) in `~/camera` and all the folders in it that was last changed **more than
30 days ago**. Everything else must still be there afterwards:

- the newer pictures
- all other files, whatever their age: the settings of the cameras, the notes, a service report
- the folders

Deleted files are gone for good. So first let `find` print what you are about to delete, and read the
list. Each picture has its date in its name.

## Hint 1

Half of the work is a search you already know: files with a certain ending and a certain age. Get that
list right first. How many pictures are in it, and is there anything that should stay?

## Hint 2

`find` can delete what it finds, with `-delete`. It goes at the very **end** of the command, after all
the tests. That is more than good style: `find` works from left to right.

## Hint 3

```sh
find ~/camera -type f -name '*.jpg' -mtime +30
```

This prints 10 pictures. If the list is right, press the arrow up key to get the command back, and add
`-delete` at the end.

## Explanation

Tests like `-name` and `-mtime` ask a question about each file. **`-delete`** is an *action*: it does
something, just like `-exec`. Both stand in one line, and `find` goes through that line from **left to
right** for every single file. As soon as a test says no, it stops there and takes the next file.

| Command | What happens |
|---|---|
| `find ~/camera -name '*.jpg' -mtime +30 -delete` | picture? old? then delete it |
| `find ~/camera -name '*.jpg' -delete -mtime +30` | picture? then delete it, and ask about its age afterwards |
| `find ~/camera -delete -name '*.jpg'` | delete it, whatever it is |

The last one removes the whole folder with everything in it, without a question and mostly without a
message. That's why the habit from this exercise is worth keeping: run the search **without** `-delete`,
read the list, get the same command back with the arrow up key, and only add to its end.

A few more things to know:

- If you leave out `-name '*.jpg'`, the settings and the notes go too. They are older than any picture.
- `-mtime +30` counts full days, so a picture is deleted once it is at least 31 days old.
- `-delete` also removes folders if they pass the tests, but only empty ones. To clear those away, use
  `find ~/camera -type d -empty -delete`.
- `-exec rm {} +` does the same for files.

Hamid can now put this one line into a script and let the computer run it every night. Part 16 shows how.
