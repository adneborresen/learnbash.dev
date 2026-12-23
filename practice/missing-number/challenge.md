---
id: missing-number
title: The missing number
kind: drill
level: Medium
topics: [text, pipes]
check: answer
answer_label: Invoice number
expected_answer: "1014"
---

## Task

Invoices are numbered one after the other, without gaps. `~/invoices.txt` should have all of
December's, one per line, but exactly one is missing:

```
number;date;customer;amount
```

The lines are ordered by customer, not by number, and there is no header line. Which number between
the smallest and the largest is **missing**?

For example, if the file had the numbers 98, 101, 99 and 102, the answer would be `100`.

## Hint 1

Take only the numbers, and find the smallest and the largest one. Then make a list of all the numbers
there should be, and compare the two lists.

## Hint 2

`seq FIRST LAST` prints every number from FIRST to LAST. `comm -13 LIST1 LIST2` prints the lines that
are only in the second list. Both lists must be sorted with a plain `sort`, and `<(COMMAND)` lets you
use a command's output in the place of a file.

## Explanation

First the two ends, then the comparison:

```sh
cut -d ';' -f 1 ~/invoices.txt | sort -n | sed -n '1p;$p'
comm -13 <(cut -d ';' -f 1 ~/invoices.txt | sort) <(seq 987 1043 | sort)
```

`seq` writes the list that should be there. `comm` compares two sorted lists: column 1 is what only
the first has, column 2 what only the second has, column 3 what both have. `-13` hides columns 1 and
3, so the number that is only in the complete list remains.

`sort` is used in two ways here. For the smallest and largest number you need `sort -n`, because as
text `1043` comes before `987`. `comm`, on the other hand, compares lines as text and wants both lists
in plain `sort` order.

Two shortcuts lead nowhere in this file:

- **Counting.** From 987 to 1043 there are 57 numbers, and the file has 57 lines. Nothing seems to be
  missing, because invoice 1031 is in there twice.
- **Searching for a number you suspect.** `grep 1014` does find something: an invoice of 1014.00.

`awk` can look for the gap in the sorted numbers, and doesn't need to know the ends:

```sh
cut -d ';' -f 1 ~/invoices.txt | sort -n | awk 'NR > 1 && $1 > last + 1 { print last + 1 } { last = $1 }'
```

It compares each number with the one before. If the step is larger than one, something is missing in
between. (If several numbers in a row were missing, it would name only the first.)
