---
title: expr
description: Calculates and compares, one value per argument. Found in old scripts; today the shell does this itself.
category: Data and calculation
keywords: [calculate in shell script, add numbers, old scripts, increment variable, string length]
usage: expr EXPRESSION
related: [syntax/arithmetic, commands/bc, commands/let, syntax/string-operations]
exercises: []
---

## You probably don't need it

`expr` is how shell scripts calculated decades ago. Bash can do it alone, faster and with fewer traps:

| Old | Today |
|---|---|
| `n=$(expr $n + 1)` | `n=$((n + 1))` |
| `expr length "$name"` | `${#name}` |
| `expr substr "$name" 1 4` | `${name:0:4}` |
| `expr 10 / 4` (whole numbers only) | `bc` for decimals |

This page is here because you will still meet it.

## Calculate

Every number and every sign is an argument of its own, so there must be spaces between them:

```run
expr 3 + 4
expr 3+4
```

```output
7
3+4
```

`*` needs a backslash or quotes. Otherwise the shell replaces it with the names of your files.
Parentheses, `<` and `>` need them as well:

```run
expr 6 \* 7
expr \( 1 + 2 \) \* 3
expr 10 / 4
expr 10 % 4
```

```output
42
9
2
2
```

`/` leaves out the decimals, and `%` is the remainder.

## Compare

The result is 1 for true and 0 for false:

```run
expr 9 \< 10
expr lamp = desk
```

```output
1
0
```

## Text

`:` compares a text with a pattern, always from the start. Parentheses with backslashes choose the
part to print:

```run
expr length lamp
expr order-1007 : 'order-\([0-9]*\)'
```

```output
4
1007
```

In Bash, `${order#order-}` or `[[ $order =~ … ]]` do that.

## The exit status is unusual

`expr` fails with 1 when the **result** is 0 or empty, although nothing went wrong. Real errors give 2
or 3:

```run
expr 5 - 5; echo "exit status: $?"
```

```output
0
exit status: 1
```

In a script with `set -e`, a line such as `left=$(expr 5 - 5)` therefore ends the script.

## Usual mistakes

- **`expr: syntax error`**: there's a `*` without a backslash, or a variable is empty. `expr $n + 1` is
  worse: with an empty `n`, GNU `expr` prints 1, as if `n` were 0.
- **`non-integer argument`**: `expr` only knows whole numbers.
- **It prints `3+4`.** The spaces are missing.
