---
title: How can I tell whether a text is a number?
description: Check in Bash that an input is a whole number, a negative one or a decimal one, before you calculate with it.
category: Text and variables
keywords: [check if number, is numeric, isdigit, validate input, only digits, check integer, is a string an integer, validate number, positive number, string to int, convert string to number]
related: [syntax/regex-match, guides/regular-expressions, syntax/compare-numbers, errors/integer-expression-expected, howto/numbers-out-of-a-text, howto/calculate-with-decimals]
exercises: [any-digit, how-many-times, temperature]
---

```sh
if [[ $text =~ ^[0-9]+$ ]]; then
  echo "a whole number"
fi
```

`[0-9]+` means one or more digits. `^` and `$` are the beginning and the end of the text, so nothing else may stand
before or after them.

```run
for text in 42 007 -3 4.5 "12 pieces" ""; do
  if [[ $text =~ ^[0-9]+$ ]]; then
    echo "[$text] yes"
  else
    echo "[$text] no"
  fi
done
```

```output
[42] yes
[007] yes
[-3] no
[4.5] no
[12 pieces] no
[] no
```

## Negative numbers and decimals

| Pattern | Accepts |
|---|---|
| `^[0-9]+$` | `42` |
| `^-?[0-9]+$` | `42`, `-3` |
| `^-?[0-9]+([.][0-9]+)?$` | `42`, `-3`, `4.5` |

None of them accepts `+3`, `.5` or `1,000`. The longest one is easier to read in a variable. It must stand without
quotes after `=~`:

```run
number='^-?[0-9]+([.][0-9]+)?$'
for text in 4.5 -3 4,5 1.2.3; do
  [[ $text =~ $number ]] && echo "$text is a number"
done
```

```output
4.5 is a number
-3 is a number
```

Bash itself only calculates with whole numbers. For the others, see
[calculating with decimals](/howto/calculate-with-decimals/).

## A number between two limits

Check the form first, then the value:

```run
percent=085
if [[ $percent =~ ^[0-9]+$ ]] && (( 10#$percent <= 100 )); then
  echo "fine: $(( 10#$percent ))"
fi
```

```output
fine: 85
```

`10#` is there because of the zero in front. Without it, Bash would read `085` as an
[octal number](/errors/value-too-great-for-base/) and complain.

## In `sh`

```run
text=12a
case $text in
  '' | *[!0-9]*) echo "not a number" ;;
  *) echo "a number" ;;
esac
```

```output
not a number
```

The first pattern is an empty text, the second anything that contains a character other than a digit.

## Usual mistakes

- **`(( text ))` or `[[ $text -eq … ]]` as the check.** They take a word for the name of a variable, so `lots` is 0
  and no error. A text from a stranger can even contain a command that Bash then runs. Check with `=~` before.
- **No `^` and `$`.** `[[ "12 pieces" =~ [0-9]+ ]]` is true, because there are digits *somewhere*.
- **Quotes around the pattern.** `=~ "^[0-9]+$"` looks for exactly these characters.
- **Very long numbers.** Bash calculates with numbers up to 9223372036854775807. Beyond that it's wrong without saying
  so: 18446744073709551616 would pass the test for 100 above. `^[0-9]{1,9}$` limits the length as well.

## From text to a number

You don't have to convert anything, unless there's a zero in front: write `$((10#$month + 1))` for a month such as `08`. For Bash, every value is
text, and `$(( ))` reads it as a number:

```run
stock="42"
echo $((stock + 1))
order="12 pieces"
echo $((${order%% *} * 2))
```

```output
43
24
```

[`${order%% *}`](/syntax/string-operations/) is the text up to the first space. A word that isn't a number doesn't give an error: Bash takes it for the
name of a variable, and an unknown one counts as 0. That's why the check comes first.
