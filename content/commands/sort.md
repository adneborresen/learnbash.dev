---
title: sort
description: Puts lines in order - alphabetically, by number, by size or by any column.
category: Working with text
keywords: [order lines, alphabetical order, sort by column, sort numbers, sort by size, remove duplicates, sort numerically, sort by second column]
usage: sort [OPTION]... [FILE]...
options:
  - flags: ["-n", "--numeric-sort"]
    text: Compare numbers by their value, so 9 comes before 10.
  - flags: ["-r", "--reverse"]
    text: Turn the order round, largest or last first.
  - flags: ["-k", "--key"]
    arg: KEY
    text: "Sort by a part of the line: 2,2 is the second field, 2 from there to the end of the line, 2,2n the second field as a number."
  - flags: ["-t", "--field-separator"]
    arg: CHAR
    text: Use this character between fields instead of spaces.
  - flags: ["-u", "--unique"]
    text: Print equal lines only once. With -k, lines with the same key count as equal.
  - flags: ["-h", "--human-numeric-sort"]
    text: Compare sizes such as 900K, 2M and 1G.
  - flags: ["-V", "--version-sort"]
    text: Compare version numbers, so 1.10 comes after 1.9.
  - flags: ["-M", "--month-sort"]
    text: Compare names of months (JAN to DEC).
  - flags: ["-g", "--general-numeric-sort"]
    text: Compare numbers written like 1.5e3 as well (slower than -n).
  - flags: ["-f", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-b", "--ignore-leading-blanks"]
    text: Ignore spaces at the start of the line or field.
  - flags: ["-o", "--output"]
    arg: FILE
    text: Write the result to this file. It may be the file that is sorted.
  - flags: ["-R", "--random-sort"]
    text: Put the lines in random order, but keep equal lines together.
  - flags: ["-s", "--stable"]
    text: Keep lines with equal keys in their original order.
  - flags: ["-c", "--check"]
    text: Sort nothing, only check whether the lines are in order.
  - flags: ["-m", "--merge"]
    text: Combine files that are already sorted.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines, for names from find -print0.
related: [commands/uniq, commands/cut, commands/shuf, commands/awk, syntax/pipe]
exercises: [put-lines-in-order, top-visitor, rank-the-rows, one-entry-each, longest-line, slowest-requests]
setup: |
  printf '%s\n' plum Fig apple fig pear > fruit.txt
  printf '%s\n' 100 9 25 1000 > numbers.txt
  cat > orders.csv <<'XSETUPX'
  order,customer,items,total
  1007,Olsen,2,89.50
  1002,Baker,10,240.00
  1011,Adams,1,9.90
  1005,Baker,3,41.00
  XSETUPX
  printf 'web-1.9\nweb-1.10\nweb-1.2\n' > releases.txt
---

## Sort lines

```run
sort fruit.txt
```

```output
Fig
apple
fig
pear
plum
```

`sort` prints the lines in order; the file stays as it was. Here capital letters come before small
ones. `-f` ignores the difference, `-r` turns the order round, and `-u` leaves out repeated lines.

The order depends on the language settings. Many systems sort like a dictionary (`apple fig Fig pear`).
`LC_ALL=C sort` gives the order shown above everywhere, which is what a script should ask for.

## Sort numbers

Without `-n`, `sort` compares character by character, and `100` comes before `9`:

```run
sort numbers.txt
sort -n numbers.txt
```

```output
100
1000
25
9
9
25
100
1000
```

`sort -rn` puts the largest first. For sizes with a unit (`4.0K`, `2M`, `1G`) use `-h`, for example to
list the largest folders: `du -sh * | sort -rh`. Dates need no option if they are written as
`2026-05-04`.

## Sort by a column

`-k` chooses the field, `-t` says what is between the fields. The fourth field, as a number, largest
first:

```run
tail -n +2 orders.csv | sort -t , -k 4,4nr
```

```output
1002,Baker,10,240.00
1007,Olsen,2,89.50
1005,Baker,3,41.00
1011,Adams,1,9.90
```

`4,4` means "from field 4 to field 4". Without `-t`, fields are separated by spaces. The letters behind
the numbers are options for this field only.

With several `-k`, the later ones decide between equal lines. By customer, then by total:

```run
tail -n +2 orders.csv | sort -t , -k 2,2 -k 4,4n
```

```output
1011,Adams,1,9.90
1005,Baker,3,41.00
1002,Baker,10,240.00
1007,Olsen,2,89.50
```

## Keep the header at the top

Save the first line, then add the rest in order:

```run
head -n 1 orders.csv > sorted.csv
tail -n +2 orders.csv | sort -t , -k 2,2 >> sorted.csv
head -n 2 sorted.csv
```

```output
order,customer,items,total
1011,Adams,1,9.90
```

## Count and rank

Sorted lines are what `uniq` needs. This is the classic way to find what occurs most often:

```run
tail -n +2 orders.csv | cut -d , -f 2 | sort | uniq -c | sort -rn
```

```output
      2 Baker
      1 Olsen
      1 Adams
```

## Version numbers

```run
sort -V releases.txt
```

```output
web-1.2
web-1.9
web-1.10
```

## Sort a file in place

`-o` writes to a file, and that may be the same one:

```run
sort -n -o numbers.txt numbers.txt
head -n 1 numbers.txt
```

```output
9
```

## Usual mistakes

- **`sort list.txt > list.txt` leaves an empty file.** The shell empties the file before `sort` can read
  it. Use `sort -o list.txt list.txt`.
- **`-k 2` instead of `-k 2,2`** sorts by everything from field 2 to the end of the line. With one key
  that is rarely noticed, with several the later ones hardly ever count.
- **Columns lined up with several spaces.** Without `-t`, the spaces in front of a field belong to it, and
  they count when you sort text. Add `b` to leave them out: `sort -k 2b,2`.
- **`-n` on text.** Lines that don't start with a number count as 0 and end up together at the top.
- **A comma in the numbers.** `1,250` counts as 1 with `-n` here. Remove the commas first, with
  `tr -d ,`.
- **`sort -R` to pick at random** keeps equal lines together. `shuf` really mixes.
