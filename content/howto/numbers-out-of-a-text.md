---
title: How do I get the numbers out of a text?
description: Extract the first number, all numbers or only the digits from a Bash variable or a file.
category: Text and variables
keywords: [extract number from string, find digits, only digits, get number from text, parse number, first number in line, remove non-numeric characters, decimal number from string]
related: [syntax/regex-match, commands/grep, howto/is-it-a-number, howto/text-between-two-marks, howto/sum-a-column]
exercises: [just-the-match, any-digit]
setup: |
  printf 'Oslo -3.5 degrees, wind 12\nLeeds 8 degrees, wind 21.5\n' > weather.txt
---

```run
text="Order 1042: 3 lamps, 1 desk"
if [[ $text =~ [0-9]+ ]]; then
  number=${BASH_REMATCH[0]}
  echo "$number"
fi
```

```output
1042
```

`[0-9]+` means one or more digits in a row. `=~` finds the first place that matches, and Bash puts what it found into
`BASH_REMATCH[0]`.

## A certain number

Say what stands next to it, and put the number itself in round brackets. What they matched is in `BASH_REMATCH[1]`:

```run
pattern='([0-9]+) lamp'
[[ $text =~ $pattern ]] && echo "${BASH_REMATCH[1]} lamps"
```

```output
3 lamps
```

The pattern contains a space, so it's easier to keep it in a variable. After `=~`, the variable stands without quotes.

## All numbers

`grep -o` prints every match on a line of its own. `mapfile` makes a list of them:

```run
mapfile -t numbers < <(grep -oE '[0-9]+' <<< "$text")
echo "${#numbers[@]} numbers, the last is ${numbers[-1]}"
```

```output
3 numbers, the last is 1
```

## Decimals and negative numbers, from a file

```run
grep -oE -e '-?[0-9]+([.][0-9]+)?' weather.txt
```

```output
-3.5
12
8
21.5
```

`-?` allows a minus sign, and `([.][0-9]+)?` a point with more digits. `-e` is needed because the pattern begins with a
dash. In a text such as `A-1042`, the dash would count as a minus sign too.

## Only the digits

For a phone number or a price with extra characters, remove everything that isn't a digit:

```run
phone="+47 22 33 44 55"
echo "${phone//[!0-9]/}"
```

```output
4722334455
```

## Usual mistakes

- **`${text//[!0-9]/}` on a text with several numbers** glues them together: the order above becomes `104231`.
- **`1,250` with a comma** counts as two numbers. Remove the commas first: `${text//,}`.
- **A number such as `007`.** Before you calculate with it, write `10#` in front, or Bash takes it for an
  [octal number](/errors/value-too-great-for-base/): `$(( 10#$number + 1 ))`.
- **`BASH_REMATCH` without a match** is empty. Use it only after `=~` was true, as in the `if` above.
