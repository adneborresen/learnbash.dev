---
title: How do I compare version numbers?
description: "Check in a script whether a version such as 2.10 is new enough. sort -V knows that 2.10 comes after 2.9."
category: Numbers and dates
keywords: [version comparison, minimum version, check version in script, semver, newer than, sort -V, sort versions, is version greater]
related: [commands/sort, syntax/compare-numbers, syntax/functions, howto/is-a-command-installed]
exercises: [compare-numbers, function-answers]
setup: |
  printf 'shop-1.9\nshop-1.10.2\nshop-1.2\nshop-1.10\n' > releases.txt
---

```sh
at_least() { printf '%s\n%s\n' "$2" "$1" | sort -V -C; }

if at_least "$installed" 2.10; then echo "new enough"; fi
```

The function writes the wanted version first, then the one you have. `sort -C` sorts nothing and prints nothing: it
only checks whether the lines are in order already, and its exit status is the answer. They are if yours is the
same or newer. `-V` compares part by part as numbers, so 10 comes after 9:

```run
at_least() { printf '%s\n%s\n' "$2" "$1" | sort -V -C; }
at_least 2.9 2.10 || echo "2.9 is too old"
at_least 2.10 2.10 && echo "2.10 is fine"
at_least 2.10.1 2.10 && echo "2.10.1 is fine"
```

```output
2.9 is too old
2.10 is fine
2.10.1 is fine
```

## Ask a program for its version

Nearly every program answers to `--version`, but with some text around the number. This takes the first thing
that looks like a version:

```run
installed=$(tar --version | grep -oE '[0-9]+(\.[0-9]+)+' | head -n 1)
echo "tar $installed"
if at_least "$installed" 1.28; then echo "new enough"; fi
```

```output
tar 1.…
new enough
```

## The newest of a list

```run
sort -V releases.txt | tail -n 1
```

```output
shop-1.10.2
```

## The version of Bash

Bash keeps its own version in a list, main number first. No other program is needed:

```run
if (( BASH_VERSINFO[0] >= 5 )); then
  echo "Bash 5 or newer"
fi
```

```output
Bash 5 or newer
```

## Usual mistakes

- **`[[ 2.10 > 2.9 ]]` is false.** `>` compares text there, character by character, and `1` comes before `9`.
- **`(( 2.10 > 2.9 ))`** is an error, because Bash has no decimals. With `bc` it would be wrong as well: as a
  number, 2.10 is less than 2.9.
- **`2.10` counts as older than `2.10.0`**, because it has fewer parts. Write the version you want as short as
  possible: `at_least "$installed" 2.10`.
- **A `v` on one side only.** `v2.10` and `2.9` can't be compared like this. `${tag#v}` removes the letter.
- **`2.0-rc1` counts as newer than `2.0`** for `sort -V`, although a release candidate comes before the release.
  With `~`, as in Debian's packages (`2.0~rc1`), the order is right.
- **`sort: unrecognized option: C`** in a small container: BusyBox doesn't have it. Write `sort -V -c 2> /dev/null`
  there. `-c` checks the same, but also prints a message.
