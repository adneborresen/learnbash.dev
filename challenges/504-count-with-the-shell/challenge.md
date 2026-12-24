---
id: count-with-the-shell
title: Let the shell count
module: your-shell
concept: "Arithmetic with $(( ))"
introduces: ["$(( ))"]
reuses: [variables, echo, cat, "*"]
check: answer
answer_label: Number of mugs
expected_answer: "11400"
---

## Story

A truck with coffee mugs has arrived. Fatima from the warehouse needs one number for the stock list:
how many mugs can be sold? The delivery note gives pallets, boxes per pallet and mugs per box. Some
of the boxes fell off the truck.

## Goal

Read `~/delivery-note.txt`. Work out how many mugs are left without the damaged boxes, and enter
that number. A damaged box is lost with **everything in it**. Let Bash do the arithmetic.

## Hint 1

First find out how many good boxes there are: all the boxes on the pallets, without the damaged
ones. Then multiply by the mugs in a box.

## Hint 2

`echo 14 * 36` doesn't calculate. Try it: the `*` is a wildcard, so you get file names. Between
`$((` and `))` Bash treats what you write as arithmetic: `echo $((14 * 36))`. The signs are `+`,
`-`, `*` and `/`.

## Hint 3

Multiplication comes before subtraction, as at school, so the boxes need brackets of their own:
`echo $(((PALLETS * BOXES - DAMAGED) * MUGS))`. Put in the four numbers from the note.

## Explanation

**`$((…))`** is arithmetic: Bash calculates what is between the double brackets and puts the result
in its place.

```sh
echo $((14 * 36))                # 504 boxes on the pallets
echo $((14 * 36 - 29))           # 475 of them are fine
echo $(((14 * 36 - 29) * 24))    # 11400 mugs
```

Without the inner brackets, `14 * 36 - 29 * 24` is `504 - 696`: minus 192 mugs. Inside the double
brackets the `*` is always multiplication, never a wildcard, and spaces don't matter.

Outside of them Bash works with **text**, even if it looks like a number:

```sh
good=475
echo $good+100        # prints 475+100
echo $((good + 100))  # prints 575
```

Variables work inside the brackets, and there you may leave out the `$`. The result can go into a
variable as well: `mugs=$((good * 24))`.

Two limits to know:

- There are only **whole numbers**. `$((7 / 2))` is `3`, the remainder is dropped. `%` gives you that
  remainder: `$((7 % 2))` is `1`.
- A number that starts with `0` is read in base 8 (octal). `$((010 + 1))` is `9`, and `$((08 + 1))`
  is an error.

Don't mix up the two that look alike: `$(…)` runs a command, `$((…))` calculates.
