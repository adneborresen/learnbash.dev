---
title: realpath
description: Prints the full path of a file, without links, dots or double dots.
category: Files and folders
keywords: [absolute path, full path of a file, resolve symlink, relative path, readlink, canonical path, absolute path from relative path]
usage: realpath [OPTION]... FILE...
options:
  - flags: ["-e", "--canonicalize-existing"]
    text: Fail when the file doesn't exist.
  - flags: ["-m", "--canonicalize-missing"]
    text: Accept paths of which no part exists yet.
  - flags: ["-s", "--strip", "--no-symlinks"]
    text: Make the path absolute, but keep symbolic links in it.
  - flags: ["--relative-to"]
    arg: DIR
    text: Print the path as seen from this folder.
  - flags: ["--relative-base"]
    arg: DIR
    text: Print a relative path for files inside this folder and an absolute one for all others.
  - flags: ["-q", "--quiet"]
    text: Print no error messages for files that can't be found.
  - flags: ["-z", "--zero"]
    text: End each path with a null character instead of a new line.
related: [commands/pwd, commands/dirname, commands/basename, commands/ln]
exercises: []
setup: |
  mkdir -p releases/v42/config shared
  printf 'port=80\n' > shared/shop.conf
  ln -s releases/v42 current
  ln -s ../../../shared/shop.conf releases/v42/config/shop.conf
---

## Get the full path of a file

```run
realpath shared/shop.conf
```

```output
/home/learner/shared/shop.conf
```

You can use the result from any folder, in a message to a colleague or in a cron job. Dots are worked out as
well:

```run
cd shared
realpath .
realpath ../releases/v42
cd ..
```

```output
/home/learner/shared
/home/learner/releases/v42
```

## Follow links to the real file

`realpath` replaces every symbolic link on the way, so it answers the question which file you are really
reading. `-s` keeps the links:

```run
realpath current/config/shop.conf
realpath -s current/config/shop.conf
```

```output
/home/learner/shared/shop.conf
/home/learner/current/config/shop.conf
```

`readlink -f` prints the same as `realpath`. Plain `readlink` prints only what one link contains:

```run
readlink current
readlink -f current
```

```output
releases/v42
/home/learner/releases/v42
```

## The path from one place to another

```run
realpath --relative-to=releases/v42/config shared/shop.conf
```

```output
../../../shared/shop.conf
```

This is the path to use in a relative symbolic link. `ln -sr` works it out by itself.

## Files that don't exist

The last part of the path may be missing: `realpath` prints where the file would be. With `-e` it has to
exist, and `realpath` fails if it doesn't:

```run
realpath shared/new.conf
realpath -e shared/new.conf
```

```output
/home/learner/shared/new.conf
realpath: shared/new.conf: No such file or directory
```

In a script, use `-e` when you are about to read the file:

```sh
config=$(realpath -e -- "$1") || exit 1
```

## Usual mistakes

- **Using it to find a file.** `realpath app.log` doesn't search. It puts the current folder in front of the
  name, even if there is no such file. To search, use `find . -name app.log`.
- **Using it to find a program.** `realpath curl` has the same problem. `type -p curl` prints where the
  program is.
- **`command not found` on an older Mac.** `realpath` was added to macOS in version 13, without most of these
  options.
