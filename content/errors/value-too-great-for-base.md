---
title: "value too great for base"
description: "Bash takes numbers that start with 0 for octal, and 08 and 09 don't exist there. Write 10# in front of the variable."
category: Scripts
keywords: ["08: value too great for base", "09: value too great for base", "leading zeros", "octal", "month 08", "date arithmetic bash", "invalid octal number", "10#"]
related: [syntax/arithmetic, commands/date, commands/printf, guides/dates-and-times, errors/arithmetic-syntax-error]
exercises: [count-with-the-shell, what-time-is-it]
---

## What it means

```run
month=08
echo $((month + 1))
```

```output
-bash: 08: value too great for base (error token is "08")
```

A number that starts with 0 is octal for Bash: it counts with the digits 0 to 7 only. 8 is "too great"
for that.

It comes up with dates and times. A script works for months and fails in August and September, or every
morning between 8 and 10 o'clock.

## Say that it's decimal

`10#` in front of the number means "base 10":

```run
echo $((10#$month + 1))
```

```output
9
```

Here the `$` is needed, unlike in the rest of a calculation: `10#month` would be read as digits. If the
variable is empty or starts with a minus sign, the message is `invalid integer constant`.

## Or get the number without the zero

`date` can leave it out, with a `-` after the `%`:

```run
date -d '2026-08-09' '+%m %d'
date -d '2026-08-09' '+%-m %-d'
```

```output
08 09
8 9
```

`date +%-m` also works on a Mac. `-d`, which chooses another date, is an extra of GNU `date`, the one on
Linux.

To put zeros in front of a result, for example in a file name, use `printf`:

```run
printf 'invoice-%03d.pdf\n' "$((10#009 + 1))"
```

```output
invoice-010.pdf
```

## The silent version

With other digits, there is no message, only a wrong result:

```run
day=010
echo $((day + 1))
echo $((10#$day + 1))
```

```output
9
11
```

`010` in octal is 8. So use `10#` for every number that may start with a zero, not only where there was
a message.

## Where it applies

Everywhere Bash calculates: `$(( ))`, `(( ))`, `let`, `[[ $a -gt $b ]]`, and the numbers in
`${name:START:LENGTH}` and `${list[NUMBER]}`. The old `[ ]` takes the number as decimal:

```run
hour=09
[[ $hour -ge 8 ]] && echo "open"
[ "$hour" -ge 8 ] && echo "open"
```

```output
-bash: [[: 09: value too great for base (error token is "09")
open
```

`printf` has the same rule, but says it differently:

```run
printf '%d\n' 08
```

```output
-bash: printf: 08: invalid octal number
0
```

## With letters

```run
echo $((12kg + 1))
```

```output
-bash: 12kg: value too great for base (error token is "12kg")
```

The value isn't a pure number. Remove the unit first: `${weight%kg}`.

A number with a base, such as `16#ff` (255), may only contain digits of that base. `16#fg` gives this
message, too.
