---
title: du
description: Shows how much disk space files and folders take, to find what fills the disk.
category: Disk and system
keywords: [folder size, directory size, largest folders, what takes up space, disk usage, biggest files, disk usage of a directory]
usage: du [OPTION]... [FILE]...
options:
  - flags: ["-h", "--human-readable"]
    text: Show sizes in units such as K, M and G.
  - flags: ["-s", "--summarize"]
    text: Show only the total of each folder or file you name.
  - flags: ["-d", "--max-depth"]
    arg: NUMBER
    text: Show folders only down to this many levels.
  - flags: ["-a", "--all"]
    text: Show every file too, not just folders.
  - flags: ["-c", "--total"]
    text: Add a line with the sum of everything.
  - flags: ["-x", "--one-file-system"]
    text: Stay on the same disk; skip folders where another one is mounted.
  - flags: ["--exclude"]
    arg: PATTERN
    text: Leave out files whose name matches, such as '*.log'.
  - flags: ["-t", "--threshold"]
    arg: SIZE
    text: Leave out everything smaller than this, such as 100M.
  - flags: ["--apparent-size"]
    text: Count the length of the files instead of the space they take on disk.
  - flags: ["-b", "--bytes"]
    text: Count the length of the files in bytes.
  - flags: ["-k"]
    text: Show sizes in kibibytes (1024 bytes).
  - flags: ["-m"]
    text: Show sizes in mebibytes, rounded up.
related: [commands/df, commands/sort, commands/find, guides/disk-full, errors/no-space-left-on-device]
exercises: [what-takes-the-space, disk-full, disk-is-full]
setup: |
  mkdir -p shop/photos/2025 shop/logs shop/.cache
  head -c 900K /dev/zero > shop/photos/2025/lamp.png
  head -c 160K /dev/zero > shop/photos/banner.png
  head -c 1200K /dev/zero > shop/logs/access.log
  head -c 400K /dev/zero > shop/.cache/pages.bin
  echo '<h1>Shop</h1>' > shop/index.html
---

## The size of a folder

```run
du -sh shop
```

```output
2.7M	shop
```

`-s` gives one total for the folder and everything in it, `-h` makes the size readable. Without `-s`
you get a line for every folder inside.

## What takes the most space?

Go one level down, and sort. `sort -h` understands sizes such as `160K` and `2.7M`:

```run
du -h --max-depth=1 shop | sort -h
```

```output
400K	shop/.cache
1.1M	shop/photos
1.2M	shop/logs
2.7M	shop
```

The largest is at the bottom, just above the prompt. Repeat it in that folder until you find the
cause. This form also shows hidden folders. On a full server, start at the top, on one disk only:

```sh
sudo du -xh --max-depth=1 / 2>/dev/null | sort -h
```

`sudo` lets it read all folders, and `-x` keeps it from walking into other disks.

## Down to single files

`-a` includes files. The largest five, wherever they are:

```run
du -ah shop | sort -rh | head -n 5
```

```output
2.7M	shop
1.2M	shop/logs/access.log
1.2M	shop/logs
1.1M	shop/photos
900K	shop/photos/2025/lamp.png
```

When only files matter, `find` lists them without the folders: `find shop -type f -size +500k`.

## Several folders, and the sum

```run
du -shc shop/photos shop/logs
```

```output
1.1M	shop/photos
1.2M	shop/logs
2.3M	total
```

## Why the numbers differ from ls

`du` shows the space on the disk, which is handed out in blocks, usually of 4 KB:

```run
du -h shop/index.html
ls -lh shop/index.html | cut -d ' ' -f 5
```

```output
4.0K	shop/index.html
14
```

The file has 14 characters but takes one whole block. `du --apparent-size` counts the length instead.

## Usual mistakes

- **`du -sh *` misses hidden folders** such as `.cache` and `.git`, because `*` doesn't match them. Use
  `--max-depth=1` as above.
- **`sort -n` with `-h` sizes** puts `900K` after `2.7M`. Use `sort -h`.
- **"cannot read directory"**: the total doesn't include that folder. Use `sudo`, or hide the messages
  with `2>/dev/null` if you don't need them.
- **`-s` together with `--max-depth`** is refused: `-s` already means "only the total".
- **macOS** writes `-d 1` instead of `--max-depth=1`. The short form works on Linux too.
