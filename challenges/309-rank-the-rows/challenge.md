---
id: rank-the-rows
title: "Sort by a column"
module: clean-export
concept: "Sorting a table by one of its fields"
introduces: ["sort -k"]
reuses: [sort, "sort -nr", head, ">", quoting, "~"]
check: state
---

## Story

The next newsletter opens with last month's best sellers. Wanjiru has exported the sales to
`~/sales.txt`, sorted by product code. This time the fields are separated by `:`, in this order:

```
code:product:sold:price
```

She needs the same table with the best seller at the top.

## Goal

Save the complete lines of `~/sales.txt` to `~/ranking.txt`, ordered by the number **sold**, from
the largest to the smallest. Compare the numbers by their value: 100 is more than 9.

Leave `~/sales.txt` unchanged.

## Hint 1

`sort -nr` ranks by the number at the start of each line. Here that is the product code. `sort`
needs to know which field to look at instead, and how to recognise a field.

## Hint 2

`-t` tells `sort` which character separates the fields, and `-k` (key) which field to compare:
`sort -t ":" -k NUMBER FILE`. Keep the `-n` and `-r` you know, or 9 would beat 100.

## Hint 3

Run `sort -t ":" -k 3 -nr ~/sales.txt > ~/ranking.txt`, then `head -n 5 ~/ranking.txt`. The numbers
sold should go down from 1050.

## Explanation

**`sort -k`** compares lines by one of their fields instead of from the start. Together with **`-t`**
for the separator, it sorts any simple table:

| Part | Means |
|---|---|
| `-t ":"` | fields are separated by `:` |
| `-k 3` | compare from field 3 on |
| `-n` | compare as numbers |
| `-r` | largest first |

The whole line moves along, so each product keeps its code and price.

Leaving something out gives a list that looks sorted but isn't what you wanted:

- **Without `-n`**, the digits are compared as text, from left to right. Then `9` comes above `100`,
  because the character 9 is higher than the character 1.
- **Without `-t`**, `sort` splits lines at spaces. The third field of the tea towels is then the word
  `pack`, and the umbrella has no third field at all.

`cut` and `sort` name the same things differently: the separator is `-d` for one and `-t` for the
other, the field `-f` and `-k`. Nearly everyone mixes them up now and then. `sort --help` has the
answer.

Strictly speaking, `-k 3` means "from field 3 to the end of the line". With `-n` that makes no
difference, because the number ends at the next `:`. When you sort by a text field, write
`-k 2,2`: from field 2 up to and including field 2.
