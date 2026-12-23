---
title: pushd
description: Goes to a folder and remembers where you were. popd takes you back, dirs shows the list.
category: Shell built-ins
keywords: [popd, dirs, go back, previous folder, directory stack, bookmark folder, jump between folders]
usage: pushd [-n] [FOLDER | +NUM]
options:
  - flags: ["-n"]
    text: Only put the folder on the list, without going there.
related: [commands/cd, commands/pwd, syntax/subshell, commands/alias]
exercises: [back-on-track]
setup: |
  mkdir -p shop/orders shop/photos/2026
---

## Go somewhere and come back

`pushd` works like `cd`, but puts the folder on a list. `popd` removes the top of the list and returns to the one before:

```run
pushd shop/photos/2026
pwd
popd
pwd
```

```output
~/shop/photos/2026 ~
/home/learner/shop/photos/2026
~
/home/learner
```

Both print the list, with the current folder first. For a single trip, `cd -` is enough: it goes back to the previous folder.
`pushd` is for several steps, because each `popd` takes back one.

## Switch between two folders

`pushd` without a name swaps the first two:

```run
cd ~/shop/orders
pushd ~/shop/photos
pushd
pushd
```

```output
~/shop/photos ~/shop/orders
~/shop/orders ~/shop/photos
~/shop/photos ~/shop/orders
```

## See the list

`dirs -v` writes one folder per line, with its number. `pushd +1` goes to number 1:

```run
dirs -v
pushd +1
```

```output
 0  ~/shop/photos
 1  ~/shop/orders
~/shop/orders ~/shop/photos
```

`cd ~1` also goes there, and `cp photo.jpg ~1/` copies a file to it, without changing the list. `dirs -c` empties the list.

## In scripts

Don't print the list there, and stop when the folder is missing:

```sh
pushd "$folder" > /dev/null || exit 1
# … work in the folder …
popd > /dev/null || exit 1
```

A subshell often does the same with less. The script itself never leaves its folder:

```run
cd ~
(cd shop/orders && pwd)
pwd
```

```output
/home/learner/shop/orders
/home/learner
```

## Usual mistakes

- **`popd: directory stack empty`**: there's nothing to go back to. Each `popd` needs an earlier `pushd`.
- **`pushd: no other directory`**: without a name it can only swap, and there's just one folder in the list.
- **`cd` changes the first entry.** After `pushd a` and `cd b`, the list holds `b` where `a` was. Use `pushd` for every step you want to take
  back.
- **`pushd: not found` in a script** that runs with `sh`. These commands belong to Bash.
