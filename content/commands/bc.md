---
title: bc
description: Calculates with decimals and very large numbers, which Bash itself can't do.
category: Data and calculation
keywords: [calculator, decimal numbers, floating point in bash, divide, calculate on the command line, compare decimals, square root, calculator in terminal]
usage: bc [OPTION]... [FILE]...
options:
  - flags: ["-l", "--mathlib"]
    text: "Calculate with 20 decimals and add functions: s (sine), c (cosine), a (arctangent), l (logarithm) and e (exponential)."
  - flags: ["-q", "--quiet"]
    text: Don't show the welcome text.
  - flags: ["-i", "--interactive"]
    text: Wait for calculations from the keyboard, even when the input isn't a terminal.
related: [syntax/arithmetic, commands/awk, commands/printf, commands/expr, syntax/coproc]
exercises: [beyond-whole-numbers, temperature]
setup: |
  printf '24.90\n180.00\n45.50\n' > prices.txt
---

## Calculate with decimals

Bash only knows whole numbers: `$((10 / 4))` gives 2. Send the calculation to `bc` instead:

```run
echo '24.90 * 3' | bc
bc <<< '1.5 + 2.25'
```

```output
74.70
3.75
```

Both forms do the same. Put the calculation in quotes, because `*` and parentheses mean something to the
shell. With variables, use double quotes: `echo "$price * $quantity" | bc`.

## Set `scale` to keep the decimals

`scale` is the number of decimals a division keeps. It starts at 0, so without it the decimals are
lost:

```run
echo '10 / 4' | bc
echo 'scale=2; 10 / 4' | bc
```

```output
2
2.50
```

The statements are separated by `;`. `bc -l` sets `scale` to 20.

Multiplying cuts off as well: without `scale`, the result has no more decimals than the numbers you put
in. The exact result here is 59.4881:

```run
echo '49.99 * 1.19' | bc
echo 'scale=4; 49.99 * 1.19' | bc
```

```output
59.48
59.4881
```

## Round the result

`bc` never rounds, and it leaves out a zero in front of the point. So keep more decimals than you need, and
let `printf` do the rest:

```run
echo 'scale=2; 2 / 3' | bc
printf '%.2f\n' "$(echo '2 / 3' | bc -l)"
```

```output
.66
0.67
```

## Save the result

```run
net=49.99
total=$(echo "$net * 1.19" | bc -l)
printf 'Total: %.2f\n' "$total"
```

```output
Total: 59.49
```

## Compare decimals

A comparison gives 1 if it's true and 0 if not. That fits into `(( ))`, which can't compare decimals
itself:

```run
load=0.75
if (( $(echo "$load > 0.5" | bc) )); then echo "busy"; fi
```

```output
busy
```

## Add up a column

`paste` puts a plus between the lines, and `bc` does the rest:

```run
paste -sd + prices.txt | bc
```

```output
250.40
```

## Large numbers, roots and other bases

```run
echo '2 ^ 100' | bc
echo 'scale=3; sqrt(2)' | bc
echo 'obase=2; 10' | bc
echo 'ibase=16; FF' | bc
```

```output
1267650600228229401496703205376
1.414
1010
255
```

`obase` is the base of the result (2 for binary, 16 for hexadecimal), `ibase` that of the input.
Hexadecimal letters must be capitals.

## As a calculator

`bc` alone waits for calculations, one per line. `quit` or Ctrl+D ends it. `last` is the previous result.

## If there is no `bc`

Many systems don't install it by default. On Debian and Ubuntu, `sudo apt install bc` adds it. `awk` is
nearly always there:

```run
awk 'BEGIN { printf "%.2f\n", 10 / 4 }'
```

```output
2.50
```

## Usual mistakes

- **`(standard_in) 1: syntax error`**: a variable was empty, or there's a comma instead of a point.
- **The result is 0.** Either `scale` is missing, or a name is misspelt: `bc` takes an unknown name as 0
  without a word.
- **It says `Divide by zero`, but the script goes on.** The exit status is 0 all the same. Check the
  divisor first.
- **`%` gives something like `.01`.** With `scale` set, or with `-l`, the remainder is calculated from a
  division with decimals. Use `scale=0; 7 % 3`.
- **`ibase` before `obase`.** After `ibase=16`, all numbers are read as hexadecimal, also the one behind
  `obase=`. Set `obase` first.
