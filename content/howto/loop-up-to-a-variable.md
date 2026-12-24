---
title: How do I loop from 1 to a number in a variable?
description: "Use for (( i = 1; i <= n; i++ )) when the end of the loop is in a variable, because {1..$n} doesn't work, and count with zeros or steps."
category: Inside a script
keywords: ["{1..$n}", loop n times, for loop with variable range, repeat n times, count up, seq, sequence, number range, countdown, iterate over a range, range of numbers defined by variables]
related: [syntax/for-loop, commands/seq, syntax/brace-expansion, howto/pad-with-zeros, howto/is-it-a-number]
exercises: [count-to-ten]
---

```run
n=3
for (( i = 1; i <= n; i++ )); do
  echo "round $i"
done
```

```output
round 1
round 2
round 3
```

Inside `(( ))` there are three parts: where `i` starts, the condition for another round, and what happens after
each round. Variables need no `$` there. If `n` is 0, the loop doesn't run at all.

## Why {1..$n} doesn't work

```run
for i in {1..$n}; do echo "round $i"; done
```

```output
round {1..3}
```

Bash turns `{1..3}` into numbers before it puts in the values of variables. At that moment there's only `$n`,
which isn't a number, so the text stays as it is. With fixed numbers, `for i in {1..3}` is fine. (zsh, the shell
in a Mac's terminal, does it in the other order, so there it works.)

## Backwards, or in steps

```run
for (( i = n; i > 0; i-- )); do echo "$i"; done
for (( i = 0; i <= 100; i += 50 )); do echo "$i %"; done
```

```output
3
2
1
0 %
50 %
100 %
```

## Numbers with leading zeros

`seq -w` makes all numbers equally wide:

```run
last=11
for day in $(seq -w 8 "$last"); do echo "report-$day.txt"; done
```

```output
report-08.txt
report-09.txt
report-10.txt
report-11.txt
```

`seq` also counts in decimals, as in `seq 0 0.5 2`. It's a program of its own, on Linux and on a Mac.

## You want the elements of a list?

Then you don't need to count. Go through the [list itself](/howto/loop-over-a-list/):
`for item in "${items[@]}"`. If you need the numbers too, `"${!items[@]}"` gives them, beginning with 0.

## In sh

`for (( ))` belongs to Bash. This works in every shell:

```sh
i=1
while [ "$i" -le "$n" ]; do
  echo "round $i"
  i=$((i + 1))
done
```

## Usual mistakes

- **`n` comes from somebody else.** Check first that [it's a number](/howto/is-it-a-number/). In `(( ))`, Bash
  calculates with whatever is in the variable, and a prepared text can even run a command.
- **`value too great for base`**: the number is written with a leading zero, as in `08`, which Bash takes for an
  octal number. `$(( 10#$n ))` reads it as decimal.
- **`eval "for i in {1..$n}"`** is an old way around the problem, and runs everything that's in `n`.
- **One round too few.** `i < n` stops before `n`; `i <= n` includes it.
