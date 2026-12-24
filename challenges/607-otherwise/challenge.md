---
id: otherwise
title: Otherwise
module: first-scripts
concept: "More than two cases: elif and else"
introduces: [elif, else]
reuses: [if, grep, "^ $", /dev/null, "$1"]
check: state
edit: [order.sh]
---

## Story

Rosa answers the phone. When a customer asks about an order, she types its number:
`./order.sh 4698`. If the order has shipped, the script says so. If not, it says nothing at all, and
then Rosa has to look for the order herself while the customer waits.

## Goal

Change `~/order.sh` so that it always answers with exactly one line. It should print the first of
these three that is true:

| The order | Answer |
|---|---|
| is in `~/shipped.txt` | `Order 4698 has shipped.` |
| is in `~/packing.txt` | `Order 4725 is being packed.` |
| is in neither list | `Order 4790 is unknown.` |

The number is always the one that was given. An order can be in both lists, such as 4711, because the
packing list is only cleaned up at night. Such an order has shipped, and Rosa should read only that.

Nothing else may appear on the screen, so keep the lines that `grep` finds hidden.

## Hint 1

The script already handles the first case. There are two more, and each only counts if the ones
before it didn't. A separate `if` for every case would give two answers for some orders.

## Hint 2

Between `then` and `fi` you can add other branches. `elif COMMAND; then` tries another command if
the ones before failed. `else` has no command: it is for everything that is left. Together they are
still one `if`, with one `fi` at the end.

## Hint 3

The shape is:

```sh
if grep … shipped …; then
  echo "Order $1 has shipped."
elif grep … packing …; then
  echo "Order $1 is being packed."
else
  echo "Order $1 is unknown."
fi
```

For the second `grep`, copy the first one, including `> /dev/null`, and change the file name. Try
4698, 4711, 4725 and 4790.

## Explanation

An `if` can have several branches, and Bash takes **at most one** of them:

- **`if`** asks the first question.
- **`elif`** ("else if") asks another one, only if all questions before it got a no. You can have as
  many as you need.
- **`else`** asks nothing. It is for everything that is left, so it comes last.

The order matters. Bash stops asking at the first yes, so order 4711, which is in both lists, never
gets to the question about packing. With the packing list first, Rosa would tell a customer that a
parcel is still here while it is already on the road.

Two separate `if`s are something else, because each one gets its own answer:

```sh
if grep "^$1 " ~/shipped.txt > /dev/null; then echo "Order $1 has shipped."; fi
if grep "^$1 " ~/packing.txt > /dev/null; then echo "Order $1 is being packed."; fi
```

This prints two lines for order 4711.

Many other languages write `else if`. In Bash that starts a second `if` inside the first, which
needs a `fi` of its own. Forget it, and Bash reports `syntax error: unexpected end of file`. With
`elif`, one `fi` is enough.

An `else` that says "unknown" may look superfluous, but silence is hard to understand: is the order
missing, or did the script not run? A clear answer for the last case saves someone a search.
