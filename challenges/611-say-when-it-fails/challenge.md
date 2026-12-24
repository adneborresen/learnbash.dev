---
id: say-when-it-fails
title: Say when it fails
module: first-scripts
concept: "Reporting failure: exit and >&2"
introduces: [exit, ">&2"]
reuses: ["$?", if, else, "$( )", "2>", "2>&1", "&&", "[[ ]]"]
check: state
edit: [price.sh]
---

## Story

A customer in Lyon received an invoice with the line `lamp: No price for lamp EUR`. Owen found
out how. `~/invoice.sh` asks `~/price.sh` for the price of a product and writes down whatever it
prints, unless `price.sh` fails. But `price.sh` never fails. It prints its complaint like a price
and reports success.

## Goal

Change `~/price.sh` so that others can tell a price from a problem:

- `./price.sh mug`: as now, it prints `8.50` and succeeds.
- `./price.sh lamp`: there is no such product in `~/prices.txt`. The text `No price for lamp` goes
  to the **error output** (number 2, standard error), nothing goes to the normal output, and the
  script ends with exit status **1**.

Leave `~/invoice.sh` and `~/prices.txt` alone. When you are done, `./invoice.sh lamp` no longer adds
a line to `~/invoice.txt`.

## Hint 1

Two things are wrong in the same place of the script. The complaint comes out on the normal output,
the one that `$( )` picks up. And after it, the script ends like any script whose last command, an
`echo`, worked.

## Hint 2

`>&2` after a command sends its normal output to the error output. It is `2>&1` in the other
direction. `exit 1` ends the script at once, with exit status 1.

## Hint 3

The part after `else` becomes:

```sh
  echo "No price for $1" >&2
  exit 1
```

To see where the text goes, throw the normal output away: `./price.sh lamp > /dev/null`. It should
still be there. Then run `./price.sh lamp` again and look at the status with `echo $?`.

## Explanation

A script answers in two ways, and other programs rely on both: what it prints, and its exit status.

**`exit 1`** ends the script immediately with status 1. Without `exit`, the status of a script is
the status of its last command. Here that was `echo "No price for lamp"`. It printed its text
perfectly well, so the script reported success while announcing a failure. Many programs use 1 for
"it didn't work" and 2 for "you called me the wrong way", but any number from 1 to 255 counts as
failure.

**`>&2`** sends the output of a command to the error output. Results belong on the normal output and
everything else on the error output, because only the first goes into files, pipes and `$( )`:

| | On the screen | In `price=$(./price.sh lamp)` |
|---|---|---|
| `echo "No price"` | visible | becomes the price |
| `echo "No price" >&2` | visible | stays out of it |

In `~/invoice.sh` both now work together:

```sh
price=$(~/price.sh "$1") && echo "$1: $price EUR" >> ~/invoice.txt
```

If `price.sh` fails, `&&` skips the line on the invoice, and the message still reaches the person at
the screen.

Common mistakes:

- `exit 1` above the message: nothing after `exit` runs, so nobody learns what is wrong.
- `exit 1` below `fi`: then the script also fails when it has found a price.
- `> 2` without the `&`: that writes to a file called `2`.

Don't type `exit` at the prompt to try it out. It ends the shell you type it in.
