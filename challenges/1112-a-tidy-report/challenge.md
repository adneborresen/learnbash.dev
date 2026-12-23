---
id: a-tidy-report
title: A tidy report
module: regex-sed-awk
concept: "Before the first line, for each line: BEGIN and NR in awk"
introduces: [BEGIN]
reuses: ["awk -F", END, printf, ">", quoting]
check: state
---

## Story

Every Friday Tomás pays the suppliers, after Ms Okafor has signed the list. This week she sent it back:
`~/invoices.csv` isn't a list, she says, but a riddle. The amounts stand wherever a line happens to end,
some have cents and some don't, and at a glance `1240.5` looks smaller than `17.25`.

## Goal

Make a table from `~/invoices.csv` and save it as `~/report.txt`. It must begin like this:

```
Supplier              Amount
Ito Ceramics         1240.50
Nordic Paper           89.90
```

- The titles `Supplier` and `Amount` stand above the columns. The old header line of the file isn't in the
  report.
- Then comes one line for each invoice, in the same order.
- The supplier is on the left, filled up with spaces to **18 characters**. Then comes one space. The amount
  is **9 characters** wide, stands on the right and always has **two decimals**.

Leave `~/invoices.csv` as it is.

## Hint 1

You know everything for the lines in the middle: fields in `awk`, and `printf` for widths. `awk` has a
`printf` of its own, with the same signs. What is new is what happens once at the beginning, and how to
leave out the first line of the file.

## Hint 2

`BEGIN` is the counterpart of `END`: its action runs once, before the first line is read.

`NR` is the number of the line that `awk` is working on. As a condition, `NR > 1` means every line but the
first.

In `awk`, there are commas between the format and the values: `printf "%-10s %5d\n", $1, $2`. For a number
with two decimals, the place is written `%9.2f`: 9 characters wide in all, 2 of them after the point.

## Hint 3

The program has two parts. You may press <kbd>Enter</kbd> inside the single quotes, to give each part a
line of its own. Fill in the three dots:

```sh
awk -F , '
  BEGIN { printf "%-18s %9s\n", "Supplier", "Amount" }
  NR > 1 { printf "...\n", $1, $4 }
' ~/invoices.csv > ~/report.txt
```

## Explanation

An `awk` program can do something at three times:

| Part | Runs |
|---|---|
| `BEGIN { … }` | once, before the first line is read |
| `condition { … }` | for each line for which the condition is true |
| `END { … }` | once, after the last line |

So a title goes into `BEGIN`, the rows into the middle and a total into `END`. If the title were printed in
the middle, it would appear again above every row.

**`NR`** (number of records) is the number of the current line. It has no `$`, because it's a variable and not a
field. `NR > 1` skips a header, `NR == 1` is only the first line, and `{ print NR, $0 }` numbers the lines.
In `END`, `NR` still has the number of the last line, so it tells you how many there were.

**`printf`** in `awk` takes the format you know from Bash. The difference is that there's a comma after each
part, and that a value can be a calculation, such as `$4 * 2`.

| Place | Value | Result |
|---|---|---|
| `%-18s` | `Ito Ceramics` | the name and 6 spaces |
| `%9.2f` | `1240.5` | 2 spaces and `1240.50` |
| `%.2f` | `1240.5` | `1240.50`, without a fixed width |

Unlike `print`, `printf` doesn't end the line for you. Without the `\n`, the whole report is one long line.

With a total and an average, Ms Okafor's report is still only a few lines long:

```sh
awk -F , '
  BEGIN  { printf "%-18s %9s\n", "Supplier", "Amount" }
  NR > 1 { printf "%-18s %9.2f\n", $1, $4; total += $4 }
  END    { printf "%-18s %9.2f\n", "Total", total
           printf "%-18s %9.2f\n", "Average", total / (NR - 1) }
' ~/invoices.csv
```

`printf` is also the safer choice for large sums. `print` rounds a calculated number with decimals to six
digits, so a total of 1234567.80 comes out as `1.23457e+06`.
