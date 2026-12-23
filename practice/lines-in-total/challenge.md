---
id: lines-in-total
title: Lines in total
kind: drill
level: Easy
topics: [text, pipes]
check: answer
answer_label: Number of orders
expected_answer: "515"
---

## Task

`~/orders` has one file for each month of the year, `2026-01.csv` to `2026-12.csv`. Every file starts
with the same header line, and every line after it is one order:

```
order;date;customer;total
20001;2026-01-02;Priya Raman;48.50
```

How many **orders** are there in all twelve files together? The headers are not orders.

Count only the files that end in `.csv`. The folder also has a note and an old copy of one month.

## Hint 1

Two steps: print all the files without their first line, then count what comes out. Look at what the
first step prints before you count it.

## Hint 2

`tail -n +2` prints a file from its second line on. With several files it also prints a title and an
empty line for each one; the option `-q` (quiet) leaves those out. Then count the lines with `wc -l`.

## Explanation

```sh
tail -q -n +2 ~/orders/*.csv | wc -l
```

`tail -n +2` starts at line 2 of **each** file, so all twelve headers are gone, and `wc -l` counts the
rest.

Every part of it is there for a reason. This is what comes out without it:

| Command | Result | Why |
|---|---|---|
| `wc -l ~/orders/*.csv` | 12 too many | the headers are counted |
| `cat ~/orders/*.csv \| tail -n +2 \| wc -l` | 11 too many | `tail` sees one long text, with one first line |
| `tail -n +2 ~/orders/*.csv \| wc -l` | 23 too many | twelve titles like `==> …/2026-01.csv <==`, and eleven empty lines between the files |

A wrong number looks exactly like a right one. That's why it is worth running the first half of a
pipe on its own, with `| head` at the end, before you count.

`awk` can do the same. `FNR` is the line number within the current file (`NR` goes on counting across
all files):

```sh
awk 'FNR > 1' ~/orders/*.csv | wc -l
```

The pattern `*.csv` matches only names that end in `.csv`, so `2026-11.csv.old` isn't counted.
