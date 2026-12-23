---
title: join
description: Combines the lines of two files that have a value in common, such as an order number or a name.
category: Working with text
keywords: [merge two files by column, match lines, lookup, vlookup, combine by key, inner join, left join]
usage: join [OPTION]... FILE1 FILE2
options:
  - flags: ["-t"]
    arg: CHAR
    text: Use this character between fields instead of spaces.
  - flags: ["-1"]
    arg: FIELD
    text: Compare this field of the first file.
  - flags: ["-2"]
    arg: FIELD
    text: Compare this field of the second file.
  - flags: ["-j"]
    arg: FIELD
    text: Compare this field in both files.
  - flags: ["-a"]
    arg: FILENUM
    text: "Also print lines without a partner from file 1 or file 2."
  - flags: ["-v"]
    arg: FILENUM
    text: "Print only the lines without a partner from file 1 or file 2."
  - flags: ["-o"]
    arg: FORMAT
    text: "Print these fields: 1.2,2.3 is field 2 of the first file and field 3 of the second, 0 the common one, auto all of them."
  - flags: ["-e"]
    arg: TEXT
    text: Print this text where a field is missing (together with -o).
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["--header"]
    text: Take the first line of both files as headings and print them first.
related: [commands/sort, commands/paste, commands/comm, commands/awk]
exercises: []
setup: |
  [ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd
  printf 'C1 Olsen\nC2 Baker\nC3 Li\n' > customers.txt
  printf '1002 C2 240.00\n1005 C2 41.00\n1007 C1 89.50\n1011 C9 9.90\n' > orders.txt
  printf 'sku;name\n17;Desk, oak\n18;Lamp\n' > names.csv
  printf 'sku;stock\n17;0\n18;12\n' > stock.csv
---

## Match two files

One file has the customers, the other the orders, and both have the customer's number. `join` puts the
lines with the same number together.

**Both files must be sorted by the common field.** In the orders it's the second one:

```run
sort -k 2,2 orders.txt > sorted.txt
join -1 1 -2 2 customers.txt sorted.txt
```

```output
C1 Olsen 1007 89.50
C2 Baker 1002 240.00
C2 Baker 1005 41.00
```

`-1 1` means field 1 of the first file, `-2 2` field 2 of the second. When both files have it in the first
column, `join a.txt b.txt` is enough. The common field comes first, then the rest of each line.

Li has no order, and order 1011 has an unknown customer. Neither appears.

## Lines without a partner

`-v 2` prints only the lines of the second file that found none, which is how you find mistakes in
the data:

```run
join -1 1 -2 2 -v 2 customers.txt sorted.txt
```

```output
C9 1011 9.90
```

`-a 1` prints the matches and also the lines of the first file that found no partner. `-e` fills the gaps,
if `-o auto` is there too:

```run
join -1 1 -2 2 -a 1 -o auto -e none customers.txt sorted.txt
```

```output
C1 Olsen 1007 89.50
C2 Baker 1002 240.00
C2 Baker 1005 41.00
C3 Li none none
```

## CSV files with a heading

`-t` sets the separator, and `--header` leaves the first lines out of the comparison:

```run
join -t ';' --header names.csv stock.csv
```

```output
sku;name;stock
17;Desk, oak;0
18;Lamp;12
```

## Without sorted files

`<( )` sorts on the way, without extra files:

```run
join <(sort customers.txt) <(sort -k 2,2 orders.txt | cut -d ' ' -f 2,3)
```

```output
C1 Olsen 89.50
C2 Baker 240.00
C2 Baker 41.00
```

## Usual mistakes

- **`is not sorted`** in the message, or lines are missing: sort both files first, by the field you join
  on. Sort them as text: `sort -n` gives an order that `join` doesn't accept.
- **Sorted, and still an error.** With `join -t ';'`, sort with the same separator: `sort -t ';' -k 1,1`.
  Both must also use the same language settings. In a script, put `export LC_ALL=C` above them.
- **Nothing matches.** Look for what you can't see: a space at the end, a Windows line ending (`cat -A`
  shows it as `^M`), or `017` against `17`. `join` compares text, not numbers.
