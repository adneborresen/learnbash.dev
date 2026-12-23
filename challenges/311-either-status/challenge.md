---
id: either-status
title: "Either status"
module: clean-export
concept: "Searching for one text or another with grep -E"
introduces: ["grep -E"]
reuses: [grep, "^ $", wc, "|", quoting, "~"]
check: answer
answer_label: "Late or lost parcels"
expected_answer: "19"
---

## Story

Every Friday, Dmitri writes to the customers whose parcels are late or lost. Before he starts, he
wants to know how many messages it will be this week.

`~/deliveries.txt` has one order per line, separated by `;` and in capitals, the way the warehouse
prints it:

```
order;product;status
```

## Goal

Count the orders whose status is `LATE` or `LOST`, and enter the number.

The status is the last field on the line. Read the lines you find before you count them: some
product names contain the same letters.

## Hint 1

You could search twice and add up the results. But a single pattern can also say "this or that".
And remember that a pattern can say where in the line the text must be.

## Hint 2

`grep -E` understands a few more special characters than plain `grep`. One of them is `|`, which
means "or": `grep -E 'ONE|OTHER' FILE`. The quotes are needed, or Bash would take the `|` for a pipe.
Each side of the `|` is a pattern of its own, with its own `$` if it needs one.

## Hint 3

Run `grep -E 'LATE$|LOST$' ~/deliveries.txt` and read the lines. Then count them:
`grep -E 'LATE$|LOST$' ~/deliveries.txt | wc -l`.

## Explanation

**`grep -E`** switches on "extended" patterns. In those, `|` separates alternatives, and a line is
found if one of them matches.

The `|` divides the **whole** pattern in two. That matters as soon as there is an anchor:

| Pattern | Finds lines with |
|---|---|
| `LATE\|LOST` | either word anywhere, so CHOCOLATE and PLATE too |
| `LATE\|LOST$` | `LATE` anywhere, or `LOST` at the end |
| `LATE$\|LOST$` | either word at the end |
| `(LATE\|LOST)$` | the same, written with a group |

The second one is a mistake that is easy to miss: the `$` belongs only to `LOST`. The `( )` keep the
alternatives together, so that what comes after them counts for both.

The character `|` now has two jobs. Which one it does depends on the quotes:

- Outside quotes it belongs to Bash and connects two commands.
- Inside quotes it reaches `grep`, and with `-E` it means "or".

If you forget the quotes, Bash says `LOST$: command not found`, and `grep` has no file to read: it
waits for input from the keyboard. <kbd>Ctrl</kbd>+<kbd>C</kbd> brings your prompt back.

Spaces around a `|` do no harm between two commands. In a pattern they are part of the text:
`'LATE$ | LOST$'` finds nothing here.

If you forget `-E`, `grep` looks for the character `|` itself. There is none in this file, so you get
no lines and no error message. An empty result doesn't always mean there is nothing to find.

One search has an advantage over two: the lines come out together, in the order of the file, and a
line that contains both words is counted once.

In older instructions you may see `egrep`. It is an old name for `grep -E`; GNU `grep` now prints a
warning when you use it.
