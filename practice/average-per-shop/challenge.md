---
id: average-per-shop
title: Average per shop
kind: drill
level: Medium
topics: [awk]
check: state
---

## Task

`~/sales.csv` has what each shop sold per day. The first line names the columns:

```
date;shop;sales
2026-11-01;New York;560.12
```

Work out the **average** of the daily sales for every shop, and save the result to `~/averages.txt`:

- one line per shop: its name, a `;` and the average, without spaces around the `;`
- the average rounded to two decimals, always with both of them
- sorted by the name of the shop, and no header line

The result looks like this, with other names and numbers:

```
Aarhus;402.75
San Remo;88.10
```

Not every shop was open every day. The average is for the days that are in the file. Leave
`~/sales.csv` unchanged.

## Hint 1

For an average you need two things per shop: the sum, and the number of days. Both can be collected
while the file is read once. The dividing happens at the end.

## Hint 2

In `awk`, `sum[$2] += $3` and `days[$2]++` keep one value for each shop. After `END`, go through
them with `for (shop in sum)` and print each line with `printf "%s;%.2f\n"`. Skip the header with
`NR > 1`, and leave the order to `sort`.

## Explanation

```sh
awk -F ';' 'NR > 1 { sum[$2] += $3; days[$2]++ }
  END { for (shop in sum) printf "%s;%.2f\n", shop, sum[shop] / days[shop] }' ~/sales.csv | sort > ~/averages.txt
```

`sum` and `days` are arrays: one box for each shop, with the shop's name on it. For every line, the
sales go into the box of that shop, and its counter goes up by one. At the end, `for (shop in sum)`
visits every box once.

Every part has its reason:

- **`-F ';'`.** Without it, `awk` splits at spaces, and `New York` falls apart.
- **`NR > 1`.** The header would become a shop called `shop`, with an average of 0.
- **`%.2f`.** A plain `print` shows as many decimals as fit into six digits, and drops zeros at the
  end: `310.5` for one shop, three decimals for another.
- **`sort`.** `for … in` visits the boxes in no particular order, so sort the finished lines.

To check such a result, take one shop and calculate it on its own. Match the complete column, or York
also gets the sales of New York:

```sh
awk -F ';' '$2 == "York" { sum += $3; days++ } END { print sum / days }' ~/sales.csv
```

If the file is sorted by shop first, you don't need arrays: whenever the name changes, print the
result and start again. For large files that needs less memory, but it is more to write.
