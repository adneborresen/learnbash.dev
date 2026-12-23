---
id: only-in-the-first
title: Only in the first
kind: drill
level: Easy
topics: [text]
check: state
---

## Task

Two lists of product codes, one code per line, in no particular order:

- `~/website.txt`: what the shop offers on its website
- `~/warehouse.txt`: what is really on the shelves

Save the codes that are on the website but **not** in the warehouse to `~/sold-out.txt`, one per
line, in any order. Leave both lists unchanged.

A code only counts as the same when all of it is the same: `XY-7` and `XY-70` are two products.

For example, with `A-1`, `B-2`, `C-3` on the website and `C-3`, `D-4`, `A-1` in the warehouse, the
result would be the single line `B-2`.

## Hint 1

You know a command that compares two **sorted** lists and separates the lines into three groups. One
of these groups is what you want.

## Hint 2

`comm` prints three columns: only in the first list, only in the second, in both. The options `-1`,
`-2` and `-3` each hide one of them. `<(sort FILE)` gives it a sorted list without an extra file.

## Explanation

```sh
comm -23 <(sort ~/website.txt) <(sort ~/warehouse.txt) > ~/sold-out.txt
```

The numbers say what to leave out: `-2` hides what only the warehouse has, `-3` hides what both have.
What remains is column 1, the lines that are only in the first list. The order of the two files
matters, of course: turned round, you get products nobody can buy.

Both lists must be sorted. If they aren't, `comm` prints `file 1 is not in sorted order`, and a wrong
result with it.

`grep` can take one list as things to search for (`-f`) and print the lines of the other that don't
match (`-v`):

```sh
grep -vxFf ~/warehouse.txt ~/website.txt > ~/sold-out.txt
```

This keeps the order of the website's list. But without the two options in the middle it loses
products, silently:

- Without `-x`, a code also matches inside a longer one. `LM-41` is in the warehouse, so `LM-410`
  would be crossed off as well.
- Without `-F`, each code is a pattern, where a dot stands for any character. `PA-1.5` would also
  cross off `PA-125`.

`sort website.txt warehouse.txt | uniq -u` looks tempting, too. It prints the lines that occur only
once, but those can come from either list.
