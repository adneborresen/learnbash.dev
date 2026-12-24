---
id: the-big-ones
title: The big ones
module: many-files
concept: "Finding files by their size"
introduces: ["find -size"]
reuses: ["find -type", find, ">", wc]
check: state
---

## Story

The shop's tax adviser has a new website for receipts. It only takes scans that are **smaller than
1 MiB**, and Baris has scanned four months of receipts with whatever settings the scanner had that
day. Before he uploads them one by one and waits for error messages, he wants to know which ones will
work and which ones he has to scan again.

## Goal

There are 24 receipts in `~/receipts` and the folders in it. Write two lists, with the path of one
file per line and in any order:

- `~/too-big.txt`: every file that is **larger** than 1 MiB
- `~/ready.txt`: every file that is **smaller** than 1 MiB

1 MiB is 1024 KiB, or 1,048,576 bytes. None of the scans has exactly that size, so each of the 24
belongs in one of the two lists. Count the lines when you think you have finished.

## Hint 1

`find` has tests for more than names and kinds. It can also compare the size of each file with a size
you give it. Look at the result on the screen first, and send it to a file when it is right.

## Hint 2

The test is `-size`. A `+` before the number means more than, a `-` less than. The letter after it is
the unit: `k` for KiB, `M` for MiB. So `-size +5M` finds files larger than 5 MiB.

For "less than", use the smaller unit. `find` rounds every size **up** to whole units before it
compares, so in `M` even a tiny file counts as 1.

## Hint 3

```sh
find ~/receipts -type f -size +1M > ~/too-big.txt
```

For the other list, write 1 MiB in KiB: `-size -1024k`. Then compare with
`wc -l ~/too-big.txt ~/ready.txt`: 24 lines in total.

## Explanation

**`-size`** compares the size of a file with a number and a unit:

| Test | Finds |
|---|---|
| `-size +10M` | more than 10 MiB |
| `-size -500k` | less than 500 KiB |
| `-size 0` | empty files |
| `-size -2000c` | less than 2000 bytes (`c` is for bytes) |

The usual units are `c`, `k` (1024 bytes), `M` (1024 KiB) and `G` (1024 MiB). Don't leave the unit out:
a plain number counts blocks of 512 bytes, which is hardly ever what you mean.

The surprise is the rounding. `find` first turns the size into **whole units, always rounded up**,
and then compares:

| Real size | Counted in `M` | Counted in `k` |
|---|---|---|
| 61,000 bytes | 1 | 60 |
| 1,040,000 bytes | 1 | 1016 |
| 1,060,000 bytes | 2 | 1036 |

"More than" isn't affected. A file that is only a little larger than 1 MiB counts as 2, and 2 is more
than 1. But `-size -1M` means "less than 1 whole unit", which is 0, and only an empty file has that.
So the list stays empty, and there is no error message to warn you. The smaller the unit, the less the
rounding matters: `-size -1024k` finds everything up to 1023 KiB. If you need it exact to the byte,
write `-size -1048576c`.

`-size +1.5M` isn't allowed: the number must be a whole one. Write `-size +1536k` instead.

To see sizes in a readable form next to the names, use `ls -lh`. The `h` stands for "human-readable",
so 1900000 becomes `1.9M`.
