---
id: report-is-wrong
title: The totals are wrong
kind: fix
level: Hard
topics: [awk, robust scripts]
check: state
edit: [large-orders.sh]
---

## Task

`~/large-orders.sh AMOUNT` counts the large orders of each shop. It reads `~/orders.csv`, where every
line has an order number, a shop and an amount. A colleague writes:

> With `./large-orders.sh 250` the report must be wrong. I've counted the orders of 250 and more in
> Oslo by hand, and it's neither the number nor the total. New York, our best shop, isn't in it at
> all, but Bergen and York are there twice!

Repair the script. In the end, `./large-orders.sh AMOUNT` prints one line for **every** shop in
`~/orders.csv`, with the number of its orders of **at least** that amount, and their total:

```
Lisbon: 3 orders, 1530.00
Porto: 0 orders, 0.00
```

The amount can be any number, also `1000` or `99.5`. The orders themselves are right.

## Hint 1

There are two separate mistakes. For the first, look at the names in the report: who are `New` and
`York`? For the second, take one shop, such as Oslo, and look at which orders are counted and which
aren't. Is 95 more than 250?

## Hint 2

`for shop in $(…)` splits at every space, not only at the end of a line. `while IFS= read -r shop` takes
whole lines. And awk compares as text as soon as one side is in quotes: `"95.00"` comes after `"250"`,
as in a dictionary. Hand the number over with `-v min="$min"` and write `$3 >= min`.

## Explanation

**The names.** `for shop in $(cut … | sort -u)` looks as if it went through the lines. But the shell
splits the result of an unquoted `$(…)` at every space. So `New York` becomes `New` and `York`,
and `Bergen Harbour` becomes `Bergen` and `Harbour`. `grep ",New,"` finds nothing, and Bergen has
its turn twice, and so has York. A loop that reads line by line keeps the names whole:

```sh
cut -d , -f 2 ~/orders.csv | sort -u | while IFS= read -r shop; do
```

**The numbers.** The script put the amount into the awk program between quotes, so awk saw

```awk
$3 >= "250"
```

Quotes make a text in awk, and then `>=` compares character by character. `95.00` starts with a 9 and
counts as more than `250`. `1040.00` starts with a 1 and counts as less. Some rows are lost and
others get in, and there is no error message. With `-v`, awk gets the value of the shell variable in a
variable of its own, and compares numbers:

```sh
awk -F , -v shop="$shop" -v min="$min" '$3 >= min { … }'
```

It also ends the puzzle of single and double quotes. Never build an awk program out of shell variables.

Once you use awk anyway, it can do the whole job in one go, without a loop:

```sh
awk -F , -v min="$1" '
  !($2 in count) { count[$2] = 0 }
  $3 >= min      { count[$2]++; total[$2] += $3 }
  END { for (shop in count) printf "%s: %d orders, %.2f\n", shop, count[shop], total[shop] }
' ~/orders.csv | sort
```

A usual mistake while repairing: `grep "$shop"` without the commas. Then the orders of `New York` are
counted for `York` as well.

Check a report with one case that you can count by hand. Better still, with two: one where the
amounts have the same number of digits, and one where they haven't.
