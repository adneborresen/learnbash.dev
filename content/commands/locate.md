---
title: locate
description: "Finds files on the whole machine by a part of their name, at once, from a list that is renewed once a day."
category: Searching
keywords: [find file fast, search whole computer, where is this file, plocate, mlocate, updatedb, search file by name, "locate command not found", new file not found by locate]
usage: locate [OPTION]... PATTERN...
options:
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-b", "--basename"]
    text: Look only at the name of the file itself, not at the folders it is in.
  - flags: ["-e", "--existing"]
    text: Show only files that still exist at this moment.
  - flags: ["-c", "--count"]
    text: Print how many files match instead of their names.
  - flags: ["-l", "--limit"]
    arg: NUMBER
    text: Stop after this many files.
  - flags: ["-r", "--regexp"]
    text: Take the pattern as a basic regular expression.
  - flags: ["--regex"]
    text: Take the pattern as an extended regular expression, like grep -E.
  - flags: ["-0", "--null"]
    text: Print the names with a null byte after each, for xargs -0.
related: [commands/find, commands/which, commands/grep, syntax/glob, howto/files-changed-recently]
exercises: []
setup: |
  mkdir -p 'shop/old prices' ada/reports
  echo 'sku;price' > shop/prices.csv
  echo 'sku;price' > 'shop/old prices/prices-2024.csv'
  echo 'sku;price' > ada/reports/Prices.ods
---

`locate` isn't on this practice machine, and often [has to be installed](#install-it) elsewhere too. The output
here comes from an Ubuntu, unless there's a Run button.

## Find a file

```sh
locate prices
```

```
/srv/shop/old prices
/srv/shop/prices.csv
/srv/shop/old prices/prices-2024.csv
```

It shows everything on the machine with `prices` somewhere in its path, in a fraction of a second. You don't say
where to look. `-i` also finds `Prices.ods`.

Often there are too many results. These make them fewer:

```sh
locate -b prices           # only in the name of the file, not of its folders
locate shop prices .csv    # the path contains all three
locate '*.csv'             # the path ends with .csv
locate -b '\prices.csv'    # exactly this name
locate -l 10 prices        # only the first ten
```

As soon as there's a `*` or `?` in the pattern, it must fit the whole path, from the first to the last
character. Without one, any part of the path is enough. The backslash in `'\prices.csv'` counts as such a
character, but changes nothing else. Put these patterns in quotes, or the shell replaces them first.

## Install it

```sh
sudo apt install plocate      # Debian, Ubuntu
sudo dnf install plocate      # Fedora
sudo updatedb                 # make the first list
```

There are several versions of `locate`. `plocate` is the newest and by far the fastest; older systems have
`mlocate`, which takes the same options. (In `mlocate`, several patterns mean "one of them", unless you add
`-A`.)

## Why isn't my new file found?

`locate` doesn't look at the disk. It reads a list, which the system renews only once a day. A file that you've
just made isn't in it yet, and one that you've just deleted still is. `updatedb` renews the list now:

```sh
sudo updatedb
locate prices-may
```

On most machines, this takes a few seconds. If you only want to leave out deleted files, use `locate -e`. On a
laptop that runs on its battery, the daily renewal is left out.

If the file still isn't found, its folder may be left out on purpose. `/etc/updatedb.conf` says which are: on
Ubuntu, among others, `/tmp`, `/media` with your USB sticks, and network drives.

You also don't see files in folders that you may not enter. With `sudo locate`, you do.

## Or `find`?

| | `locate` | [`find`](/commands/find/) |
|---|---|---|
| Speed | at once | takes long for a whole disk |
| New files | only after `updatedb` | always |
| Searches by | name | name, size, age, owner and more |
| Is there | often to be installed first | on every system |

So use `locate` for "where on this machine is that file?", and `find` for a certain folder, for anything but the
name, and in every script. The nearest that `find` has to `locate -i prices`, here for the current folder:

```run
find . -ipath '*prices*' | sort
```

```output
./ada/reports/Prices.ods
./shop/old prices
./shop/old prices/prices-2024.csv
./shop/prices.csv
```

For the whole machine, it's `sudo find / -xdev -ipath '*prices*'`. `-xdev` leaves out other disks.

## Usual mistakes

- **`plocate.db: No such file or directory`** or `mlocate.db`: there's no list yet. Run `sudo updatedb`.
- **`locate prices.csv | xargs rm`.** The list may be old, and names with spaces are broken in pieces. To delete
  files, use `find` and look at the result first.
- **Looking for a program.** `locate python3` shows hundreds of files. [`type -a python3`](/commands/type/)
  shows what runs.
- **Looking for a text inside files.** `locate` knows only names. Use `grep -r TEXT FOLDER`.
- **On a Mac**, `locate` is an older version, and its list has to be switched on first. `mdfind -name prices` is
  easier, and is always up to date.
