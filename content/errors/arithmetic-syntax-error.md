---
title: "syntax error: invalid arithmetic operator"
description: Bash can't calculate with this value. It only knows whole numbers, without decimals, units or spaces.
category: Syntax errors
keywords: ["arithmetic syntax error", "syntax error: operand expected", "syntax error in expression", "error token is", "arithmetic expression: expecting EOF", "arithmetic expression: expecting primary", "decimal numbers in bash", "floating point", "bash calculate"]
related: [syntax/arithmetic, commands/bc, errors/value-too-great-for-base, errors/integer-expression-expected, errors/division-by-0]
exercises: [count-with-the-shell, beyond-whole-numbers]
setup: |
  printf 'lamp,12\r\ndesk,3\r\n' > stock.csv
---

## What it means

Between `$((` and `))`, Bash found something that isn't part of a calculation:

```run
echo $((29.90 * 2))
```

```output
-bash: 29.90 * 2: syntax error: invalid arithmetic operator (error token is ".90 * 2")
```

The message first shows the whole calculation, then the *error token*: the rest from the point where
Bash gave up. Here that's the decimal point. From version 5.3 on, it says `arithmetic syntax error`. In
`sh` on Debian and Ubuntu, it's `arithmetic expression: expecting EOF`.

The same rules apply in `(( ))`, in `let`, in `[[ $a -gt $b ]]` and in `${name:START:LENGTH}`.

## Decimals

Bash calculates with whole numbers only. Use `bc` or `awk`:

```run
echo '29.90 * 2' | bc
awk 'BEGIN { print 29.90 * 2 }'
```

```output
59.80
59.8
```

For money, calculating in cents avoids decimals altogether: `echo $((2990 * 2))`.

## A value that isn't a number

If the calculation has a variable in it, look at its value. `declare -p` shows it with everything that
would otherwise be invisible:

```run
stock=$(cut -d , -f 2 stock.csv | head -n 1)
declare -p stock
```

```output
declare -- stock=$'12\r'
```

The `\r` comes from a file written on Windows. It moves the cursor back to the start of the line, so the
end of the message covers its beginning:

```
")syntax error: invalid arithmetic operator (error token is "
```

Remove it when reading the file:

```run
stock=$(cut -d , -f 2 stock.csv | head -n 1 | tr -d '\r')
echo $((stock * 2))
```

```output
24
```

Units and thousands separators have to go as well:

```run
price='1 200 EUR'
echo $((price + 1))
```

```output
-bash: 1 200 EUR: syntax error in expression (error token is "200 EUR")
```

```run
price=${price//[^0-9]/}
echo $((price + 1))
```

```output
1201
```

`${price//[^0-9]/}` removes everything that isn't a digit. With `29.90`, that would give `2990`.

## operand expected

An operand is one of the numbers. Here the second is missing:

```run
echo $((5 + ))
```

```output
-bash: 5 + : syntax error: operand expected (error token is "+ ")
```

In a script, a variable was probably empty: `$((5 + $extra))`. Write its name without `$`. An empty or
missing variable then counts as 0:

```run
extra=
echo $((5 + $extra))
echo $((5 + extra))
```

```output
-bash: 5 + : syntax error: operand expected (error token is "+ ")
5
```

If 0 would be wrong, check the value first: `[[ $extra =~ ^[0-9]+$ ]] || exit 1`.

## Usual mistakes

- **A wrong result without a message.** Text counts as a variable name, and an unknown one as 0:
  `$((abc + 1))` is 1. And a date is a subtraction: `$((2026-03-31))` is 1992.
- **A comma as the decimal sign.** `$((1,5 * 2))` is 10: the comma separates two calculations, and only
  the last one counts.
- **`$(5 + 3)`** with single brackets runs a command called `5`. Arithmetic needs two.
- **The script goes on** after the message, in Bash 5.2 even with `set -e`. If a wrong number would do
  harm, check the value before you calculate.
