---
title: How do I get yesterday's date?
description: "Yesterday's date in a Bash script with date -d yesterday, the day before any other date, and the last working day."
category: Numbers and dates
keywords: [yesterday, day before, previous day, date minus one day, date -d, subtract days, last week, last working day, date -v]
related: [commands/date, guides/dates-and-times, howto/days-between-two-dates, howto/date-in-a-file-name]
exercises: [what-time-is-it, choose-a-path]
setup: |
  mkdir logs
  printf 'INFO shop opened\nERROR payment refused\nERROR payment refused\n' > "logs/shop-$(date -d yesterday +%F).log"
---

```run
date -d yesterday +%F
```

```output
…-…-…
```

`-d` tells `date` which day you mean, in words, and `+%F` prints it as `2026-03-05`. For another form, change what's
behind the `+`: `+%d.%m.%Y`. More words that work: `'3 days ago'`, `'last friday'`, `tomorrow`.

## Work on yesterday's file

A job that runs in the morning often needs the log of the day before:

```run
day=$(date -d yesterday +%F)
grep -c ERROR "logs/shop-$day.log"
```

```output
2
```

## The day before another date

Write the date, then the step:

```run
date -d '2026-03-01 - 1 day' +%F
start=2026-01-02
date -d "$start - 1 week" +%F
```

```output
2026-02-28
2025-12-26
```

`date` knows the length of the months, leap years included.

## The last working day

On a Monday that's Friday. `%u` is the day of the week as a number, 1 for Monday:

```run
cat > last-workday.sh <<'END'
#!/bin/bash
today=${1:-$(date +%F)}
case $(date -d "$today" +%u) in
  1) back=3 ;;
  7) back=2 ;;
  *) back=1 ;;
esac
date -d "$today - $back days" +%F
END
bash last-workday.sh 2026-03-02
bash last-workday.sh 2026-03-05
```

```output
2026-02-27
2026-03-04
```

It doesn't know public holidays.

## On a Mac or in a small container

`-d yesterday` belongs to GNU `date`, the one on nearly all Linux systems.

- macOS: `date -v-1d +%F`
- BusyBox, as in small Alpine containers: `date -d "@$(( $(date +%s) - 86400 ))" +%F`

## Usual mistakes

- **Subtracting 86400 seconds everywhere.** On the day when summer time ends, that lands on the same day
  between 23:00 and midnight. With GNU `date`, use words.
- **`date: invalid date 'yesterday'`**: `-d` is missing, or it's the `date` of BusyBox.
- **Yesterday for whom?** A server on UTC changes the date at another moment than you do. Set the zone:
  `TZ=Europe/Oslo date -d yesterday +%F`.
