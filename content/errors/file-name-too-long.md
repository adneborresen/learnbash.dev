---
title: "File name too long"
description: A name may have 255 bytes at most. Often a command got the contents of a file where it expected its name.
category: Files and permissions
keywords: [ENAMETOOLONG, "Filename too long", "git Filename too long", "jq: error: Could not open file", "maximum file name length", "path too long", "cp: cannot create regular file: File name too long", "errno 36", "core.longpaths", "255 characters"]
related: [syntax/here-string, syntax/command-substitution, syntax/string-operations, errors/argument-list-too-long, errors/no-such-file-or-directory]
exercises: [pieces-of-text, read-the-json]
setup: |
  cat > order.json <<'END'
  {"id": 1042, "customer": "Ada Lovelace", "items": [{"name": "desk lamp", "amount": 2},
  {"name": "chair", "amount": 4}, {"name": "rug", "amount": 1}],
  "address": {"street": "12 Harbour Road", "town": "Leeds"},
  "note": "Please ring twice. The bell is hard to hear from the garden behind the house."}
  END
  printf 'Desk lamp%s\n' "$(printf ', height adjustable, in green, blue or white%.0s' 1 2 3 4 5 6 7)" > title.txt
---

## What it means

Linux allows 255 bytes for the name of a file or folder, and 4,096 for a whole path with all its slashes. `getconf` shows
the limit of a folder:

```run
getconf NAME_MAX .
```

```output
255
```

Hardly anybody types more than that. So the question is where the long name comes from.

## A text stands where a name should be

The most common case. `jq` expects the name of a file, and gets what is in it:

```run
order=$(cat order.json)
jq .customer "$order"
```

```output
jq: error: Could not open file {"id": 1042, …
...
…: Filename too long
```

(This machine says `Filename too long`. On most others it's `File name too long`.) You can tell by the message: what it
shows as a name is the contents of your file.

Give the name to the command, or the text as its input, with `<<<` or a pipe:

```run
jq .customer order.json
jq .customer <<< "$order"
```

```output
"Ada Lovelace"
"Ada Lovelace"
```

The same happens with many other commands:

| Instead of | Write |
|---|---|
| `cat "$text"` | `echo "$text"` |
| `grep lamp "$text"` | `grep lamp <<< "$text"` |
| `kubectl apply -f "$yaml"` | `kubectl apply -f - <<< "$yaml"` |
| `curl -d "@$json"` | `curl -d "$json"`, without the `@` |

`curl` only says `Failed to open`, followed by the text. And if the text is short, you see `No such file or directory`
instead. It's the same mistake.

A test says nothing at all. `[ -f "$order" ]` is false, as if the file didn't exist.

## The name is made from a text

A script saves something under its title, and one day a title is very long:

```run
title=$(cat title.txt)
touch "$title.txt"
```

```output
touch: cannot touch 'Desk lamp, height adjustable, …': Filename too long
```

Cut it before you add the ending. `${title:0:60}` is the first 60 characters:

```run
touch "${title:0:60}.txt"
ls -1 Desk*
```

```output
'Desk lamp, height adjustable, in green, blue or white, heigh.txt'
```

Leave plenty of room. The limit is in bytes, and only plain letters and digits need one each: `ä` or `é` takes two, most
Chinese characters three, an emoji four or more. Two titles that begin alike get the same name, so better add a number that
is unique, such as the order's.

A slash in the title would be taken for a folder. `${title//\//-}` replaces all of them with a dash.

## A download

A file from the web is saved under the last part of its address, and that can be very long. Choose a name yourself:

```sh
curl -o report.csv 'https://shop.test/export/…'
```

## The whole path is too long

This needs hundreds of folders inside each other. Usually a script made them by accident, for example a backup that copies
itself into itself every night. Go down in steps, with several short `cd` commands, or delete the topmost folder with
`rm -r`, which copes with any depth. Look first at what you delete.

## Git on Windows

Windows by itself allows about 260 characters for a **whole path**, and projects with deep folders exceed that. Git says
`Filename too long`. Allow it to use long paths, then try again:

```sh
git config --global core.longpaths true
```

It also helps to have the project near the top of the disk, in `C:\code` instead of deep inside your documents.

## It only fails in one place

Some disks and folders allow less. In a home folder that an older Ubuntu encrypted with eCryptfs, the limit is 143.
`getconf NAME_MAX FOLDER` shows what is possible there. To see which of your names are longer before you copy them
(`LC_ALL=C` makes `awk` count bytes, not characters):

```sh
find photos -printf '%f\n' | LC_ALL=C awk 'length($0) > 143'
```
