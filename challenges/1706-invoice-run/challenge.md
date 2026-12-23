---
id: invoice-run
title: The invoice run
module: projects
concept: "Project: many documents from one template"
introduces: []
reuses: ["${ //}", while read, IFS, "awk -F", "awk -v", awk arrays, printf, mapfile, for, "$( )", "$(( ))", "<( )", "done >", "mkdir -p", "usage message", ">&2", exit]
check: state
edit: [invoices.sh]
other_ways:
  one-pass-with-arrays: "Reads the orders only once, without `awk`, and calculates in cents, because Bash has only whole numbers."
---

## Story

At the end of the month, every customer gets one invoice for all their orders. Mbali used to copy an old
invoice, change it by hand and hope for the best. Last month a colleague wrote a script for her. It worked for 40
customers. The 41st letter began with `To: Smith {CUSTOMER} Sons`.

## Goal

Write `~/invoices.sh`. It takes the number of the first invoice:

```
$ ./invoices.sh 417
Invoices: 4, total: 1791.95 EUR
```

It reads `~/orders.txt`, where the first line has the titles and each other line is one order:

```
customer;product;pieces;price
Osei Transport;Enamel mug;24;8.50
```

and it writes **one file for each customer** into `~/invoices`, made from `~/template.txt`.

- **The order:** the customer who comes first in the file gets the first number, the next customer the next number,
  and so on. A customer can have several orders, and they needn't stand together.
- **The name of the file** is the number, a space, the customer and `.txt`, for example `418 Smith & Sons.txt`. A file
  name can't contain a `/`, so there it becomes a `-`: `419 Bar-Cafe Luna.txt`.
- **In the template,** these words in curly brackets are replaced, wherever they stand and however often:

| In the template | In the invoice |
|---|---|
| `{NUMBER}` | the number of the invoice |
| `{CUSTOMER}` | the customer, exactly as in the orders |
| `{ITEMS}` | one line for each order of this customer, in the order of the file |
| `{TOTAL}` | the sum of all amounts, with two decimals |

- **A line in the place of `{ITEMS}`** has the pieces, 4 characters wide, then ` x `, then the product, 24 characters
  wide and on the left, a space, and the amount, 9 characters wide with two decimals. The amount is pieces times
  price:

```
  60 x Candle, white                78.00
   1 x Desk lamp                    47.50
```

- **All other text** of the template stays as it is, with every space and every sign.
- **On the screen** there is only the line from above: the number of invoices, and the total of all.
- **If the number is missing or isn't a whole number,** the line `Usage: ./invoices.sh FIRST_NUMBER` appears on the
  error output, and the exit status is 2. **If one of the two files can't be read,** there is a message with its
  name, and the exit status is 1. In both cases no invoice is written.

The check uses orders and a template of its own. If `~/invoices` doesn't exist, the script creates it.

## Hint 1

Work from the inside out. First a script that prints the item lines of **one** customer, whose name you write into it.
Then the sum for that customer. Then the template with everything filled in. Only then a loop around it for all
customers, and at last the files.

## Hint 2

- The list of customers: each one once, but not sorted. `awk` can remember in an array whom it has seen before.
- The template: read it line by line and replace the four words in each line. `${line//old/new}` does that. The curly
  brackets of the words and those of Bash get in each other's way, so put the words in quotes.
- Try `Smith & Sons` early. In the new text, `&` can have a meaning of its own.

## Hint 3

The part for one customer could look like this:

```sh
items=$(awk -F ";" -v customer="$customer" '
  $1 == customer { printf "…\n", $3, $2, $3 * $4 }' ~/orders.txt)
sum=…
while IFS= read -r line; do
  line=${line//"{CUSTOMER}"/"$customer"}
  …
  printf '%s\n' "$line"
done < ~/template.txt > ~/invoices/"$number ${customer//\//-}.txt"
```

The quotes around `"$customer"` are important. All customers, in the order of the file, come from
`awk -F ";" 'NR > 1 && !seen[$1]++ { print $1 }' ~/orders.txt`. `mapfile -t` puts them into an array, and a loop goes
through it.

## Explanation

A template and a list of records: letters, labels, web pages and settings for a hundred servers are all made this way.
The program knows nothing about the text around the gaps, so Mbali can change the template without asking anybody.

**The riddle of the 41st letter.** In a replacement, `&` stands for the text that was found:

| Command, with `customer="Smith & Sons"` | Result |
|---|---|
| `sed "s/{CUSTOMER}/$customer/"` | `Smith {CUSTOMER} Sons` |
| `${line//"{CUSTOMER}"/$customer}` | the same, from Bash 5.2 on |
| `${line//"{CUSTOMER}"/"$customer"}` | `Smith & Sons` |

With the quotes, Bash takes the name as text and nothing else. `sed` has no such quotes, and a name with a `/` in
it even breaks its command. So don't put values from outside into a `sed` command, or write a `\` in front of every
`/`, `&` and `\` first.

The quotes around `"{CUSTOMER}"` have another reason. Without them, the first `}` would end the expression, and Bash
would look for `{CUSTOMER`.

**Each customer once.** `!seen[$1]++` looks strange and is worth remembering. `seen[$1]` counts how often this name has
come up. Before the first time it is 0, so `!` makes it true, and the `++` raises it for the next time. `sort -u` would
give you each name once as well, but in alphabetical order, and all the numbers would be different.

**Where awkward names cause trouble:**

- `*` and double spaces, if a variable has no quotes. With `printf '%s\n' "$line"`, everything arrives as it was.
- `\`, if `read` has no `-r`. `awk -v` has the same weakness, and so has the solution shown here: it takes the `\t` in
  `Tools\toys` for a tab, and then finds no orders for this customer.
- Spaces at the beginning of a line, if there is no `IFS=` before `read`.
- `/`, in the name of a file.
- One name inside another. For a customer `Bar`, `grep "Bar"` also finds the orders of `Bar/Cafe Luna`.
  `$1 == customer` doesn't.

**Money.** `awk` calculates with decimals, and `%.2f` rounds the result to cents. That's fine for an invoice like
this one. Large accounts are kept in whole cents, because decimals such as 0.1 can't be stored exactly in a
computer, and tiny differences add up. One of the other solutions does it that way.

The script reads the orders again for each customer. With 40 customers, nobody notices. With 40,000, it's better to go
through the file once and collect the lines and the sums in arrays.
