---
id: backup-is-empty
title: The backup is empty
kind: fix
level: Medium
topics: [robust scripts, archives]
check: state
edit: [backup.sh]
---

## Task

`~/backup.sh` runs every night and packs the shop's data from `~/shop/data` into an archive in
`~/backups`. A colleague writes:

> I needed a customer list from yesterday, and the archive was empty! So are the two before it. The
> older ones are fine. But the script says `Backup finished` every single night, and I haven't changed
> a letter in it for a year.

Repair `~/backup.sh`. In the end:

- it packs **every** file from `~/shop/data` into `~/backups/shop-YYYY-MM-DD.tar.gz`, with today's
  date, and prints `Backup finished: …` as before;
- if there are no files in `~/shop/data`, or no such folder, it prints an error message to standard
  error, ends with an exit status other than 0, and leaves no archive for that day.

Leave the data where it is and the older archives as they are. You don't have to run the script before
you press **Check**: the check runs it in a copy of your home folder.

## Hint 1

`tar` packs the files whose names it gets from `find`. Run the parts of the script one by one, the
way the script does: what does `find` print? Then look at `~/shop` with `ls -l`. What is `data`?

## Hint 2

`find` doesn't follow a symbolic link that it is given, but `cd` does, and so does a path that ends in
`/`. For the second part, `[ -z "$(find . -type f)" ]` is true when there are no files. Test that
**before** you start `tar`.

## Explanation

Take the script apart and run each step by hand:

```sh
tar -tzf ~/backups/shop-….tar.gz     # prints nothing: the archive really is empty
cd ~/shop
find data -type f                    # prints nothing either
ls -l                                # data -> /home/learner/disk2/shop-data
```

Somebody has moved the data to another disk and left a **symbolic link** in its place. Most programs
don't notice, but `find data -type f` looks at the link itself. It isn't a regular file (`-type f`), so
nothing is found, and `tar` packs an empty list without a complaint.

```sh
cd ~/shop/data/ || exit 1
if [ -z "$(find . -type f)" ]; then
  echo "backup.sh: no files in ~/shop/data, nothing packed" >&2
  exit 1
fi
tar -czf "$archive" . || exit 1
```

`cd` follows the link, and from there on `.` is the real folder. `find data/ -type f` (with a slash) and
`find -L data -type f` find the files too.

The deeper problem is that the script **couldn't fail**. The exit status of a pipeline is that of its
last command, here `tar`, and the last line of the script prints `Backup finished` whatever happened
before. A backup script should check three things: is there something to pack, did the packing work,
and is the result worth keeping.

Usual mistakes:

- **`tar -czf "$archive" data`** packs the link and not one file. The archive isn't empty any more, so
  this looks like a repair until you need it. `tar -h` follows links.
- **`tar … *`** in the data folder leaves out the names in it that start with a dot, here `.shop.conf`.
- **Repairing only the path.** When the disk with the data is missing one night, you're back at the
  beginning.

And the real test of a backup is not its message, but unpacking it now and then.
