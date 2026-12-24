---
title: How do I find the largest number in a list?
description: "The largest and the smallest number of a file, a column or an array: with sort, with awk to see the whole row, and with a loop in Bash."
category: Numbers and dates
keywords: [max value, maximum, minimum, min and max, largest number, smallest number, highest value, max of array, max of column, biggest number]
related: [commands/sort, commands/awk, howto/sum-a-column, howto/pick-a-column, howto/sort-a-list, syntax/compare-numbers, guides/awk-step-by-step]
exercises: [rank-the-rows, cheapest-per-category, slowest-requests]
setup: |
  cat > orders.csv <<'XSETUPX'
  number,customer,total
  1001,Ada,42.50
  1002,Bo,7.20
  1003,Chen,130.00
  1004,Dana,130.00
  1005,Emil,18.90
  XSETUPX
  printf '%s\n' 12 7 103 -4 25 > numbers.txt
---

```sh
sort -n numbers.txt | tail -n 1     # the largest
sort -n numbers.txt | head -n 1     # the smallest
```

`-n` sorts by value. Without it, `sort` compares character by character, and 7 comes after 103:

```run
sort -n numbers.txt | tail -n 1
sort numbers.txt | tail -n 1
```

```output
103
7
```

Decimals and negative numbers work too. For sizes such as `900K` and `1.4M`, use `sort -h`.

## The largest value of a column, with its row

Usually you want to know who or what it belongs to. Sort by the column, and take the first row:

```run
tail -n +2 orders.csv | sort -t, -k3,3nr | head -n 1
```

```output
1003,Chen,130.00
```

`tail -n +2` leaves out the headings. `-t,` says that commas separate the columns, `-k3,3nr` means column 3, by value, largest first.

Two orders have the same total. With `awk`, you get both. It reads the file twice, first for the largest value and then for its rows:

```run
awk -F, 'FNR == 1 { next }
  NR == FNR { if (max == "" || $3 > max) max = $3; next }
  $3 == max' orders.csv orders.csv
```

```output
1003,Chen,130.00
1004,Dana,130.00
```

`NR == FNR` is true while `awk` reads the first of the two files.

## Smallest and largest at once

```run
awk 'NR == 1 { min = max = $1 }
  $1 < min { min = $1 }
  $1 > max { max = $1 }
  END { print "from", min, "to", max }' numbers.txt
```

```output
from -4 to 103
```

The first line is important: both start with the first number. If `max` began empty, it would count as 0, and a list with only negative numbers would
get a wrong answer.

## In an array

For a few whole numbers, a loop needs no other program:

```run
stock=(12 7 103 25)
max=${stock[0]}
for n in "${stock[@]}"; do
  (( n > max )) && max=$n
done
echo "$max"
```

```output
103
```

For decimals, hand the list to `sort`:

```run
prices=(4.99 12.5 0.8)
printf '%s\n' "${prices[@]}" | sort -n | tail -n 1
```

```output
12.5
```

## Usual mistakes

- **`sort -r` without `n`.** The result looks right as long as all numbers have the same length.
- **`[[ $a > $b ]]` with numbers.** It compares text, so 9 is greater than 10. Take `(( a > b ))` or `[[ $a -gt $b ]]`.
- **A heading in the column.** `sort -n` takes a word for 0. With only negative numbers, the heading would be the largest.
- **A decimal comma.** In `4,99`, `sort -n` and `awk` may read only the 4. Replace it first: `tr , .`
