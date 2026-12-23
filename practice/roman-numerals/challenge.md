---
id: roman-numerals
title: Roman numerals
kind: script
level: Hard
topics: [loops, arrays]
check: state
edit: [roman.sh]
---

## Task

The shop's new clock has Roman numerals, and the year goes on the back. Write `~/roman.sh`, which
writes a number the Roman way:

```sh
./roman.sh 1987        # prints MCMLXXXVII
```

| I | V | X | L | C | D | M |
|---|---|---|---|---|---|---|
| 1 | 5 | 10 | 50 | 100 | 500 | 1000 |

- The signs are written from the largest to the smallest and added up: `XVII` is 17.
- No sign appears four times in a row. Instead, a smaller sign in front of a larger one is taken
  away from it. There are six of these pairs: `IV` 4, `IX` 9, `XL` 40, `XC` 90, `CD` 400, `CM` 900.
- The script takes whole numbers from **1 to 3999**. Leading zeros change nothing: `./roman.sh 0017`
  prints `XVII`.
- For anything else (`0`, `4000`, `12a`, `3.5` or no argument), there is a message on the error
  output, nothing on the normal output, and exit status 1.

## Hint 1

Do it as you would with coins: use the largest one that still fits, as often as it fits, then go on
with the next smaller one. It gets simple if you treat the six pairs as coins of their own.

## Hint 2

Two arrays of 13 entries in the same order, `values=(1000 900 500 400 …)` and `signs=(M CM D CD …)`.
Go through the positions with `for i in "${!values[@]}"`. Inside, `while ((number >= values[i]))`
appends the sign and takes the value off. For the leading zeros: `$((10#$1))` reads digits as an
ordinary decimal number, whatever they begin with.

## Explanation

```sh
values=(1000 900 500 400 100 90 50 40 10 9 5 4 1)
signs=(M CM D CD C XC L XL X IX V IV I)

for i in "${!values[@]}"; do
  while ((number >= values[i])); do
    roman+=${signs[i]}
    ((number -= values[i]))
  done
done
```

Two lists that belong together, joined by the position: `values[1]` is 900 and `signs[1]` is `CM`.
`"${!values[@]}"` is the list of the positions, 0 to 12.

The trick is in the data, not in the code. With only the seven single signs, 4 becomes `IIII`, and
you need special rules for every 4 and 9. With the pairs in the list, the same simple loop gets them
right, because 9 is tried before 5 and 4 before 1.

An associative array looks tempting, `[1000]=M [900]=CM …`, but its keys come in no useful order,
and here the order is everything. (An ordinary array with these numbers as positions does keep an
order, but the wrong one: from 1 upwards.)

The leading zeros are a trap of their own. In arithmetic, a number that starts with 0 is **octal**,
counted in eights: `$((017))` is 15, and `$((090))` is an error because octal has no 9. `10#` in
front says "this is a decimal number".

A different way needs hardly any arithmetic. Each digit is one of ten patterns, so four small tables
do the job:

```sh
printf -v n '%04d' "$((10#$1))"
thousands=("" M MM MMM)
hundreds=("" C CC CCC CD D DC DCC DCCC CM)
tens=("" X XX XXX XL L LX LXX LXXX XC)
ones=("" I II III IV V VI VII VIII IX)
echo "${thousands[${n:0:1}]}${hundreds[${n:1:1}]}${tens[${n:2:1}]}${ones[${n:3:1}]}"
```
