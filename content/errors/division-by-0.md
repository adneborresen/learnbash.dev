---
title: "division by 0"
description: Bash was asked to divide by zero. Usually the variable after the / is empty, not set, or a count of nothing.
category: Scripts
keywords: ["division by zero", "error token is \"0\"", "expr: division by zero", "divide by zero", "modulo", "average of nothing", "percentage bash"]
related: [syntax/arithmetic, commands/bc, commands/expr, errors/arithmetic-syntax-error, syntax/default-values]
exercises: [count-with-the-shell, compare-numbers]
setup: |
  printf 'order,amount\n1041,30\n1042,45\n1043,60\n' > monday.csv
  printf 'order,amount\n' > sunday.csv
---

## What it means

```run
total=135
orders=0
echo "average: $((total / orders))"
```

```output
-bash: total / orders: division by 0 (error token is "orders")
```

Nothing can be divided by zero, so there is no result. The *error token* shows what was zero. The command
isn't run: not even `average:` was printed. The remainder, `%`, follows the same rule.

## Why is it zero?

The variable doesn't have to contain a 0. In a calculation, a variable that is empty, missing or not a
number also counts as 0:

```run
echo "average: $((total / ordres))"
```

```output
-bash: total / ordres: division by 0 (error token is "ordres")
```

Here it's a typo. `declare -p NAME` shows whether a variable is set, and to what.

Often the 0 is right, because there was nothing to count. Then the calculation needs a case for that.

## Check before you divide

```run
cat > average.sh <<'END'
#!/bin/bash
total=0
orders=0
while IFS=, read -r number amount; do
  [ "$number" = order ] && continue
  total=$((total + amount))
  orders=$((orders + 1))
done < "$1"
if ((orders > 0)); then
  echo "$orders orders, on average $((total / orders))"
else
  echo "no orders"
fi
END
bash average.sh monday.csv
bash average.sh sunday.csv
```

```output
3 orders, on average 45
no orders
```

In one line, with 0 as the result when there's nothing to divide by:

```run
echo $((orders ? total / orders : 0))
```

```output
0
```

This reads: if `orders` isn't zero, calculate, otherwise take 0. Only the chosen part is calculated.

## In other programs

They have their own words for it:

```run
expr 135 / 0
echo '135 / 0' | bc
awk 'BEGIN { print 135 / 0 }'
```

```output
expr: division by zero
Runtime error (func=(main), adr=…): Divide by zero
awk: cmd. line:1: error: division by zero attempted
```

In `awk`, an average in the `END` part needs the same check, for the day the file is empty:

```run
awk -F, 'NR>1 {t += $2; n++} END {print (n ? t / n : "none")}' sunday.csv
```

```output
none
```

## Usual mistakes

- **Rounded down to zero before.** Bash has no decimals, so `$((3 / 5))` is 0. If you divide by such a
  result, it fails. Multiply first: a percentage is `$((100 * part / whole))`, not
  `$((part / whole * 100))`.
- **The script goes on.** Bash gives up the line, and with it the whole loop or function that it's in, but
  not the script. In Bash 5.2, not even `set -e` ends it after a failed `$(( ))`. A variable that should
  have received the result keeps its old value. So check before you divide.
