---
title: column
description: Lines up text in neat columns, for example the output of a command or a CSV file.
category: Working with text
keywords: [align columns, format table, pretty print csv, tabulate, columns in terminal, print a table]
usage: column [OPTION]... [FILE]...
options:
  - flags: ["-t", "--table"]
    text: Line up the fields of all lines as a table.
  - flags: ["-s", "--separator"]
    arg: CHARS
    text: Split the lines at these characters instead of spaces.
  - flags: ["-o", "--output-separator"]
    arg: TEXT
    text: Print this text between the columns instead of two spaces.
  - flags: ["-R", "--table-right"]
    arg: COLUMNS
    text: Align these columns to the right, which suits numbers.
  - flags: ["-N", "--table-columns"]
    arg: NAMES
    text: Print these names as a heading, separated by commas.
  - flags: ["-H", "--table-hide"]
    arg: COLUMNS
    text: Leave out these columns.
  - flags: ["-O", "--table-order"]
    arg: COLUMNS
    text: Print the columns in this order.
  - flags: ["-l", "--table-columns-limit"]
    arg: NUM
    text: Make at most this many columns; the last one keeps the rest of the line.
  - flags: ["-J", "--json"]
    text: Print JSON instead of a table (needs names from -N).
  - flags: ["-c", "--output-width"]
    arg: NUM
    text: Assume that the screen is this many characters wide.
  - flags: ["-x", "--fillrows"]
    text: Without -t, fill the rows first instead of the columns.
related: [commands/printf, commands/paste, commands/cut, commands/awk]
exercises: [csv-to-table]
setup: |
  cat > stock.csv <<'XSETUPX'
  name,stock,price
  desk lamp,12,24.90
  chair,3,45.50
  oak desk,104,1180.00
  XSETUPX
  printf '%s\n' lamp desk chair sofa shelf table stool mirror > items.txt
---

## Turn text into a table

`-t` lines up the columns, `-s` says what separates them in the input:

```run
column -t -s , stock.csv
```

```output
name       stock  price
desk lamp  12     24.90
chair      3      45.50
oak desk   104    1180.00
```

Without `-s`, columns are split at spaces and tabs. That suits the output of many commands, for example
`mount | column -t`.

## Numbers to the right

Give the number of the columns, or their names if you set them with `-N`:

```run
column -t -s , -R 2,3 stock.csv
```

```output
name       stock    price
desk lamp     12    24.90
chair          3    45.50
oak desk     104  1180.00
```

## A line between the columns

```run
column -t -s , -o ' | ' stock.csv
```

```output
name      | stock | price
desk lamp | 12    | 24.90
chair     | 3     | 45.50
oak desk  | 104   | 1180.00
```

## Add a heading

`-N` names the columns, for input that has no heading:

```run
tail -n +2 stock.csv | column -t -s , -N ITEM,STOCK,PRICE -H PRICE
```

```output
ITEM       STOCK
desk lamp  12
chair      3
oak desk   104
```

With `-J` instead of `-t`, the same names give JSON.

## A long list in several columns

Without `-t`, `column` fills the width of the screen, like `ls`:

```run
column -c 40 items.txt
```

```output
lamp	chair	shelf	stool
desk	sofa	table	mirror
```

## On other systems

`-t`, `-s`, `-c` and `-x` exist nearly everywhere. The options with names, `-N`, `-R`, `-H`, `-o` and `-J`, need
the version of current Linux systems. A Mac doesn't have them, nor do Ubuntu 20.04, Debian 10 and older
releases. `awk` does the same everywhere:
`awk -F , '{ printf "%-10s %5s\n", $1, $2 }' stock.csv`.

## Usual mistakes

- **Empty values move the rest to the left.** This depends on the version; on a Mac, two commas in a row
  count as one. The version here keeps the empty column.
- **A comma inside quotes** also starts a new column. `column` knows nothing about CSV quotes.
- **Using the result as data.** The added spaces are for people. Let other programs read the original
  file.
