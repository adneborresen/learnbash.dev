---
id: stock-report
title: "Review: stock report"
module: data-in-bash
concept: "Review: records, lists, lookups and neat output"
introduces: []
reuses: ["declare -A", IFS, while read, arrays, "+=", "${ :-}", printf, bc, "$@", exit, chmod]
check: state
edit: [stock-report.sh]
other_ways:
  search-for-each-item: "No tables, but a search in the file for every item. That's fine for a few items, and slower for many."
---

## Story

Hotels and restaurants send Elif long lists of what they'd like to buy. Before she answers, she looks
up each item: how many are there, and what are they worth? She needs a script for it. The stock is in
`~/stock.txt`, with an item, its number and the price of one piece on each line:

```
Enamel mug;120;8.50
Tea tray;;14.00
```

If an item has run out, the number is sometimes left empty, as for the tea tray.

## Goal

Write `~/stock-report.sh`. It gets any number of items as arguments and reports on them in that order:

```sh
./stock-report.sh "Enamel mug" Sofa "Tea tray" Kettle Lamp
```

```
Enamel mug             120
Tea tray                 0
Kettle                   7
Total value: 1299.30 EUR
Not in the list: 2
- Sofa
- Lamp
```

- **One line per item:** the name, 20 characters wide, then a space, then the number, 5 characters wide
  with the spaces in front. An empty number is a 0.
- **The total value:** number times price of all these items, added up exactly, with two decimals.
- **Items that aren't in `~/stock.txt`:** how many there were, and below that their names in the order
  they were given. An item only counts if the whole name is the same: `Kettle` isn't `Kettle, copper`.
  If every item was found, this part is left out completely.
- **The exit status** is 0 if every item was found, otherwise 1.

The check uses another stock list. Leave `~/stock.txt` as it is.

## Hint 1

Read the whole stock list first and store it so that you can ask for an item by its name: once for the
number, once for the price. Try that part alone before you go on.

## Hint 2

The unknown items come last, and their number comes before their names. So remember them while you go
through the arguments, and report them at the end. The total grows in the same loop.

## Hint 3

Try the awkward cases: a name with spaces, an item with an empty number, a name that is only the
beginning of another one, and a request in which everything is found. Look at the exit status after the
last two.

## Explanation

The script is long, but each part of it is one of the small tools from this part. This is one way to put
them together:

```sh
declare -A count price
while IFS=";" read -r item number each; do
  count[$item]=${number:-0}
  price[$item]=$each
done < ~/stock.txt
```

Two lookup tables, filled from a file. The default matters twice. `bc` can't calculate with an empty
number, and for the tea tray, the question "is there an entry?" would get the wrong answer.

```sh
total=0
unknown=()
for item in "$@"; do
  if [[ -z ${count[$item]} ]]; then
    unknown+=("$item")
  else
    printf '%-20s %5d\n' "$item" "${count[$item]}"
    total=$(echo "$total + ${count[$item]} * ${price[$item]}" | bc)
  fi
done
```

One loop does three jobs: it prints what it can print at once, adds up what is needed later, and collects
what goes wrong. After it, the total and the list of unknown items are complete.

```sh
printf 'Total value: %.2f EUR\n' "$total"
```

`bc` prints a plain `0` if there was nothing to add up. With `%.2f`, that becomes `0.00`, and all other
totals stay as they are.

You could also search the file with `grep "^$item;"` for each item. That is a good solution for a few
items. With hundreds, it starts hundreds of programs, while the tables are read once and then answer at
once. And `grep` takes a `.` or a `*` in a name as a pattern.

If your script looks different and passes, it is just as right. When you need to change it in half a
year, you'll be glad about names such as `unknown`, and about each part doing one thing.
