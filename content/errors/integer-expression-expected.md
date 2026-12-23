---
title: "[: integer expression expected"
description: "-eq, -gt and the like compare whole numbers, and one of the two values isn't one: empty, a word, a decimal or with a hidden character."
category: Scripts
keywords: ["integer expected", "[: : integer expression expected", "[: Illegal number:", "compare decimals in bash", "compare numbers", "-gt with float", "invalid integer"]
related: [syntax/compare-numbers, syntax/test, commands/bc, errors/arithmetic-syntax-error, errors/unary-operator-expected]
exercises: [compare-numbers, beyond-whole-numbers]
setup: |
  printf 'lamp,12\r\ndesk,3\r\n' > stock.csv
  printf 'lamp\ndesk\nchair\n' > orders.txt
---

## What it means

```run
price=29.90
[ "$price" -gt 20 ] && echo "expensive"
```

```output
-bash: [: 29.90: integer expression expected
```

An integer is a whole number. The value between the colons isn't one. From version 5.3 on, Bash says
`integer expected`. In `sh` on Debian and Ubuntu, it's `Illegal number`.

The test counts as failed, and the script goes on as if the price weren't higher than 20. So this
message is never harmless.

## A decimal number

Bash can't compare those. `awk` and `bc` can:

```run
if awk -v p="$price" 'BEGIN { exit !(p > 20) }'; then echo "expensive"; fi
[ "$(echo "$price > 20" | bc)" = 1 ] && echo "expensive"
```

```output
expensive
expensive
```

`awk` ends successfully if the comparison is true, `bc` prints 1. If the part after the point doesn't
matter, cut it off:

```run
[ "${price%.*}" -ge 20 ] && echo "20 or more"
```

```output
20 or more
```

## Nothing between the colons

`[: : integer expression expected` means that the value is empty:

```run
stock=
[ "$stock" -gt 0 ] && echo "in stock"
```

```output
-bash: [: : integer expression expected
```

Find out why: a typo in the name, a missing argument, a command that printed nothing. If an empty value
should count as 0, write `"${stock:-0}"`.

## The number looks right

Print the value with `declare -p`. It shows what's hidden:

```run
stock=$(grep lamp stock.csv | cut -d , -f 2)
declare -p stock
```

```output
declare -- stock=$'12\r'
```

The file comes from Windows, and its `\r` at the end of the line became part of the number. Remove it:

```run
stock=$(grep lamp stock.csv | cut -d , -f 2 | tr -d '\r')
[ "$stock" -gt 10 ] && echo "enough"
```

```output
enough
```

Another usual cause is the file name in the output of `wc -l FILE`:

```run
count=$(wc -l orders.txt)
[ "$count" -gt 2 ] && echo "busy"
```

```output
-bash: [: 3 orders.txt: integer expression expected
```

`wc` prints no name if it only gets the input:

```run
count=$(wc -l < orders.txt)
[ "$count" -gt 2 ] && echo "busy"
```

```output
busy
```

## Check a value from outside

What a person types or a file contains can be anything. Let only digits pass:

```run
answer='about ten'
if [[ $answer =~ ^[0-9]+$ ]]; then
  echo "ok"
else
  echo "please enter a whole number"
fi
```

```output
please enter a whole number
```

## Usual mistakes

- **`count=$(grep -c ERROR shop.log || echo 0)`.** `grep -c` prints its own 0 when nothing matches, and
  fails, so the value is two lines, `0` and `0`. Write `|| true` instead of `|| echo 0`.
- **`-eq` for text.** To compare words, use `=`: `[ "$status" = open ]`.
- **`=` or `>` for numbers.** `[ 05 = 5 ]` is false, because the texts differ, and `[ 10 > 9 ]` creates
  a file called `9`.
- **`[[ ]]` as a remedy.** `[[ $word -gt 3 ]]` gives no message, because a word is taken for the name of a
  variable there, and counts as 0 if there is none. A decimal still fails, with
  [invalid arithmetic operator](/errors/arithmetic-syntax-error/).
