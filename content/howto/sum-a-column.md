---
title: How do I add up a column of numbers?
description: "Sum the numbers in one column of a file or of a command's output with awk: whole files, CSV, only some rows, and per group."
category: Numbers and dates
keywords: [sum column, add numbers in a file, total, awk sum, add up lines, sum of csv column, sum from pipe, average of a column]
related: [commands/awk, howto/pick-a-column, howto/calculate-with-decimals, commands/paste, guides/read-csv-and-json]
exercises: [add-it-up, totals-per-name, sum-a-column]
setup: |
  cat > parcels.txt <<'XSETUPX'
  2026-05-04 Oslo   2.4
  2026-05-04 Leeds  11.0
  2026-05-05 Oslo   0.8
  2026-05-06 Bergen 5.25
  XSETUPX
  cat > costs.csv <<'XSETUPX'
  month,rent,parcels
  April,1200,310.50
  May,1200,285.75
  June,1250,402.00
  XSETUPX
  printf '12\n7\n30\n' > numbers.txt
---

```run
cat parcels.txt
awk '{ sum += $3 } END { print sum }' parcels.txt
```

```output
2026-05-04 Oslo   2.4
2026-05-04 Leeds  11.0
2026-05-05 Oslo   0.8
2026-05-06 Bergen 5.25
19.45
```

`awk` goes through the file line by line and splits each line at the spaces. `$3` is the third column. The part
after `END` runs once, after the last line. If there's only one number per line, that's `$1`.

It reads from a pipe just as well: `du -k *.jpg | awk '{ sum += $1 } END { print sum " KB" }'`.

## A CSV file with a header

`-F ,` splits at commas, and `NR > 1` skips line number 1. `printf` sets the decimals:

```run
awk -F , 'NR > 1 { sum += $3 } END { printf "%.2f\n", sum }' costs.csv
```

```output
998.25
```

If values contain commas inside quotes, this isn't enough. The guide to
[CSV and JSON](/guides/read-csv-and-json/) shows what is.

## The average

Count the lines as well, and divide at the end:

```run
awk '{ sum += $3; n++ } END { if (n > 0) print sum / n }' parcels.txt
```

```output
4.8625
```

`if (n > 0)` is there for an empty file. Without it, some versions of `awk` stop with `division by zero`. The one on Ubuntu
and Debian prints `-nan` and reports no error.

## Only some of the rows

Put a condition in front of the braces:

```run
awk '$2 == "Oslo" { sum += $3 } END { print sum }' parcels.txt
```

```output
3.2
```

## One total per town

`sum[$2]` keeps a separate total for each value of the second column:

```run
awk '{ sum[$2] += $3 } END { for (t in sum) print t, sum[t] }' parcels.txt | sort
```

```output
Bergen 5.25
Leeds 11
Oslo 3.2
```

## Use the total in a script

```run
total=$(awk '{ sum += $1 } END { print sum + 0 }' numbers.txt)
if (( total > 40 )); then echo "$total orders, call for help"; fi
```

```output
49 orders, call for help
```

`+ 0` matters for an empty file: without it, `awk` prints an empty line instead of 0. `(( ))` only compares whole
numbers.

## Usual mistakes

- **The total looks like `1.23457e+06`.** `print` shows a number with decimals in only six digits. Use
  `printf "%.2f\n", sum`.
- **The total is far too small.** The numbers are written like `1,250`, and `awk` stops at the comma. Remove
  the commas first: `{ gsub(/,/, "", $3); sum += $3 }`.
- **The total is 0.** It's the wrong column. `awk '{ print $3 }' FILE | head` shows what `awk` sees there. Text
  counts as 0 without a warning.
- **Double quotes around the program.** Then the shell replaces `$3` before `awk` can read it. Use single quotes.
