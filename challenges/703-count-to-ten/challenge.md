---
id: count-to-ten
title: Count to ten
module: loops-functions
concept: "Counting up to a number that's in a variable"
introduces: ["for (( ))"]
reuses: [for, "{ , }", "(( ))", "$1", echo]
check: state
edit: [box-labels.sh]
other_ways:
  start-at-zero: "Many people count from 0 and use `<`. The number of rounds is the same, but the number on the label then needs a `+ 1`."
---

## Story

Large orders leave the warehouse in several boxes, and each box needs a label, so that the customer
knows how many to expect. Aroha at the packing table runs `~/box-labels.sh` with the number of the
order and the number of boxes. For order 4711 with 3 boxes, one label came out of the printer. It
says `Order 4711, box {1..3} of 3`.

## Goal

Repair `~/box-labels.sh` so that it prints one line for every box, counting from 1:

```
$ ./box-labels.sh 4711 3
Order 4711, box 1 of 3
Order 4711, box 2 of 3
Order 4711, box 3 of 3
```

It has to work for any number of boxes, such as 1 or 12. For 0 boxes, as with a gift card that is
sent by email, it prints nothing.

## Hint 1

Type `echo {1..3}` and then `n=3; echo {1..$n}`. The braces only understand numbers that are written
in them. Bash looks at them before it fills in any variables. It finds `$n` there, which is no
number, and leaves the braces as they are. You need a loop that does the counting itself.

## Hint 2

`for` has a second form, with double round brackets and three parts in them: where to start, how long
to go on, and what to do after each round. `i++` adds 1 to `i`.

```sh
for (( i = 7; i <= 10; i++ )); do
  echo "$i"
done
```

This prints 7, 8, 9 and 10. The three parts are separated by `;`.

## Hint 3

Only the line with `for` has to change. The count starts at 1, and it goes on as long as it isn't
above the second argument:

```sh
for (( box = 1; box <= $2; box++ )); do
```

Then try it with 3, 12, 1 and 0 boxes.

## Explanation

Braces write out a list, but only from numbers that are there when Bash reads the line. It expands
`{1..$2}` before it puts in the value of `$2`, and `$2` is no number. So the loop gets a single
word, `{1..3}` in the end, and runs once.

**`for (( … ))`** counts by itself. Inside the brackets are the calculations you know from `(( ))`:

```sh
for (( box = 1; box <= $2; box++ )); do
```

| Part | When | Here |
|---|---|---|
| `box = 1` | once, before the first round | start at 1 |
| `box <= $2` | before every round; if it's false, the loop ends | go on up to the last box |
| `box++` | after every round | add 1 (short for `box = box + 1`) |

With 0 boxes, the condition is false from the start, and nothing is printed.

The usual mistake is to be off by one. `box < $2` stops one box too early, because 3 isn't less than
3. Starting at 0 with `<=` gives one label too many. A quick test with a small number shows both.

Two more to know:

- `box = $2` in the middle, with a single `=`, doesn't compare. It sets `box` to 3 in every round,
  and the loop never ends. <kbd>Ctrl</kbd>+<kbd>C</kbd> stops it.
- Commas between the parts instead of `;` give a syntax error: `arithmetic expression required`.

The other parts can change too: `i += 5` counts in fives, and
`for (( i = 10; i > 0; i-- ))` counts down.

For a fixed number, `for i in {1..10}` stays the shortest way. You will also see
`for i in $(seq 1 "$n")`. `seq` is a small program that prints numbers, and it works in shells that
have no `for (( ))`.
