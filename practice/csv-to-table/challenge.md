---
id: csv-to-table
title: A readable table
kind: drill
level: Easy
topics: [text]
check: state
---

## Task

`~/stock.csv` is made for programs: the fields are separated by commas and nothing lines up. Priya
wants to print the list.

Save it as a table in `~/stock.txt`. Every column starts at the same position on all lines, and
spaces fill the gaps, like this:

```
Room         Seats  Has
Attic        8      window
Blue lounge  12     sofa
```

- All lines stay, the header too, in the same order.
- The values stay as they are, also those with spaces in them. No commas are left.
- One product has no colour. Its place in the table stays empty.
- Leave `~/stock.csv` unchanged.

## Hint 1

You don't have to count characters. One small command does nothing but line up columns. It only has
to know what separates the fields.

## Hint 2

`column -t` makes a table, by default from words separated by spaces. Its option `-s` names another
separator.

## Explanation

```sh
column -t -s , ~/stock.csv > ~/stock.txt
```

`column -t` first reads everything to find the longest value of each column, then fills the shorter
ones up with spaces. `-s ,` says that a comma separates the fields. Without it, `column` splits at
spaces: `Tea pot` becomes two columns, and the commas stay.

Changing the commas into spaces first (`tr ',' ' '`) has the same problem. Afterwards nobody can
tell which spaces were commas. Changing them into tabs lines up only as long as every value is
shorter than eight characters, because a tab jumps to the next multiple of eight.

`awk` can do it with fixed widths, if you know how long the values are:

```sh
awk -F , '{ printf "%-26s %-12s %-6s %s\n", $1, $2, $3, $4 }' ~/stock.csv
```

`column` is good for reading along at the end of any pipeline, for example
`head ~/stock.csv | column -t -s ,`. It knows nothing about quotes, though: in `"Mug, large",blue`
it splits at the comma inside the quotes. Files like that need a program that really reads CSV.
