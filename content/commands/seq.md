---
title: seq
description: Prints a sequence of numbers, one per line - from one number to another, in steps of any size.
category: Data and calculation
keywords: [number sequence, count from 1 to 10, range of numbers, loop over numbers, leading zeros, countdown]
usage: seq [OPTION]... [FIRST [STEP]] LAST
options:
  - flags: ["-w", "--equal-width"]
    text: Put zeros in front, so that all numbers have the same number of digits.
  - flags: ["-s", "--separator"]
    arg: TEXT
    text: Put this text between the numbers instead of a new line.
  - flags: ["-f", "--format"]
    arg: FORMAT
    text: "Print each number in this form, such as 'photo-%03g.jpg'."
related: [syntax/for-loop, syntax/brace-expansion, commands/shuf, commands/printf]
exercises: [missing-number]
---

## Count

One number means "from 1 to here", two mean "from, to", and with three the one in the middle is the
step:

```run
seq 3
seq 8 10
seq 0 5 15
```

```output
1
2
3
8
9
10
0
5
10
15
```

To count down, the step must be negative:

```run
seq 3 -1 1
```

```output
3
2
1
```

Decimals work too: `seq 0 0.5 2`.

## Leading zeros and other forms

```run
seq -w 8 11
seq -s ', ' 5
seq -f 'photo-%03g.jpg' 2
```

```output
08
09
10
11
1, 2, 3, 4, 5
photo-001.jpg
photo-002.jpg
```

`%03g` means at least three digits, filled up with zeros.

## In a loop

If both numbers are fixed, Bash can do it alone with `{1..5}`. That doesn't work with a variable, and
there `seq` helps:

```run
days=3
for day in $(seq "$days"); do echo "day $day"; done
```

```output
day 1
day 2
day 3
```

In a Bash script, `for ((i = 1; i <= days; i++))` does the same without another program.

## Make test data

`seq` quickly fills a file with lines or gives a pipeline something to work on:

```run
seq -f 'order %g' 1000 > orders.txt
wc -l orders.txt
```

```output
1000 orders.txt
```

And to repeat a command a number of times:

```sh
seq 5 | xargs -I {} curl -s -o /dev/null -w '%{time_total}\n' http://localhost:8080/
```

## Usual mistakes

- **`seq 5 1` prints nothing.** The step is 1 unless you give another. Write `seq 5 -1 1`. (On a Mac,
  `seq 5 1` counts down.)
- **`{1..$n}` prints `{1..5}`.** Bash replaces braces before variables. Use `seq "$n"` or `for (( ))`.
- **`-f '%d'`** ends with `unknown %d directive`. `seq` counts with decimals: use `%g`, or `%.0f` for numbers
  from a million on, which `%g` prints as `1e+06`.
