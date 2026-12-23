---
id: what-takes-the-space
title: "What takes the space?"
module: storage
concept: "Adding up the size of folders"
introduces: ["du", "sort -h"]
reuses: ["df", "|", "*", "sort", "tail"]
check: answer
answer_label: "Whose folder?"
expected_answer: "mei"
---

## Story

Everybody at the shop has a folder in `/srv/team`, and the disk they share is nearly full. Thandiwe
wants to ask people to tidy up, beginning with the person who uses the most. She doesn't want to blame
the wrong one.

## Goal

Find the folder in `/srv/team` that takes the most space, with everything in it. Enter its name.

Look at `ls -l /srv/team` first. There are numbers next to the folders, but they are tiny and nearly
the same. They are the size of the folder's list of names, not of the files in it.

## Hint 1

Somebody has to go through every folder, and all the folders in it, and add up the sizes. There is a
command for that. The result will be a list of 14 lines with sizes in different units, so you also want
it in order. Which is more, 940K or 1.1M?

## Hint 2

`du` ("disk usage") adds up a folder. `-s` prints only the sum for each folder you name, and `-h`
readable units. `sort -n` would only see the number and put 940 after 1.1. `sort -h` knows what `K`, `M`
and `G` mean.

## Hint 3

Run `du -sh /srv/team/* | sort -h`. The last line is the largest. Enter the name of the folder, without
the size.

## Explanation

**`du`** goes through a folder and everything below it, and adds up the space the files take on the
disk. Without options it prints a line for every single folder on the way. `-s` ("summarise") keeps only
one line for each name you give it.

```sh
du -sh /srv/team/* | sort -h | tail -n 3
```

```
940K    /srv/team/oskar
1.1M    /srv/team/luis
1.3M    /srv/team/mei
```

Sizes with a unit need **`sort -h`** ("human"). The other ways to sort are wrong here, and nothing warns
you:

| Command | Compares | Last line |
|---|---|---|
| `sort` | characters, so 9 is more than 1 | `96K` |
| `sort -n` | the number, without the unit | `940K` |
| `sort -h` | the unit, then the number | `1.3M` |

Or leave the unit out everywhere: `du -s /srv/team/* | sort -n` prints plain KiB, which is safe to compare.

Oskar has the largest single file of all, and Farida the most files. Neither says much about the
whole folder. Mei's videos are in three different folders, and only the sum shows how much they are.

To find out what it is, go down one level and ask again, until you know the place:

```sh
du -h --max-depth=1 /srv/team/mei | sort -h
```

`du` and `df` answer different questions:

- `df` asks the disk: how full is it? That takes no time at all.
- `du` adds up files: which folder is it? On a large disk that can take minutes.

Two things that surprise people. The `*` leaves out names that begin with a dot, so a large hidden folder
doesn't show up; `du -h --max-depth=1 /srv/team` includes it (and ends with the sum of everything). And folders you may not read are skipped,
with `Permission denied`. On a real server, put `sudo` in front.
