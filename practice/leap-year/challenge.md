---
id: leap-year
title: Leap year
kind: script
level: Easy
topics: [conditions, variables]
check: state
edit: [leap-year.sh]
---

## Task

The yearly calendar needs to know whether there is a 29 February. Write `~/leap-year.sh`, so that
`./leap-year.sh YEAR` answers in words and with its exit status:

| Command | Output | Exit status |
|---|---|---|
| `./leap-year.sh 2028` | `2028 is a leap year.` | 0 |
| `./leap-year.sh 2027` | `2027 is not a leap year.` | 1 |
| `./leap-year.sh soon`, or no argument at all | nothing, but a message on the error output | 2 |

A year is a leap year if it can be divided by 4. Full centuries are the exception: they are leap
years only if they can be divided by 400. So 1900 was not a leap year, but 2000 was.

Anything that isn't a whole number is treated like `soon`.

## Hint 1

First deal with an argument that isn't a year and leave the script. After that, there is one
question with two answers. The rule in one sentence: divisible by 4 but not by 100, or else
divisible by 400.

## Hint 2

`((year % 4 == 0))` is true if nothing is left over when dividing by 4. In `(( ))`, `&&` means
"and", `||` means "or", `!=` means "is not", and round brackets keep together what belongs together.
Use it after `if`. `[[ $year =~ ^[0-9]+$ ]]` is true for digits only, and `exit 1` ends the script
with status 1.

## Explanation

The rule fits into one condition:

```sh
if (( (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 )); then
  echo "$year is a leap year."
else
  echo "$year is not a leap year."
  exit 1
fi
```

2028 passes the first half. 1900 fails it because of the 100, and fails the second half too. 2000
fails the first half as well, but the 400 saves it. If you prefer small steps, ask the special cases
first: 400, then 100, then 4.

Testing only `year % 4 == 0` is right for every year from 1901 to 2099. That is what makes it such a
good hiding place for a mistake: test the edges, not just the years around you.

The exit status is for other scripts. "No" isn't an error, but it is different from "yes", so this
works:

```sh
if ./leap-year.sh 2028 > /dev/null; then echo "29 days in February"; fi
```

Status 2 for "I can't answer that" keeps a typing mistake apart from a real "no". `grep` does the
same: 0 found, 1 not found, 2 for an error.

Without the check of the argument, `soon` would be a leap year. In `(( ))` a word counts as the name
of a variable; that variable isn't set, so its value is 0, and 0 can be divided by everything.

Another way is to ask someone who knows the calendar. GNU `date` refuses days that don't exist:

```sh
date -d "$year-02-29" > /dev/null 2>&1 && echo "$year is a leap year."
```
