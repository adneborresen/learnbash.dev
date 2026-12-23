---
id: beyond-whole-numbers
title: Beyond whole numbers
module: data-in-bash
concept: "Calculating with decimals: bc"
introduces: [bc]
reuses: ["$(( ))", "$( )", "|", "<<<", echo, "$1", quoted variables]
check: state
edit: [unit-price.sh]
other_ways:
  rounded-with-printf: "`bc` works out more decimals, and `printf` rounds them to two. It also prints the zero in 0.38."
---

## Story

On the shelf labels, the shop has to show what a single piece costs, next to the price of the pack.
Jamal works it out with `~/unit-price.sh`: first the price of the pack, then the number of pieces. For
24 candles at 31.20 euros, he gets an error message. When he leaves out the cents, the script says
`1 EUR each`. A label with that on it would be wrong by 30 cents.

## Goal

Change `~/unit-price.sh` so that it calculates with euros and cents, and always shows **two
decimals**:

| Command | Prints |
|---|---|
| `./unit-price.sh 31.20 24` | `1.30 EUR each` |
| `./unit-price.sh 20 8` | `2.50 EUR each` |
| `./unit-price.sh 100 3` | `33.33 EUR each` |

- Longer results may be rounded or simply cut off after two decimals. Both are fine here.
- For a price below one euro, `.37` is as good as `0.37`.

## Hint 1

`$(( ))` stops at the decimal point, because Bash itself only knows whole numbers. You need a program
that can calculate. It reads its calculation from its input, so you know how to give it one, and how to
use what it prints.

## Hint 2

`bc` is a small calculator: `echo "2.5 * 3" | bc` prints `7.5`. When it divides, it drops the decimals
too, unless you tell it how many to keep. `scale=2;` in front of the calculation asks for two.

## Hint 3

The last line of the script becomes two:

```sh
price=$(echo "scale=2; $1 / $2" | bc)
echo "$price EUR each"
```

## Explanation

Bash can't calculate with decimals. `$((31.20 / 24))` gives a `syntax error: invalid arithmetic
operator`, and `$((31 / 24))` gives `1`. **`bc`** can. It is a separate program that reads calculations
from its input and prints the results:

```sh
echo "scale=2; 31.20 / 24" | bc
bc <<< "scale=2; 31.20 / 24"
```

Both lines print `1.30`. Variables work because Bash fills them in before `bc` sees the text. Use double
quotes: without them, a `*` would turn into file names.

**`scale`** is the number of decimals that `bc` keeps when it divides. It starts at 0, which is the
usual trap:

| Calculation | Result |
|---|---|
| `31.20 / 24` | `1` |
| `scale=2; 31.20 / 24` | `1.30` |
| `scale=2; 4.50 / 12` | `.37` |
| `12.90 + 3.5` | `16.40` |

The setting only lasts until `bc` ends, so it belongs in the same text as the calculation. Adding and
subtracting are always exact. Multiplying isn't: without a `scale`, `2.5 * 2.5` is `6.2`.

`bc` cuts off instead of rounding, and it leaves out the zero before the point. 4.50 / 12 is really
0.375. Calculate with more decimals and let `printf` round:

```sh
printf '%.2f EUR each\n' "$(echo "scale=6; $1 / $2" | bc)"     # 0.38 EUR each
```

`bc` can also compare, which `(( ))` can't do with decimals. It prints 1 for yes and 0 for no:

```sh
if (( $(echo "$price > 9.99" | bc) )); then
```

If something is wrong, `bc` prints a message such as `syntax error` or `Divide by zero`. Its exit status
is 0 all the same, so check your numbers before you hand them over. A decimal comma, as in `31,20`, is
such an error.

For money there is another way: calculate in cents. `$((3120 / 24))` is 130, and Bash manages that
alone.
