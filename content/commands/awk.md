---
title: awk
description: Works with columns - prints them, filters rows by their values, and adds up or counts per group.
category: Working with text
keywords: [print column, sum a column, filter rows, columns, csv, group by, average, gawk, table, multiple delimiters, several separators]
usage: awk [OPTION]... 'PROGRAM' [FILE]...
options:
  - flags: ["-F", "--field-separator"]
    arg: CHAR
    text: "Split lines into columns at this text instead of spaces, such as -F , or -F ': '."
  - flags: ["-v", "--assign"]
    arg: NAME=VALUE
    text: Give the awk program a variable, for example the value of a shell variable.
  - flags: ["-f", "--file"]
    arg: FILE
    text: Read the awk program from this file.
  - flags: ["-k", "--csv"]
    text: "Read CSV files, with values in quotes that may contain commas (GNU awk 5.3 or newer)."
related: [commands/cut, commands/sed, commands/sort, commands/uniq, guides/read-csv-and-json, guides/which-text-tool]
exercises: [pick-a-word, rows-that-match, add-it-up, totals-per-name, average-per-shop, between-two-marks, last-word, longest-line, status-codes, sum-a-column, unique-in-order]
setup: |
  cat > sales.txt <<'XSETUPX'
  date       city   item  qty price
  2026-05-04 Oslo   lamp    2 24.90
  2026-05-04 Leeds  desk    1 180.00
  2026-05-05 Oslo   chair   4 45.50
  2026-05-06 Bergen lamp    1 24.90
  2026-05-06 Oslo   desk    2 175.00
  XSETUPX
  printf 'lamp,12\nchair,3\ndesk,0\n' > stock.csv
  printf 'sku,name,price\n17,"Desk, oak",180\n18,Lamp,24.90\n' > quoted.csv
  printf '%s\n' '10.0.0.5 /lamp 200' '10.0.0.9 /desk 404' '10.0.0.5 /desk 404' '10.0.0.5 / 200' > access.log
---

## Print a column

`awk` splits every line into fields at the spaces, however many there are. `$1` is the first field, `$2`
the second, `$NF` the last, and `$0` the whole line.

```run
awk '{ print $2, $NF }' sales.txt
```

```output
city price
Oslo 24.90
Leeds 180.00
Oslo 45.50
Bergen 24.90
Oslo 175.00
```

The program goes in **single** quotes, so that the shell leaves the `$` alone. The comma in `print` puts
a space between the values. It works on the output of other commands just as well:
`df -h | awk '{ print $5, $6 }'` shows how full each file system is.

## Another separator

```run
awk -F , '{ print $2, $1 }' stock.csv
```

```output
12 lamp
3 chair
0 desk
```

`-F :` is right for `/etc/passwd`, `-F '\t'` for files with tabs. If there are several separators, put them in brackets:

```run
echo 'oslo:12,5' | awk -F '[:,]' '{ print $1, $3 }'
```

```output
oslo 5
```

## Only certain rows

Put a condition in front of the braces. Without braces, `awk` prints the whole line:

```run
awk '$4 >= 2 && $2 == "Oslo"' sales.txt
```

```output
2026-05-04 Oslo   lamp    2 24.90
2026-05-05 Oslo   chair   4 45.50
2026-05-06 Oslo   desk    2 175.00
```

`NR` is the number of the line, so `NR > 1` skips the header. A pattern between slashes is searched
for like with `grep`, and `~` searches one field only:

```run
awk 'NR > 1 && $3 ~ /^(lamp|desk)$/ { print NR, $2, $3 }' sales.txt
```

```output
2 Oslo lamp
3 Leeds desk
5 Bergen lamp
6 Oslo desk
```

## Add up a column

Variables start at 0, and what is behind `END` runs after the last line:

```run
awk 'NR > 1 { sum += $4 * $5 } END { print sum }' sales.txt
awk 'NR > 1 { sum += $5; n++ } END { print sum / n }' sales.txt
```

```output
786.7
90.06
```

The first line is the total turnover, the second the average price.

## Totals per group

`sum[$2]` is a separate total for each value of the second column. At the end, a loop prints them all:

```run
awk 'NR > 1 { sum[$2] += $4 * $5 }
     END { for (city in sum) print city, sum[city] }' sales.txt | sort
```

```output
Bergen 24.9
Leeds 180
Oslo 581.8
```

The loop has no fixed order, so sort the result. `count[$2]++` counts the lines per value instead.

## Tidy output

`printf` sets the width and the decimals: `%-8s` is text in 8 columns, `%8.2f` a number in 8 columns
with 2 decimals. It needs its own `\n`. What is behind `BEGIN` runs before the first line:

```run
awk 'BEGIN { printf "%-8s %8s\n", "CITY", "TOTAL" }
     NR > 1 { printf "%-8s %8.2f\n", $2, $4 * $5 }' sales.txt
```

```output
CITY        TOTAL
Oslo        49.80
Leeds      180.00
Oslo       182.00
Bergen      24.90
Oslo       350.00
```

## Use a shell variable

Hand it over with `-v`. Inside the program the name has no `$`:

```run
min=100
awk -v min="$min" 'NR > 1 && $5 >= min { print $2, $5 }' sales.txt
```

```output
Leeds 180.00
Oslo 175.00
```

## Change a column

Assign to a field and print the line. `awk` puts the line together again with `OFS` between the fields,
a space unless you say otherwise:

```run
awk -F , -v OFS=, '{ $2 = $2 + 10; print }' stock.csv
```

```output
lamp,22
chair,13
desk,10
```

The file isn't changed. Save the result under a new name, then replace the old one:
`awk '…' stock.csv > new.csv && mv new.csv stock.csv`.

## Decisions

```run
awk -F , '{
  if ($2 == 0) note = "sold out"
  else if ($2 < 5) note = "low"
  else note = "ok"
  print $1 ": " note
}' stock.csv
```

```output
lamp: ok
chair: low
desk: sold out
```

## Worth knowing

| Name | Meaning |
|---|---|
| `NR`, `FNR` | number of the line, in all files together and in this file |
| `NF` | how many fields this line has |
| `FS`, `OFS` | separator of the input and of the output |
| `FILENAME` | the file being read |
| `length($1)` | number of characters |
| `substr($1, 1, 4)` | 4 characters from the first on |
| `toupper($1)`, `tolower($1)` | in upper or lower case |
| `gsub(/a/, "b")` | replace every `a` in the line by `b` |
| `split($1, d, "-")` | cut into pieces `d[1]`, `d[2]`, … |
| `int(x)` | without the decimals |

## Recipes

Who visits most often, and from which addresses do errors come?

```run
awk '{ n[$1]++ } END { for (ip in n) print n[ip], ip }' access.log | sort -rn
awk '$3 >= 400 { print $1 }' access.log | sort -u
```

```output
3 10.0.0.5
1 10.0.0.9
10.0.0.5
10.0.0.9
```

More to copy:

```sh
# Remove repeated lines and keep the order
awk '!seen[$0]++' list.txt
# The line with the largest value in column 5
awk 'NR > 1 && $5 > max { max = $5; line = $0 } END { print line }' sales.txt
# Everything except the first column
awk '{ $1 = ""; print substr($0, 2) }' sales.txt
# Lines longer than 80 characters
awk 'length > 80' notes.txt
# From one marker to the next
awk '/START/,/END/' app.log
# Spaces to commas
awk -v OFS=, '{ $1 = $1; print }' sales.txt
# Look up the first column of b.txt in a.txt (like a join, unsorted)
awk 'NR == FNR { name[$1] = $2; next } { print $0, name[$1] }' a.txt b.txt
# Split a file into one file per city
awk 'NR > 1 { print > ($2 ".txt") }' sales.txt
```

## CSV with quotes

`-F ,` also splits inside quotes. GNU `awk` 5.3 has `--csv` for real CSV files:

```run
awk --csv '{ print $2 }' quoted.csv
```

```output
name
Desk, oak
Lamp
```

Older versions don't know it: Debian and Ubuntu come with a smaller `awk` (`mawk`), and in Ubuntu 24.04 even
the package `gawk` is only version 5.2. There, `gawk` can be told what a field looks like. The quotes stay
in the result:

```run
awk -v FPAT='[^,]*|"[^"]*"' '{ print $2 }' quoted.csv
```

```output
name
"Desk, oak"
Lamp
```

## Usual mistakes

- **Double quotes around the program.** The shell replaces `$1` by its own (usually empty) value, and
  `awk` prints whole lines or reports a syntax error.
- **Text without quotes.** In `$2 == Oslo`, `Oslo` is an empty variable, and nothing matches. Write
  `$2 == "Oslo"`.
- **`=` instead of `==`.** `$2 = "Oslo"` changes the column in every line.
- **`print $1 $2`** joins both without a space. Put a comma between them.
- **The header is counted** in sums and averages. Start with `NR > 1`.
- **Large sums look like `1.23457e+06`.** `print` rounds numbers with decimals to six digits. Use
  `printf "%.2f\n", sum`.
