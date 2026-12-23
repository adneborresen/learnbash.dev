---
title: How do I round a number in Bash?
description: "Round to two decimals or to a whole number with printf, round a division up or down, and what happens to an exact half."
category: Numbers and dates
keywords: [round to two decimals, round up, round down, ceiling, floor, ceil, printf %.2f, cut off decimals, nearest integer]
related: [commands/printf, howto/calculate-with-decimals, syntax/arithmetic, commands/numfmt]
exercises: [neat-columns, beyond-whole-numbers, average-per-shop]
---

```run
weight=74.8512
printf '%.2f\n' "$weight"
printf '%.0f\n' "$weight"
```

```output
74.85
75
```

The digit after the point says how many decimals to keep. `printf` is part of Bash, and unlike `$(( ))` it can
read decimals. To store the result instead of printing it, name a variable after `-v`:

```run
printf -v rounded '%.1f' "$weight"
echo "about $rounded kg"
```

```output
about 74.9 kg
```

## Round a division of whole numbers

`$(( 55 / 12 ))` cuts off the rest, so it always rounds down. Add something before you divide to get the
nearest number, or to round up. 12 lamps fit in a box:

```run
box=12
for lamps in 50 55; do
  down=$(( lamps / box ))
  nearest=$(( (lamps + box / 2) / box ))
  up=$(( (lamps + box - 1) / box ))
  echo "$lamps lamps: down $down, nearest $nearest, up $up"
done
```

```output
50 lamps: down 4, nearest 4, up 5
55 lamps: down 4, nearest 5, up 5
```

To pack all lamps, you need as many boxes as the last number says. This works for numbers from 0 up, not for negative
ones.

## Round a decimal up or down

`awk` cuts off decimals with `int()`. Compare with the original, and add or take away 1 if something was lost:

```run
awk -v n=4.2 'BEGIN { print int(n) + (n > int(n)) }'
awk -v n=4.8 'BEGIN { print int(n) - (n < int(n)) }'
```

```output
5
4
```

The first line rounds up, the second down, also for negative numbers. If you only want to drop the decimals, Bash
can do it with the text: `${weight%.*}` is `74`.

## Round to tens or hundreds

```run
visitors=1267
echo "about $(( (visitors + 50) / 100 * 100 )) visitors"
```

```output
about 1300 visitors
```

Add half of the step, divide, and multiply again.

## Usual mistakes

- **`printf '%.0f\n' 2.5` prints 2, but 3.5 becomes 4.** An exact half goes to the even neighbour, so that many
  roundings don't all push in the same direction. For prices with their own rules, count in cents and use the
  division above.
- **`printf '%.2f\n' 1.005` prints `1.00`.** The computer stores the nearest number it can, and that's a tiny bit
  less than 1.005.
- **`printf: 2,5: invalid number`**: there's a comma instead of a point. If `2.5` is refused, your language
  settings expect the comma. In scripts, `LC_ALL=C printf '%.2f\n' "$n"` always wants the point.
- **Rounding every step.** Small errors add up. Keep all decimals until the end, then round once.
