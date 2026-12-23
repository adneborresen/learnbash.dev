---
id: orders-from-json
title: Orders from JSON
kind: drill
level: Medium
topics: [json]
check: state
---

## Task

The shop system has exported this week's orders to `~/orders.json`. The bookkeeper wants to remind
the customers who haven't paid.

Write to `~/unpaid.tsv` one line for each order with the status `unpaid`: the customer's name, a
tab, and the total. Keep the order of the file:

```
Mei Lin	230
Tomasz Nowak	18.95
```

- There is exactly one tab between name and total, and there are no quotes around the values.
- A customer with two unpaid orders gets two lines.
- Orders that are paid, refunded or cancelled stay out.
- Leave `~/orders.json` unchanged.

## Hint 1

Look at the first few lines of the file to see where the orders are and how one is built. The name
is one level deeper than the total. Pick out one value of each order first, then add the condition,
then the format.

## Hint 2

In `jq`, `.orders[]` gives the orders one by one, `select(…)` keeps those for which a condition is
true, and `.customer.name` goes down two levels. Put the two values into a list with `[…, …]` and
pass it on to `@tsv`. The option `-r` prints text without JSON's quotes.

## Explanation

```sh
jq -r '.orders[] | select(.status == "unpaid") | [.customer.name, .total] | @tsv' ~/orders.json > ~/unpaid.tsv
```

The program for `jq` is a pipeline of its own. `.orders[]` takes the list apart, `select` lets
through what fits, `[…]` makes a list of the two values, and `@tsv` joins a list with tabs. (`@csv`
does the same with commas and quotes.)

The usual mistakes:

- Without `-r`, `jq` prints JSON: every line has quotes around it, and the tab is written as `\t`.
- `select(.status != "paid")` also takes the refunded and the cancelled orders. Say what you want,
  not what you don't want.
- `grep unpaid ~/orders.json` finds the lines with the status, but the name is on another line. And
  if the export came on one single line tomorrow, `grep` would return everything. `jq` doesn't care
  how the file is laid out.

You can also write the line yourself. `\( )` puts a value into a text:

```sh
jq -r '.orders[] | select(.status == "unpaid") | "\(.customer.name)\t\(.total)"' ~/orders.json
```

`@tsv` is safer: if a name contained a tab or a line break, it would write `\t` or `\n` instead and
the table would stay intact.
