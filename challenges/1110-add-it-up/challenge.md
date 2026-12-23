---
id: add-it-up
title: Add it up
module: regex-sed-awk
concept: "Adding up a column with awk"
introduces: [END]
reuses: ["awk -F", "tail -n +", "|", head, quoting]
check: answer
answer_label: Parcels in 2026
expected_answer: "9202"
other_ways:
  all-in-awk: '`NR` is the number of the line. The condition `NR > 1` leaves out the first one, so `tail` is not needed.'
---

## Story

The courier gives a discount to shops that send 10,000 parcels a year. Ifeoma would like to phone them and
ask for it, but first she wants to be sure. How many parcels did the shop send in 2026? In
`~/parcels.txt` there is a line for each country, with the numbers for two years.

## Goal

Add up the parcels of the year **2026** for all countries in `~/parcels.txt`, and enter the total.

First look at how the file is built, with `head ~/parcels.txt`.

## Hint 1

Go through the lines and keep a running total, as you would on paper: add the number of each country to
it, and look at it after the last one. And is every line in this file a country?

## Hint 2

`awk` has variables. `{ total += $3 }` adds the third field of every line to `total`. The variable starts
out empty, and it has no `$` in front.

An action behind the word `END` runs only once, after the last line. That's the place to print the
total.

The first line has the titles of the columns. You know a way to begin at the second one.

## Hint 3

Put the action from hint 2 where the three dots are:

```sh
tail -n +2 ~/parcels.txt | awk -F ';' '{ ... } END { print total }'
```

## Explanation

The program has two parts. The first runs for every line, the second once at the end:

```sh
awk -F ';' '{ total += $3 } END { print total }'
```

`total += $3` is short for `total = total + $3`. You don't have to create the variable first. An unused
variable in `awk` is empty, and in a calculation that counts as 0.

In `awk`, a `$` always means a field. So a variable is just `total`. `$total` would be "the field whose
number is in `total`", and that is usually an empty one.

What happens with the first line `country;2025;2026`? `awk` doesn't know that it's a title. It sees a 2026 in
the third field and adds it, like any other number. The total would have been 11,228 instead of 9,202, and
Ifeoma would have asked for a discount that the shop isn't entitled to. If the title were a word, such
as `parcels`, the sum would be right all the same, because words count as 0. An average wouldn't be,
because it is divided by the number of lines. So leave the header out, whatever it says. `awk` can do that
itself, as you will see later in this part.

Small changes to the program answer other questions. Here is what they print if the header is left out:

| Program | Prints |
|---|---|
| `{ total += $3 } END { print total }` | the sum |
| `{ total += $3; n++ } END { print total / n }` | the average; `n++` adds 1 for each line |
| `$3 > 500 { n++ } END { print n }` | how many countries got more than 500 parcels |
| `{ total += $3; print total }` | the running total, one line after the other |
| `{ total = $3 } END { print total }` | only the last value, because `=` replaces the one before |

You could write the same as a loop in Bash. But Bash is much slower with long files, and it can't add
12.50 and 0.99. `awk` calculates with decimals.
