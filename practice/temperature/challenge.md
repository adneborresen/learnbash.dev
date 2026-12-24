---
id: temperature
title: Celsius and Fahrenheit
kind: script
level: Easy
topics: [conditions, variables]
check: state
edit: [convert]
---

## Task

Recipes from America say 350F, the oven at home only knows Celsius. Write `~/convert`, which turns
one into the other. The letter at the end says what it is given:

```sh
./convert 21C        # prints 69.8F
./convert 350F       # prints 176.7C
```

- °F = °C × 9 / 5 + 32, and °C = (°F − 32) × 5 / 9.
- The input can have decimals (`36.6C`) and be below zero (`-12C`). The letter may be small: `21c`.
- The result is rounded to **one decimal**, which is always shown, followed by a capital `F` or `C`:
  `32.0F`, `0.4C`.
- Anything else (`21`, `21K`, `warmC` or no argument at all) gives a message on the error output,
  nothing on the normal output, and exit status 1.

## Hint 1

There are three separate jobs: look at the last character to decide which way to convert, take it
off to get the number, and calculate. Bash itself only calculates with whole numbers, so you need
another program for the last one.

## Hint 2

`case $1 in *[Cc]) … ;; *[Ff]) … ;; esac` looks at the end of the argument, and `${1%?}` is the
argument without its last character. `echo "$number * 9 / 5 + 32" | bc -l` calculates with decimals,
and `printf '%.1fF\n' "$result"` rounds. For the nonsense: a number looks like
`^-?[0-9]+(\.[0-9]+)?$`.

## Explanation

The two directions differ only in the formula and the letter:

```sh
number=${1%?}
case $1 in
  *[Cc]) printf '%.1fF\n' "$(echo "$number * 9 / 5 + 32" | bc -l)" ;;
  *[Ff]) printf '%.1fC\n' "$(echo "($number - 32) * 5 / 9" | bc -l)" ;;
esac
```

`$(( ))` can't do this. It knows only whole numbers: it stops with an error at `36.6`, and
`(100 - 32) * 5 / 9` gives 37 instead of 37.8.

`bc` calculates with decimals, but it doesn't round. With `scale=1` it cuts the rest off, so 100F
would become 37.7C. It also leaves out the zero in front of the point: `-.5`. `bc -l` keeps 20
decimals, and `printf '%.1f'` then does both properly: it rounds, and it writes the zero.

Check the input before calculating. `bc` takes a word like `warm` for the name of a variable, and
`awk` for a text without a number in it. For both it counts as 0, and the script would claim that
`warmC` is 32.0F.

With `awk`, one program does the calculating and the formatting:

```sh
awk -v c="$number" 'BEGIN { printf "%.1fF\n", c * 9 / 5 + 32 }'
```
