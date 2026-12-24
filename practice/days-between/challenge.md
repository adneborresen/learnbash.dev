---
id: days-between
title: Days between two dates
kind: drill
level: Medium
topics: [variables]
check: answer
answer_label: Number of days
expected_answer: "956"
other_ways:
  half-a-day-added: "This one stays in local time. Half a day (43200 seconds) more before the division rounds to the nearest whole day, so an hour that was lost or gained makes no difference."
---

## Task

The shop has rented its warehouse from **17 November 2023** to **30 June 2026**. For the final bill,
the landlord needs to know how many days that is.

Let the computer count them, and enter the number.

- The first day doesn't count, the last one does: from 1 January to 3 January it is 2 days.
- This computer is set to Central European Time, with summer time from March to October.

## Hint 1

Dates are hard to subtract, because months have different lengths. Numbers are easy. One command can
turn each date into a number that only ever goes up.

## Hint 2

`date -d 2023-11-17 +%s` prints the date as seconds since 1970. Put the two results into `$(( … ))`,
subtract, and divide by the seconds of a day. Bash throws away what is behind the decimal point, so
think about the day in spring that has only 23 hours. `date` has an option for working in universal
time, where every day has 24.

## Explanation

```sh
echo $(( ($(date -u -d 2026-06-30 +%s) - $(date -u -d 2023-11-17 +%s)) / 86400 ))
```

`date -d` reads a date, and `+%s` prints it as the number of seconds since the beginning of 1970.
The difference, divided by the 86400 seconds of a day (24 × 60 × 60), is the number of days. Leap
years are taken care of, also the 29th of February 2024.

Without `-u` the answer here is 955. Both dates mean midnight in local time, but one is in winter
and the other in summer. In between, the clocks were put forward one more time than back, so one
hour is missing. The division gives 955.96, and Bash has only whole numbers: it cuts off the rest
instead of rounding. In universal time (`-u`) there is no summer time.

That kind of mistake is hard to find, because it depends on the time of year and on the computer's
settings. On a server set to universal time, the command without `-u` is right.

In a script, use variables and a readable name for the number of seconds:

```sh
from=2023-11-17 to=2026-06-30 day=$((24 * 60 * 60))
echo $(( ($(date -u -d "$to" +%s) - $(date -u -d "$from" +%s)) / day ))
```

The other way round is easier. `date` can count forward by itself, and it uses the calendar for
that: `date -d '2023-11-17 + 956 days' +%F` prints `2026-06-30`.
