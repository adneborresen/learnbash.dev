---
title: "Arithmetic: `$(( ))`"
description: Calculates with whole numbers. $(( )) gives the result, (( )) without the dollar tests or changes a variable.
category: Variables and expansion
keywords: [calculate, add numbers, increment a variable, count up, modulo, remainder, division, maths, "i++", ternary, ternary operator, math]
related: [commands/bc, syntax/compare-numbers, syntax/for-loop, commands/printf, errors/value-too-great-for-base, guides/classic-exercises]
exercises: [count-with-the-shell, compare-numbers, beyond-whole-numbers, fizzbuzz, leap-year]
---

## Calculate

```run
lamps=3
price=24
echo "Total: $((lamps * price))"
total=$((lamps * price + 5))
echo "With postage: $total"
```

```output
Total: 72
With postage: 77
```

Inside the brackets, variables don't need a `$`, spaces don't matter, and `*` is multiplication, not a
wildcard.

| Form | What it does |
|---|---|
| `a + b`, `a - b`, `a * b` | add, subtract, multiply |
| `a / b` | divide; the part after the decimal point is cut off |
| `a % b` | what remains of the division |
| `a ** b` | to the power of |
| `(a + b) * c` | brackets as in mathematics |

## Whole numbers only

```run
echo $((7 / 2))
echo $((7 % 2))
```

```output
3
1
```

7 divided by 2 is 3, and 1 remains. For decimals use another program:

```run
echo "scale=2; 7 / 2" | bc
awk 'BEGIN { printf "%.2f\n", 7 / 2 }'
```

```output
3.50
3.50
```

For percentages, multiply first: `$((done * 100 / total))`. The other way round, `done / total` is
already 0.

## Count up

`(( ))` without a dollar changes variables and prints nothing:

```run
n=0
((n++))
((n += 10))
echo "$n"
```

```output
11
```

`n++` adds 1, `n--` takes 1 away. `n=$((n + 1))` does the same and works in every shell.

## Compare

`(( ))` succeeds when the result is true, so `if` and `while` can use it. Here `<`, `>`, `<=`, `>=`, `==`
and `!=` compare numbers.

```run
stock=9
if ((stock < 10)); then echo "order more"; fi
if ((stock % 2 == 0)); then echo "even"; else echo "odd"; fi
```

```output
order more
odd
```

To choose between two values, there's a short form: a question, `?`, the value for yes, `:`, the value for no. Other languages call
it the ternary operator:

```run
echo "boxes: $((stock > 24 ? 2 : 1))"
```

```output
boxes: 1
```

It only gives numbers. For text, use [`if`](/syntax/if/#on-one-line).

## Leading zeros

A number that begins with 0 is read as octal, a number system with the digits 0 to 7. Months and hours
from `date` often look like this:

```run
month=08
echo $((month + 1))
echo $((10#$month + 1))
```

```output
-bash: 08: value too great for base (error token is "08")
9
```

`10#` says that the number is an ordinary decimal one. Here the `$` is needed.

## Usual mistakes

- **`n+=1`** outside of `(( ))` adds the text `1`: 5 becomes 51. Write `((n += 1))`.
- **`((n++))` with `set -e`.** `n++` gives the old value. When that is 0, `(( ))` reports failure, and the
  script stops. Write `n=$((n + 1))` in such scripts.
- **`$((1.5 + 1))`** is a syntax error. Use `bc` or `awk`, or calculate in cents.
- **A word instead of a number** isn't an error: `$((word + 1))` is 1, because a variable that isn't set
  counts as 0. Check what people type before you calculate with it.
- **`expr` and `let`** are older ways to calculate. You don't need them in Bash.
