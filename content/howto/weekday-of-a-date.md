---
title: How do I find out the weekday of a date?
description: "Get the day of the week for today or any date in Bash, as a name or a number, and test whether it's a weekend."
category: Numbers and dates
keywords: [day of the week, what day is it, which weekday, is it weekend, is it monday, day name, weekday number, next monday, run only on weekdays, "date +%A"]
related: [commands/date, guides/dates-and-times, commands/cal, howto/yesterdays-date, guides/cron]
exercises: [what-time-is-it, choose-a-path]
setup: |
  printf '2026-12-24\n2026-12-25\n2027-01-04\n' > deliveries.txt
---

```run
date -d 2026-12-24 +%A
```

```output
Thursday
```

`-d` says which date you mean, and `%A` prints the name of its day. For today, leave out `-d`: `date +%A`.

| Format | Gives | For a Sunday |
|---|---|---|
| `%A` | the name | Sunday |
| `%a` | the short name | Sun |
| `%u` | a number, Monday is 1 | 7 |
| `%w` | a number, Sunday is 0 | 0 |

## Is it a weekend?

In a script, use the number. The names depend on the language of the system, `%u` doesn't.

```run
day=2026-12-26
if (( $(date -d "$day" +%u) >= 6 )); then
  echo "$day is a weekend"
fi
```

```output
2026-12-26 is a weekend
```

To do nothing at weekends, put this line near the top of a script: `(( $(date +%u) >= 6 )) && exit 0`. If cron starts
it, let cron decide: `0 7 * * 1-5` means seven o'clock from Monday to Friday.

## Something else for each day

```run
case $(date -d "$day" +%u) in
  1) echo "full backup" ;;
  6 | 7) echo "no backup" ;;
  *) echo "only what has changed" ;;
esac
```

```output
no backup
```

## The next Monday, or the Monday of this week

For the next one, `date` understands the words. Today doesn't count: on a Monday you get the one in a week.

```sh
date -d 'next monday' +%F
```

For the beginning of the week a date is in, go back by the number of the day, less one:

```run
day=2026-12-24
back=$(( $(date -d "$day" +%u) - 1 ))
date -d "$day - $back days" +%F
```

```output
2026-12-21
```

The Monday after that date is seven days later: `date -d "$day - $back days + 7 days" +%F`.

## Many dates at once

`-f` reads the dates from a file, one on each line:

```run
date -f deliveries.txt '+%F %a'
```

```output
2026-12-24 Thu
2026-12-25 Fri
2027-01-04 Mon
```

## On a Mac

The `date` there has no `-d`. Say how the date is written with `-f`: `date -j -f %F 2026-12-24 +%A`. `-j` keeps it from
setting the clock.

## Usual mistakes

- **`invalid date '24.12.2026'`**: write the year first. `03/04/2026` gives no error, but is read the American way, as
  4 March.
- **`date -d '2026-12-24 next monday'`** ignores the words and gives 24 December. A weekday is only counted from today.
  From another date, calculate with days, as above.
- **`[[ $(date +%A) == Monday ]]`** works until the script runs on a system in another language. Compare `%u` with 1.
- **An empty variable.** `date -d "" +%A` is today, without an error.
