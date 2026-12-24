---
id: unique-in-order
title: Once, in order
kind: drill
level: Medium
topics: [awk, text]
check: state
---

## Task

The scanner at the loading ramp writes a line to `~/scans.txt` each time it beeps. Some parcels were
scanned several times: directly one after the other, or again much later.

Save every parcel **once** to `~/parcels.txt`, in the order in which each one was scanned for the
**first** time, one per line. Leave `~/scans.txt` unchanged.

For example, if the scanner wrote `P-7`, `P-3`, `P-3`, `P-7`, `P-5`, the result would be

```
P-7
P-3
P-5
```

## Hint 1

The usual ways to remove repeated lines either sort the list or only look at neighbouring lines. Here
something has to remember which lines it has already seen, while the list goes past.

## Hint 2

An `awk` array can be that memory: `seen[$0]` is empty the first time a line comes along. If you
count it up every time, `seen[$0]++` is 0 for the first one and more for all the others. Only a 0
should print the line, and `!` in front turns "0" into "yes".

## Explanation

```sh
awk '!seen[$0]++' ~/scans.txt > ~/parcels.txt
```

`$0` is the whole line, and `seen` an array with one counter for each different line. For every line,
three things happen:

1. `seen[$0]` is looked up: nothing yet (which counts as 0) the first time, 1 or more later.
2. `!` turns that round. For 0 the condition is true, for anything else it is false.
3. `++` adds one to the counter, after its value has been used.

A condition without `{ … }` prints the line when it is true. So each line is printed the first time,
and never again.

The commands you might try first do something else:

| Command | What happens |
|---|---|
| `sort -u` | every parcel once, but in alphabetical order |
| `uniq` | keeps the order, but removes only repeats directly below each other |
| `sort \| uniq` | the same as `sort -u` |

Without `awk` it takes three steps: number the lines, keep the first of each parcel, and put them
back in order. `sort -u` with a key (`-k`) keeps the first line of those with an equal key.

```sh
cat -n ~/scans.txt | sort -uk2 | sort -n | cut -f 2 > ~/parcels.txt
```
