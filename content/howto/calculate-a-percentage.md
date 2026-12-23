---
title: How do I calculate a percentage in Bash?
description: "Work out how many per cent a number is of another in Bash, rounded or with decimals, for each line of a file, and without dividing by zero."
category: Numbers and dates
keywords: [percent, percentage, per cent, ratio, share of total, progress in percent, percent increase, discount, "result is always 0", division by zero]
related: [syntax/arithmetic, howto/calculate-with-decimals, howto/round-a-number, howto/sum-a-column, errors/division-by-0]
exercises: [count-with-the-shell, beyond-whole-numbers, totals-per-name]
setup: |
  printf 'Oslo 45\nLeeds 120\nRome 35\n' > sales.txt
---

```run
sold=45
all=120
echo "$(( 100 * sold / all )) %"
```

```output
37 %
```

Multiply first, then divide. Bash only knows whole numbers, so `sold / all` alone would already be 0.

## Rounded

45 of 120 is exactly 37.5 per cent. Bash cuts off what's behind the point. Add half of the total before dividing, and you
get the nearest number:

```run
echo "$(( (100 * sold + all / 2) / all )) %"
```

```output
38 %
```

This works for numbers from 0 up, not for negative ones.

## With decimals

`awk` calculates with them, and is installed nearly everywhere:

```run
awk -v part="$sold" -v all="$all" \
  'BEGIN { printf "%.1f %%\n", 100 * part / all }'
```

```output
37.5 %
```

`%.1f` means one digit after the point, `%%` is the percent sign itself. To keep the result, put the command in
`percent=$( … )`. Here `sold` and `all` may be decimals too.

## When the total can be 0

On a day without orders, the division fails with [division by 0](/errors/division-by-0/). Look first:

```run
sold=0
all=0
if (( all > 0 )); then
  echo "$(( 100 * sold / all )) %"
else
  echo "nothing to count"
fi
```

```output
nothing to count
```

## The share of each line

`awk` reads the file twice: the first time to add up the second column, the second time to print the shares.

```run
awk 'NR == FNR { sum += $2; next }
  { printf "%-6s %5.1f %%\n", $1, 100 * $2 / sum }' sales.txt sales.txt
```

```output
Oslo    22.5 %
Leeds   60.0 %
Rome    17.5 %
```

`NR == FNR` is only true while the first of the two files is being read.

## More, less, and per cent of a number

| Question | Calculation | Result |
|---|---|---|
| From 80 to 92 orders: how many per cent more? | `$(( 100 * (92 - 80) / 80 ))` | 15 |
| What is 20 % of 450? | `$(( 450 * 20 / 100 ))` | 90 |
| 450 with 20 % off | `$(( 450 * (100 - 20) / 100 ))` | 360 |

If there are fewer orders than before, the result in the first row is negative.

## Usual mistakes

- **`$(( sold / all * 100 ))`** is 0 for everything below 100 per cent.
- **`printf "$percent%\n"`** gives `invalid format character`. In a format, write `%%`: `printf '%d%%\n' "$percent"`.
- **`%` in `$(( ))`** has nothing to do with per cent. `7 % 3` is what remains of the division, 1.
- **The rounded shares don't add up to 100.** Three equal parts are 33, 33 and 33. That's normal: calculate the sum from
  the real numbers.
- **`[ 37.5 -gt 30 ]`** says [integer expression expected](/errors/integer-expression-expected/). To compare, use the
  whole number from the first example.
