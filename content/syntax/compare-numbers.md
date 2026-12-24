---
title: "Compare numbers: `(( a < b ))`, `-lt`"
description: Check whether a number is equal to, less than or greater than another one, with (( )) or -eq, -lt and -gt.
category: Tests and decisions
keywords: [greater than, less than, "-eq -ne -lt -gt", equal numbers, integer comparison, between two numbers, compare decimals, compare numbers, number greater than]
related: [syntax/arithmetic, syntax/test, syntax/compare-strings, errors/integer-expression-expected, commands/bc]
exercises: [compare-numbers, beyond-whole-numbers, disk-alarm, leap-year]
---

## In Bash: `(( ))`

```run
stock=9
minimum=10

if (( stock < minimum )); then
  echo "order $(( minimum - stock )) more"
fi
```

```output
order 1 more
```

Inside `(( ))` you write numbers the way you know them. Variables need no `$` there, and spaces are up to
you.

| | In `(( ))` | In `[ ]` and `[[ ]]` |
|---|---|---|
| equal | `==` | `-eq` |
| not equal | `!=` | `-ne` |
| less than | `<` | `-lt` |
| less than or equal | `<=` | `-le` |
| greater than | `>` | `-gt` |
| greater than or equal | `>=` | `-ge` |

## In every shell: `[ ]`

`(( ))` belongs to Bash. In a script that must run with `sh`, use the operators with letters:

```run
if [ "$stock" -lt "$minimum" ]; then echo "order more"; fi
```

```output
order more
```

## Between two numbers

```run
percent=85
if (( percent >= 80 && percent <= 100 )); then echo "nearly full"; fi
```

```output
nearly full
```

## Zero or not

A number alone is true unless it's 0. That suits counters:

```run
errors=0
(( errors )) || echo "no errors"
```

```output
no errors
```

## Compare what a command prints

Put `$( )` around the command:

```run
if (( $(wc -l < /etc/passwd) > 5 )); then echo "more than 5 accounts"; fi
```

```output
more than 5 accounts
```

## Decimals

Bash only calculates with whole numbers:

```run
price=19.95
(( price > 15 ))
```

```output
-bash: ((: 19.95: syntax error: invalid arithmetic operator (error token is ".95")
```

Let `bc` compare. It prints 1 for true and 0 for false, which `(( ))` understands:

```run
if (( $(echo "$price > 15" | bc) )); then echo "free delivery"; fi
```

```output
free delivery
```

`bc` isn't installed everywhere. If you can, count in cents or milliseconds and stay with whole numbers.

## Is it a number at all?

Check input before you compare it. `(( ))` takes a word for the name of a variable, and one that isn't set
counts as 0:

```run
amount=lots
(( amount == 0 )) && echo "'lots' counts as 0"
[[ $amount =~ ^[0-9]+$ ]] || echo "not a whole number: $amount"
```

```output
'lots' counts as 0
not a whole number: lots
```

`^-?[0-9]+$` accepts a minus sign too. The check is also a matter of safety: a text from a stranger can hide a
command in such a way that `(( ))` runs it.

## Usual mistakes

- **`[ $stock > 10 ]` is always true** and creates a file called `10`: `>` is a redirection there. Write `-gt`.
- **`[[ $stock > 10 ]]` compares text**, letter by letter. Then 9 is greater than 10, because `9` comes after
  `1`. The same goes for `==`: `[[ 7 == 07 ]]` is false.
- **[`integer expression expected`](/errors/integer-expression-expected/)**: `[` got something that isn't a
  whole number, often an empty variable.
- **Numbers with a leading zero** count as octal in `(( ))` and `[[ ]]`, so `08` and `09` are errors:
  [`value too great for base`](/errors/value-too-great-for-base/). Write `10#$month` to read it as a decimal number.
- **`(( count = 5 ))`** sets the variable. To compare, write `==`.
