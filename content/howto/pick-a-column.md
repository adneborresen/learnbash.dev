---
title: How do I print only one column?
description: "Pick one column out of a text or a command's output: awk for columns separated by spaces, cut for a comma or another sign."
category: Programs and the machine
keywords: [get second column, awk print column, extract column, nth field, last column, cut columns, one field from output, parse command output, print all but first column]
related: [commands/awk, commands/cut, howto/sum-a-column, howto/split-text-at-a-comma, syntax/read-lines]
exercises: [pick-a-word, pick-a-field, csv-column]
setup: |
  cat > parcels.txt <<'XSETUPX'
  1007   Oslo     2.4   on the way
  1012   Leeds   11.0   delivered
  1015   Bergen   0.8   at the post office
  XSETUPX
  cat > orders.csv <<'XSETUPX'
  order,customer,total
  1007,Olsen,89.50
  1012,Baker,240.00
  XSETUPX
---

```run
awk '{ print $2 }' parcels.txt
```

```output
Oslo
Leeds
Bergen
```

`awk` splits each line at the spaces, however many there are. `$2` is the second column. At the end of a pipe it does the same
with the output of a command: `ps aux | awk '{ print $2 }'` prints all process IDs. `NR > 1 { print $2 }` leaves out the heading.

## Separated by a comma or another sign

`cut` is made for that. `-d` is the sign between the columns, `-f` the column:

```run
cut -d , -f 2 orders.csv
```

```output
customer
Olsen
Baker
```

If values contain the comma themselves, inside quotes, [use a tool that knows CSV](/guides/read-csv-and-json/).

## The last column, several, or another order

`$NF` is the last one. A comma in `print` puts a space between two:

```run
awk '{ print $3, $1 }' parcels.txt
awk -F , '{ print $NF }' orders.csv
```

```output
2.4 1007
11.0 1012
0.8 1015
total
89.50
240.00
```

`-F ,` lets `awk` split at commas.

## Everything from the fourth column on

Empty the ones before, then print the line without the spaces that are left at the start:

```run
awk '{ $1 = $2 = $3 = ""; print substr($0, 4) }' parcels.txt
```

```output
on the way
delivered
at the post office
```

## By the name in the heading

Then it doesn't matter if somebody adds a column:

```run
awk -F , -v name=total '
  NR == 1 { for (i = 1; i <= NF; i++) if ($i == name) col = i; next }
  { print $col }' orders.csv
```

```output
89.50
240.00
```

## Usual mistakes

- **`cut -d ' ' -f 2` prints empty lines.** For `cut`, every single space starts a new column. Use `awk`.
- **The whole line appears.** The program is in double quotes, so the shell replaces `$2` before `awk` sees it. Use single
  quotes.
- **One `awk` for each value in a loop.** Let `read` split the line instead: `while read -r number town rest; do`. See
  [reading lines](/syntax/read-lines/).
- **Some lines have the wrong value.** An empty column shifts all the others to the left. If the columns have a fixed place, cut
  by position: `cut -c 8-14`.
