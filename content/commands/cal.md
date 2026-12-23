---
title: cal
description: Prints a calendar of a month or a year in the terminal.
category: Disk and system
keywords: [calendar, which day of the week, week number, month overview, year calendar]
usage: cal [OPTION]... [[[DAY] MONTH] YEAR]
options:
  - flags: ["-m", "--monday"]
    text: Start each week on Monday.
  - flags: ["-3", "--three"]
    text: Show the month before and the month after as well.
  - flags: ["-y", "--year"]
    text: Show the whole year.
  - flags: ["-w", "--week"]
    text: Show the number of each week.
  - flags: ["-n", "--months"]
    arg: NUMBER
    text: Show this many months, beginning with the given one.
  - flags: ["-s", "--sunday"]
    text: Start each week on Sunday.
related: [commands/date, commands/crontab]
exercises: []
---

## This month

```run
cal
```

The current day is highlighted.

## Another month

Give the month as a number or name, then the year:

```run
cal -m 3 2025
```

```output
     March 2025
Mo Tu We Th Fr Sa Su
                1  2
 3  4  5  6  7  8  9
10 11 12 13 14 15 16
17 18 19 20 21 22 23
24 25 26 27 28 29 30
31
```

`-m` starts the week on Monday. Which day comes first without it depends on the language settings.

## Week numbers

`-w` shows the number of each week. Together with `-m` they are the ones used in Europe:

```run
cal -m -w 3 2025
```

```output
       March 2025
   Mo Tu We Th Fr Sa Su
 9                 1  2
10  3  4  5  6  7  8  9
11 10 11 12 13 14 15 16
12 17 18 19 20 21 22 23
13 24 25 26 27 28 29 30
14 31
```

## Several months

`cal -3` shows the months around the current one, `cal -n 6` six months from now on, and `cal -y` the
whole year.

## Usual mistakes

- **`cal 3`** shows the *year* 3, not March. Give the year too: `cal 3 2025`. A name on its own works:
  `cal march`.
- **`cal 25`** is the year 25. Write `cal 2025`.
- **Using it in a script.** The output is made for people. To find out the day of the week, use
  `date -d 2025-03-02 +%A`.
- **"command not found"**: on newer Debian and Ubuntu systems it's in the package `ncal`. That
  version starts the week on Monday with `ncal -M -b` instead of `-m`.
