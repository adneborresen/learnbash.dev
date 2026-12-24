---
id: clean-handover
title: "Review: deliver a clean export"
module: clean-export
concept: "Review: cleaning a text table"
introduces: []
reuses: ["tail -n +", "^ $", "grep -v", "sed s", "sort -u", "sort -k", "sort -nr", cut, tr, "|", ">", mkdir, quoting, "~"]
check: state
---

## Story

On Monday the shop switches to a new system. It reads the products from a file, and it is strict:
one line it doesn't understand, and the whole import stops. The export of the old system,
`~/export.txt`, isn't ready for that.

Its fields are separated by `;`, in this order:

```
code;name;category;brand;stock
```

## Goal

Create the folder `~/new-shop` with two files, and leave `~/export.txt` unchanged.

`products.txt` has the products as complete lines:

- without the header line and without the remarks, which start with `#`
- with the category `Kitchenware` renamed to `Kitchen`; product names stay as they are
- each product once
- ordered by stock, from the largest number to the smallest

`brands.txt` has the name of every brand once, in capitals, one per line, in alphabetical order.

## Hint 1

Take one requirement at a time and look at the result after each step. You may save steps in extra
files or connect them, whichever you find easier. The second file is easier to make from the clean
products than from the raw export.

## Hint 2

The order of the steps matters. Lines that differ only in the old and the new category become equal
once the category is corrected, and brands that differ only in capitals become equal once they are
all in capitals. Remove repeats after that, not before.

## Hint 3

Check your files against this. There are 23 products: the plant pot comes first, with a stock of 205,
and the rolling pin last, with 7. The Kitchenware rack still has its name, and the soap dish #2 is
still there. There are 6 brands.

## Explanation

This review puts the tools of this part in a row. One way to do it, with one step per line:

```sh
tail -n +2 ~/export.txt |
  grep -v '^#' |
  sed 's/;Kitchenware;/;Kitchen;/' |
  sort -u |
  sort -t ";" -k 5 -nr > ~/new-shop/products.txt
```

(A line that ends in `|` isn't finished, so Bash reads on. Long pipelines are easier to read this
way.)

Most clean-ups follow the same order:

| Step | Here |
|---|---|
| 1. Leave out what isn't data | the header, the remarks |
| 2. Make equal things look equal | one name for the category, one way to write a brand |
| 3. Remove the repeats | now that they really are equal |
| 4. Put it in order | by stock, as numbers |

If steps 2 and 3 change places, the pepper mill is in the result twice: once it came with the old
category, once with the new one, and at that moment the two lines were still different.

Including the separators in `;Kitchenware;` makes sure that only the complete field changes. The
product called Kitchenware rack has the same word at the start of its name, but a space after it.

Build a long pipeline from left to right: run the first step alone, look at the output, add the
next. When the result is wrong, you know which step did it. And because the export itself never
changes, you can always start again.
