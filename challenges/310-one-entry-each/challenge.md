---
id: one-entry-each
title: "One entry each"
module: clean-export
concept: "Every value once with sort -u"
introduces: ["sort -u"]
reuses: [sort, cut, "|", ">", cat, "~"]
check: state
---

## Story

The shop moves to a new address in January, and every supplier should get a letter about it.
Last time, somebody made the list by hand: one supplier got three letters, and another none.

`~/purchases.txt` has everything the shop has bought since July. The fields are separated by `,`
and there is no header line:

```
date,supplier,item,amount
```

## Goal

Make `~/suppliers.txt`: the name of every supplier **once**, one per line, in alphabetical order,
and nothing else on the lines.

Leave `~/purchases.txt` unchanged.

## Hint 1

Two steps. First get only the names, one for every purchase. Then reduce that list so that each
name is left once.

## Hint 2

You know `cut` for the first step. For the second, `sort` has an option: `sort -u` (unique) sorts
and prints lines that are equal only once. Connect the two with a pipe.

## Hint 3

Run `cut -d "," -f 2 ~/purchases.txt | sort -u > ~/suppliers.txt`, then read the result with
`cat ~/suppliers.txt`.

## Explanation

**`sort -u`** answers the question "which different values are there?". It sorts the lines and keeps
one of each.

You now have three ways to look at repeated lines, for three different questions:

| Command | Answers |
|---|---|
| `sort` | which lines are there, repeats included? |
| `sort -u` | which **different** lines are there? |
| `sort \| uniq -c` | how often is each line there? |

`uniq` on its own also removes repeats, but only when they are next to each other. In this file,
Oda Ceramics comes back every few weeks, so `cut … | uniq` would still list it four times.
`sort | uniq` does the same as `sort -u`.

The order of the steps matters. `sort -u ~/purchases.txt` removes nothing, because no two complete
lines are equal: the dates differ. Only after `cut` are the lines equal. Reduce first, then remove
the repeats.

"Equal" means equal to the last character. `Berg & Sons` and `berg & sons`, or a name with a space
after it, would stay two entries. If a list like this has near-doubles in it, clean the text first,
for example with `tr` or `sed`.
