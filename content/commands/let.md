---
title: let
description: Calculates with whole numbers and stores the result in a variable.
category: Shell built-ins
keywords: [arithmetic, calculate, increment a variable, add numbers, counter, math]
usage: let EXPRESSION...
options: []
related: [syntax/arithmetic, commands/expr, commands/bc, commands/declare]
exercises: [count-with-the-shell]
---

## Calculate

```run
stock=12
let stock=stock-5
let 'boxes = stock / 2'
echo "$stock $boxes"
```

```output
7 3
```

Variables need no `$`. Division drops the rest: 7 / 2 is 3. With spaces, or with characters such as `*`, `<`
or `(`, quote the whole expression.

`(( … ))` does exactly the same without quotes, and is what most scripts use:

```run
((stock = stock * 2))
echo "$stock"
echo "$((stock + 1))"
```

```output
14
15
```

`$(( … ))` gives you the result as text. That form works in every shell; `let` and `(( ))` don't exist in
plain `sh`.

## Count

```run
count=0
let count++
let count+=10
echo "$count"
```

```output
11
```

| Operator | Meaning |
|---|---|
| `+ - * / %` | plus, minus, times, divided by, remainder |
| `**` | to the power of |
| `= += -= *=` | assign; add to, subtract from, multiply |
| `++ --` | one more, one less |
| `< <= > >= == !=` | compare: 1 for true, 0 for false |

## The exit status

`let` fails (status 1) when the result is 0, even though nothing went wrong. It's meant for conditions, where
0 means "no":

```run
let 'stock > 10' && echo "enough"
let 'rest = 10 - 10'; echo "$?"
```

```output
enough
1
```

In a script with `set -e`, this ends the script: `count=0; let count++` gives 0 and stops it.
`count=$((count + 1))` never does.

## Usual mistakes

- **`let total = 5`** gives `syntax error: operand expected`. Without quotes, there are no spaces around `=`.
- **`let price=1.5`** gives `invalid arithmetic operator`. Bash has no decimals. Use [`bc`](/commands/bc/) or
  `awk`, or calculate in pence.
- **`let month=08`** gives `value too great for base`: a number that starts with 0 is taken as octal, which
  has no 8. Write `10#08`.
- **`let big=stock>10` without quotes** compares nothing: the shell writes to a file called `10`, and `big` gets
  the value of `stock`. Write `let 'big = stock > 10'`.
