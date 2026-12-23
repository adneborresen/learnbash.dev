---
id: spot-the-change
title: "What changed?"
module: clean-export
concept: "Comparing two versions of a file with diff"
introduces: [diff]
reuses: [cat, "~"]
check: answer
answer_label: "Price in April"
expected_answer: "43.50"
---

## Story

The shop exports its price list every month. A customer in Lyon writes that one product costs more
than last month, but nobody remembers changing a price. Two exports are still there:
`~/prices/march.txt` and `~/prices/april.txt`.

Each line has a product code, a name and a price, separated by `;`.

## Goal

Exactly one product has a different price in the two lists. Find it and enter its price in
**April**.

April's list also has a new product. That one is meant to be there.

## Hint 1

Reading forty lines twice is slow, and swapped digits are easy to miss. Let the computer compare
the two files and show you only the lines that differ.

## Hint 2

`diff OLD NEW` compares two files line by line. A line that starts with `<` is from the first
file you named, a line that starts with `>` from the second.

## Hint 3

Run `diff ~/prices/march.txt ~/prices/april.txt`. One product appears twice in the output, once
with `<` and once with `>`. March was named first, so April's price is on the line with `>`.

## Explanation

**`diff`** compares two files and prints only what is different:

```
$ diff ~/prices/march.txt ~/prices/april.txt
24c24
< LM-410;Desk lamp, white;34.50
---
> LM-410;Desk lamp, white;43.50
34a35
> OF-521;Desk planner;18.90
```

Read it as instructions for turning the first file into the second. The line above each
difference says where it is, with one letter for what happened:

| Notation | Meaning |
|---|---|
| `24c24` | line 24 was **changed** |
| `34a35` | after line 34, a line was **added**: line 35 of the second file |
| `7d6` | line 7 was **deleted** |

`<` always means "from the first file" and `>` "from the second". They do not mean old and new:
`diff` doesn't know which file is older. If you name them the other way round, the signs swap as
well. That is the usual mistake here, and it gives you March's price. Make it a habit to write the old
file first.

Two more things worth knowing:

- No output means the files are the same.
- `diff -u OLD NEW` shows the same differences with a few lines around them, marked `-` and `+`.
  You will meet that format wherever people discuss changes to text.
