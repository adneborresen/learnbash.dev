---
id: rotate-the-backups
title: Rotate the backups
module: projects
concept: "Project: keep the newest backups and lose none by mistake"
introduces: []
reuses: ["tar -c", date, mktemp, trap, "set -e", "usage message", "mkdir -p", "for (( ))", arrays, "${ ##}", "? [ ]", "|| exit", exit, ">&2", rm, "$( )"]
check: state
edit: [rotate.sh]
other_ways:
  list-sort-and-xargs: "No array, but a pipeline: list the backups, newest first, skip as many as should stay, and delete the rest."
---

## Story

The folder with the product pictures is packed every evening, and nobody ever deletes an old backup. On Monday
the disk was full. Rashad made room by deleting whatever looked old to him. Now the newest backup is many weeks
old. An archive that Rosa had made for the printers was gone too, and she had to make it again.

## Goal

Write `~/rotate.sh`. It packs a folder and then keeps only a certain number of its backups:

```
./rotate.sh pictures 3
```

- **The new backup** is `~/backups/pictures-2026-12-14.tar.gz`, with the name of the folder and today's date. When
  it is unpacked, you get the folder `pictures` with everything in it, and nothing around it.
- **After that, the 3 newest backups** of this folder are left, and today's is one of them. The older ones are
  deleted. How old a backup is, its name tells. The time that `ls -l` shows is no use: the files were copied here
  from another disk, all on the same day.
- **Everything else in `~/backups` stays.** A backup of `pictures` is called `pictures-`, then a date like
  `2026-12-14`, then `.tar.gz`. `pictures-from-rosa.tar.gz` isn't one, and `pictures-old-2025-03-17.tar.gz` belongs
  to a folder called `pictures-old`.
- **Twice on the same day:** the new backup takes the place of the first one.
- **If a file in the folder can't be read,** the backup isn't complete. Then the exit status isn't 0, and
  `~/backups` is exactly as it was before. Nothing is deleted, nothing is replaced.
- **If it isn't called with a folder and a whole number from 1 up,** the line `Usage: ./rotate.sh FOLDER NUMBER`
  appears on the error output, the exit status is 2, and nothing changes.

The name of the folder can contain spaces. It may come with a path in front and a slash at the end, as in
`./rotate.sh "shop/wine list/" 5`. Then the backup is called `wine list-…`. If `~/backups` doesn't exist, the script
creates it. What else it prints is up to you. No scratch files are left behind.

There is a folder `~/pictures` to try it with, and some older backups. **Reset** brings them back.

## Hint 1

There are two tasks, one after the other: make today's backup, then tidy up. The second may only begin when the
first has worked. So where could the archive be while nobody knows yet whether it will be complete?

For the second task, first let the script print which files it would delete. When the list is right every time,
put in the `rm`.

## Hint 2

For packing, you need the folder's name alone and the folder it is in. `tar -C` goes there first, so that only
the name gets into the archive.

For tidying up, you need a list of the backups, oldest first. A pattern can say exactly what a backup is called:
a date is four digits, two digits and two digits, and `[0-9]` stands for one digit. And in which order does the
shell list the names that fit a pattern?

## Hint 3

The middle of the script, when `folder` is the full path and `name` the last part of it:

```sh
cd ~/backups
new=$(mktemp ./new.XXXXXX)
trap 'rm -f "$new"' EXIT
tar -czf "$new" -C "${folder%/*}" -- "$name"
mv -- "$new" "$name-$(date +%F).tar.gz"

backups=("$name"-[0-9][0-9][0-9][0-9]-…)
for (( i = 0; i < …; i++ )); do
  rm -- "${backups[i]}"
done
```

With `set -e` at the top, a failure of `tar` ends the script before anything is replaced or deleted. If there are 7
backups and 3 should stay, how often must the loop run? To try the failure, take a file's permissions away with
`chmod 000`.

## Explanation

The order makes sure that a good backup is never given up for a bad one:

1. Pack under a scratch name. If that fails, the script ends, and the trap removes the half archive.
2. `mv` gives the archive its real name. Both names are in the same folder, so nothing is copied, and the name is
   either the old backup or the new one, never half of one.
3. Only then delete.

Many people do it the other way round, first delete, then pack, to have enough space. It works until the day when
packing fails.

**Why the date is written like that.** With the year first, then month and day, all with a fixed number of digits,
alphabetical order is also the order of time. The shell sorts the names that fit a pattern, so the oldest backup is
the first in the list, and there is nothing to calculate. With `14-12-2026`, the 14th of every month would stand
together. `date +%F` is short for `date +%Y-%m-%d`.

**What belongs to the backups.** Deleting needs a more careful pattern than looking does:

| Pattern | Also fits |
|---|---|
| `"$name"-*.tar.gz` | `pictures-from-rosa.tar.gz`, `pictures-old-2025-03-17.tar.gz` |
| `"$name"-????-??-??.tar.gz` | `pictures-sent-by-me.tar.gz`: a `?` can be any character |
| `"$name"-[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].tar.gz` | only names with digits in these places |

The `$name` stands in quotes, because it is text. The brackets stand outside, because they are a pattern.

**Which ones are old.** `ls -t` sorts by the time a file was last changed. Copying a file without `-a` or `-p` sets
that time to now, and then a backup of 2024 looks brand new.

**Keep the last seven, not the last seven days.** A common recipe is `find ~/backups -mtime +7 -delete`. If the
backup stops working and nobody notices, that command goes on deleting for a week, and then there is nothing left.
A script that counts always leaves some.

The number `0` would be an accident of the same kind: "keep none" deletes the backup that was just made. So the
script doesn't accept it.

With `cron`, all this happens by itself, at ten past three every night:

```
10 3 * * * /home/learner/rotate.sh /home/learner/pictures 14 >> /home/learner/rotate.log 2>&1
```

Two things a script can't do for you: keep a copy on another machine, and take a file out of a backup now and then,
to see that it works.
