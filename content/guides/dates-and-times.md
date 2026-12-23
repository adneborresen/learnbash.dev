---
title: Dates and times in Bash
description: "Print, calculate and compare dates in scripts: formats for file names, yesterday, days between two dates, time zones and daylight saving."
category: Write better scripts
keywords: [current date, yesterday, date arithmetic, days between dates, timestamp, date format, unix time, epoch, measure time, utc, add days to date, loop through dates]
related: [commands/date, commands/touch, commands/find, guides/cron, commands/time]
exercises: [what-time-is-it, days-between]
setup: |
  printf 'x\n' > report.txt
  touch -d '2026-03-01 12:00' report.txt
---

Bash knows little about dates. The command [`date`](/commands/date/) knows nearly everything: it
reads a date in many spellings, calculates, and prints it in any form.

## Print the date

After a `+` you say how it should look. Each `%` stands for one part:

```run
date -d '2026-03-05 14:30' '+%Y-%m-%d'
date -d '2026-03-05 14:30' '+%A, %-d %B %Y, %H:%M'
```

```output
2026-03-05
Thursday, 5 March 2026, 14:30
```

`-d` gives it a date to work with. Without `-d`, it takes the current time.

| Part | Is | Part | Is |
|---|---|---|---|
| `%Y`, `%m`, `%d` | 2026, 03, 05 | `%H`, `%M`, `%S` | 14, 30, 00 |
| `%F` | the same as `%Y-%m-%d` | `%T` | the same as `%H:%M:%S` |
| `%A`, `%a` | Thursday, Thu | `%B`, `%b` | March, Mar |
| `%u` | 4, day of the week, Monday is 1 | `%V` | 10, number of the week |
| `%s` | seconds since 1970 | `%-d` | 5, without the zero |

## Write dates as 2026-03-05

Year, month, day, with zeros. In this order dates sort correctly as text, and nobody has to guess
which number is the month. For file names, leave out the colons of the time:

```run
echo "backup-$(date -d '2026-03-05 14:30' +%F-%H%M).tar.gz"
```

```output
backup-2026-03-05-1430.tar.gz
```

When you *read* a date, insist on this form too. `date` takes `05/03/2026` in the American way,
month first:

```run
date -d '05/03/2026' '+%-d %B'
```

```output
3 May
```

## Yesterday, next week, the last day of the month

`-d` understands words:

```sh
date -d yesterday +%F
date -d 'next friday' +%F
date -d '3 days ago' +%F
```

And it calculates from a fixed date:

```run
date -d '2026-03-01 - 1 day' +%F
date -d '2026-03-05 + 2 weeks' +%F
date -d '2026-02-01 + 1 month - 1 day' '+%-d days in February'
```

```output
2026-02-28
2026-03-19
28 days in February
```

Months aren't all the same length, so "one month later" can surprise you:

```run
date -d '2026-01-31 + 1 month' +%F
```

```output
2026-03-03
```

There's no 31 February, so `date` counts on into March. To go through months, always start from the
first day.

A second trap: after a time of day, `+2` is taken for a time zone. Put the number of hours in front,
without a plus:

```run
date -d '2026-03-05 10:00 +2 hours' +%T
date -d '2026-03-05 10:00 2 hours' +%T
```

```output
09:00:00
12:00:00
```

## Every day from … to …

Let the loop count the days, and `date` work out the date. That way, months and leap years are right:

```run
day=2026-02-27
last=2026-03-02
while [[ ! $day > $last ]]; do
  echo "report-$day.csv"
  day=$(date -d "$day + 1 day" +%F)
done
```

```output
report-2026-02-27.csv
report-2026-02-28.csv
report-2026-03-01.csv
report-2026-03-02.csv
```

`! $day > $last` means "not after the last day". For the last seven days, `{6..0}` counts them:

```sh
for ago in {6..0}; do
  date -d "$ago days ago" +%F
done
```

## Compare two dates

In the form `2026-03-05`, comparing as text gives the right answer:

```run
today=2026-03-05
deadline=2026-03-10
if [[ $today < $deadline ]]; then echo "there's still time"; fi
```

```output
there's still time
```

To count the days between them, change both to seconds since 1970, subtract, and divide by the
seconds of a day. `-u` calculates in UTC, where every day has 24 hours:

```run
from=$(date -u -d 2026-03-05 +%s)
to=$(date -u -d 2026-12-24 +%s)
echo "$(( (to - from) / 86400 )) days"
```

```output
294 days
```

Without `-u`, the day on which the clocks change has only 23 hours in many countries, and the result
can be one day too small. In Oslo it's 29 March in 2026:

```run
export TZ=Europe/Oslo
from=$(date -d 2026-03-29 +%s)
to=$(date -d 2026-03-30 +%s)
echo "$(( (to - from) / 3600 )) hours, $(( (to - from) / 86400 )) days"
unset TZ
```

```output
23 hours, 0 days
```

## Seconds since 1970

Computers count time in seconds since 1 January 1970, 00:00 UTC. That number is the same everywhere,
so it's good for calculating and storing. `@` turns it back:

```run
date -u -d @1772721000 '+%F %T'
printf '%(%Y)T\n' 1772721000
```

```output
2026-03-05 14:30:00
2026
```

`printf '%(…)T'` is Bash's own way. It starts no program, which counts in a loop. `-1` stands for
now: `printf '%(%F %T)T\n' -1`. The variable `EPOCHSECONDS` holds the current seconds.

## How old is a file?

`date -r` shows when a file was last changed:

```run
date -r report.txt '+%F %H:%M'
if [[ $(date -r report.txt +%F) != "$(date +%F)" ]]; then
  echo "the report isn't from today"
fi
```

```output
2026-03-01 12:00
the report isn't from today
```

`find` works with ages directly: `find logs -mtime +30` lists what hasn't changed for more than 30
days. `[[ a -nt b ]]` is true if `a` is newer than `b`.

## Measure how long something takes

`SECONDS` counts by itself. Set it to 0 and look at it later:

```run
SECONDS=0
sleep 2
echo "took $(( SECONDS / 60 )) min $(( SECONDS % 60 )) s"
```

```output
took 0 min … s
```

For parts of a second use [`time`](/commands/time/), or `EPOCHREALTIME`.

## Time zones

A server often runs in UTC, and you don't. `TZ` changes the zone for one command:

```run
TZ=Europe/Oslo date -d '2026-03-05 14:30 UTC' '+%F %H:%M %Z'
TZ=America/New_York date -d '2026-03-05 14:30 UTC' '+%F %H:%M %Z'
```

```output
2026-03-05 15:30 CET
2026-03-05 09:30 EST
```

Inside `-d`, `TZ` says which zone the given time is in. When is half past nine in New York for a
server in UTC?

```run
date -d 'TZ="America/New_York" 2026-03-05 09:30' '+%F %H:%M %Z'
```

```output
2026-03-05 14:30 UTC
```

The names are the files in `/usr/share/zoneinfo`. (This machine has a selection of them. Small
containers often have none.) If a name is wrong, there's no error: you get UTC.

For logs, use UTC or write the offset with the time. Then two servers in different countries can be
compared:

```run
date -u -d @1772721000 +%FT%TZ
date -u -d @1772721000 -Iseconds
```

```output
2026-03-05T14:30:00Z
2026-03-05T14:30:00+00:00
```

## Usual mistakes

- **`date +%m-%d-%Y` in file names.** They sort by month. Use `%F`.
- **`%M` for the month.** That's the minute. The month is `%m`.
- **`$(( $(date +%m) + 1 ))`** fails in August and September: `08` isn't a valid number for Bash.
  Write `%-m`, which has no zero.
- **Calling `date` several times in one script.** At midnight the results differ. Call it once:
  `now=$(date +%F)`.
- **A `%` in a crontab** ends the line. Write `\%`: `tar -czf backup-$(date +\%F).tar.gz site`.

## On a Mac

`date` on macOS doesn't have `-d`. There it's `date -v-1d +%F` for yesterday, and
`date -r 1772721000` for seconds. `brew install coreutils` adds the GNU version as `gdate`.
