---
title: How do I calculate with decimals in Bash?
description: "Multiply, divide and compare numbers such as 24.95 in Bash, with bc or awk, and round the result to two decimals."
category: Numbers and dates
keywords: [floating point, float, decimal numbers, division with decimals, bash division returns 0, percentage, bc, invalid arithmetic operator]
related: [commands/bc, howto/round-a-number, syntax/arithmetic, commands/awk]
exercises: [beyond-whole-numbers, temperature]
---

```run
price=24.95
quantity=3
echo "$price * $quantity" | bc -l
```

```output
74.85
```

Bash itself only has whole numbers: `$(( 10 / 4 ))` gives 2, and `$(( 24.95 * 3 ))` is an error. `bc` is a
small calculator that reads the calculation as text. `-l` makes a division keep its decimals. Without it, `bc`
also says that 10 / 4 is 2.

## Keep the result, with two decimals

`$( )` puts the result in a variable. `bc` doesn't round, so leave that to `printf` at the end:

```run
share=$(echo "100 / 3" | bc -l)
echo "$share"
printf '%.2f\n' "$share"
```

```output
33.33333333333333333333
33.33
```

[How do I round a number?](/howto/round-a-number/) has more, such as rounding up.

## If `bc` isn't installed

Small systems often lack it, but nearly all have `awk`. Hand the variables over with `-v`:

```run
awk -v p="$price" -v q="$quantity" 'BEGIN { printf "%.2f\n", p * q }'
```

```output
74.85
```

## Compare two decimals

`bc` prints 1 if a comparison is true and 0 if not, and `(( ))` understands that:

```run
temperature=21.5
if (( $(echo "$temperature > 20" | bc -l) )); then
  echo "Turn the heating off."
fi
```

```output
Turn the heating off.
```

## Money: count in cents

If all amounts have two decimals, store them as whole numbers of cents. Then Bash can add and compare them
alone, and nothing has to be rounded. Only the output puts the point back:

```run
cents=2495
total=$(( cents * 3 ))
printf '%d.%02d\n' "$(( total / 100 ))" "$(( total % 100 ))"
```

```output
74.85
```

## Usual mistakes

- **`syntax error: invalid arithmetic operator (error token is ".95 * 3")`**: a decimal ended up in `$(( ))`.
  Use `bc`. More about this message: [arithmetic syntax error](/errors/arithmetic-syntax-error/).
- **`(standard_in) 1: syntax error`** comes from `bc`. A variable was empty, or the number has a comma instead
  of a point. `${price/,/.}` replaces it.
- **The result is `.5` instead of `0.5`.** That's how `bc` writes it. `printf '%.2f\n'` adds the zero.
- **`print` in `awk` shortens large results**: 1234568.89 becomes `1.23457e+06`. Use `printf` with `%.2f`.
