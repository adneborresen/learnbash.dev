---
id: sum-a-column
title: Sum a column
kind: drill
level: Easy
topics: [awk]
check: answer
answer_label: Total amount
expected_answer: "19168.88"
---

## Task

`~/payments.csv` has all payments of November. The first line names the columns:

```
date,customer,method,amount
2026-11-01,Ada Lovelace,card,60.73
```

What is the **total** of all the amounts? Negative amounts are refunds, so they make the total
smaller.

Enter it with two decimals, for example `1250.40`.

## Hint 1

You need a tool that can pick a column and calculate with it. It should add up something for every
line, and print only once, at the end.

## Hint 2

`awk -F ,` splits each line at the commas, `sum += $4` adds the fourth column, and a block after
`END` runs once after the last line. Use `printf "%.2f\n"` to print, so that you see both decimals.

## Explanation

```sh
awk -F , '{ sum += $4 } END { printf "%.2f\n", sum }' ~/payments.csv
```

The first block runs for every line and adds column 4 to `sum`. A new variable starts at 0, so it
needs no preparation. The block after `END` runs once, when all lines have been read.

The header needs no special care here: to `awk`, a text like `amount` is worth 0 in a sum. It does
matter as soon as you count lines, for an average for example. Then start with `NR > 1`.

Why `printf`? A plain `print sum` shows `19168.9`. `awk` calculates exactly enough, but `print` shows
numbers that aren't whole with six digits only. The larger the amount, the fewer decimals remain, and
that is easy to miss. `"%.2f\n"` asks for two decimals.

The refunds need nothing special either. `awk` reads `-47.10` as the number it is, and adding it makes
the sum smaller.

Without `awk`, you can build one long sum and let the calculator `bc` work it out:

```sh
tail -n +2 ~/payments.csv | cut -d , -f 4 | paste -sd + | bc
```

`paste -sd +` joins all the lines into one, with a `+` between them.
