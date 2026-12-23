---
title: numfmt
description: Turns large numbers into readable ones like 2.4M, and back into plain numbers.
category: Data and calculation
keywords: [human readable numbers, bytes to megabytes, convert units, kilobytes, format bytes, file size]
usage: numfmt [OPTION]... [NUMBER]...
options:
  - flags: ["--to"]
    arg: UNIT
    text: "Shorten the numbers: iec counts in steps of 1024 (1K = 1024), si in steps of 1000."
  - flags: ["--from"]
    arg: UNIT
    text: "Read numbers such as 2G and print them in full: iec counts in steps of 1024, si in steps of 1000."
  - flags: ["--field"]
    arg: LIST
    text: "Convert the numbers in these columns instead of the first: 2, 2,4 or 3-."
  - flags: ["--header"]
    text: Leave the first line as it is.
  - flags: ["-d", "--delimiter"]
    arg: CHAR
    text: Use this character between columns instead of spaces.
  - flags: ["--suffix"]
    arg: TEXT
    text: Add this to each number, such as B.
  - flags: ["--format"]
    arg: FORMAT
    text: "Print the numbers in this form, such as '%.2f' for two decimals."
  - flags: ["--padding"]
    arg: NUM
    text: Fill up with spaces to this width; a negative one puts the number on the left.
  - flags: ["--round"]
    arg: METHOD
    text: "Round this way: up, down, from-zero (the default), towards-zero or nearest."
  - flags: ["--from-unit"]
    arg: NUM
    text: Take the numbers as multiples of this, such as 1024 for sizes in KiB.
  - flags: ["--invalid"]
    arg: MODE
    text: "What to do with something that isn't a number: abort (the default), fail, warn or ignore."
related: [commands/du, commands/df, commands/sort, commands/printf]
exercises: []
setup: |
  cat > files.txt <<'XSETUPX'
  name          size
  lamp.jpg   2500000
  chair.jpg   700000
  notes.txt      380
  XSETUPX
---

## Bytes into something readable

```run
numfmt --to=iec 123456789
numfmt --to=si 123456789
```

```output
118M
124M
```

There are two ways to count, and both are in use:

| Unit | 1K | 1M | Used by |
|---|---|---|---|
| `iec` | 1024 | 1,048,576 | `ls -h`, `du -h`, `df -h` |
| `si` | 1000 | 1,000,000 | makers of disks, network speeds |

The result is rounded up, as `ls -h` does. `--format='%.2f'` gives two decimals.

## And back

For calculating you need the plain number:

```run
numfmt --from=iec 2G
numfmt --from=si 2G
```

```output
2147483648
2000000000
```

## A column of a table

`numfmt` reads what comes through a pipe. `--field` says which column to convert, and `--header` leaves
the heading alone:

```run
numfmt --header --field=2 --to=iec < files.txt
```

```output
name          size
lamp.jpg      2.4M
chair.jpg     684K
notes.txt      380
```

For files with commas, add `-d ,`. Sort **before** you convert, while the numbers are plain. Afterwards only
`sort -h` understands them:

```sh
find . -type f -printf '%s %p\n' | sort -rn | head | numfmt --to=iec
```

## Other forms

```run
numfmt --to=iec-i --suffix=B 5000000
numfmt --from-unit=1024 --to=iec 2048
```

```output
4.8MiB
2.0M
```

`iec-i` writes the exact names of the units, KiB and MiB. The second line reads a size in KiB, as `du`
and `df` print it without `-h`.

## Usual mistakes

- **`rejecting suffix in input`**: the number already has a unit. Say how to read it with `--from=iec`.
- **`invalid suffix in input`**: `10MB` isn't understood, only `10M`. With `--suffix=B` it is.
- **The result doesn't match the disk's label.** A "1 TB" disk has 1,000,000,000,000 bytes, which is
  932G in steps of 1024.
- **`numfmt` isn't there.** It belongs to GNU coreutils and doesn't exist on a Mac.
