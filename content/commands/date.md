---
title: date
description: Shows the date and time in any format, and calculates with dates.
category: Disk and system
keywords: [current time, format date, timestamp, yesterday, unix time, epoch, date for file name, add days, "invalid date", get date, current date]
usage: date [OPTION]... [+FORMAT]
options:
  - flags: ["-d", "--date"]
    arg: TEXT
    text: Show this date instead of now, such as '2025-03-02 09:00', yesterday or '3 days ago'.
  - flags: ["-u", "--utc"]
    text: Use UTC instead of the local time zone.
  - flags: ["-r", "--reference"]
    arg: FILE
    text: Show when this file was last changed.
  - flags: ["-I", "--iso-8601"]
    text: Print the date as 2025-03-02; -Is adds the time and the time zone.
  - flags: ["-R", "--rfc-email"]
    text: Print the date in the form used in e-mails.
  - flags: ["-s", "--set"]
    arg: TEXT
    text: Set the system's clock, which only root may do.
related: [commands/cal, commands/touch, commands/crontab, guides/dates-and-times, howto/is-the-clock-right]
exercises: [what-time-is-it, backup-with-date, days-between]
setup: |
  echo 'order,total' > orders.csv
  touch -d '2025-03-02 09:00' orders.csv
---

## Choose the format

`date` alone prints the current date and time. After a `+`, you say what to show and in what form:

```run
date
date +%F
date '+%F %H:%M'
```

On 2 March 2025, at five past nine, that printed:

```
Sun Mar  2 09:05:00 UTC 2025
2025-03-02
2025-03-02 09:05
```

Quote the format when it contains spaces.

| Code | Shows | Example |
|---|---|---|
| `%F` | the date, year first | 2025-03-02 |
| `%T` | the time | 09:05:00 |
| `%Y` `%m` `%d` | year, month, day | 2025 03 02 |
| `%H` `%M` `%S` | hour, minute, second | 09 05 00 |
| `%A` `%B` | names of the day and month | Sunday March |
| `%V` | number of the week | 09 |
| `%s` | seconds since 1 January 1970 | 1740906300 |
| `%Z` | the time zone | UTC |

Capital `%M` is the minute, small `%m` the month.

## In file names

```run
cp orders.csv "orders-$(date +%F).csv"
ls
```

```output
orders-….csv  orders.csv
```

With the year first, sorting by name also sorts by date. Avoid `:` in file names: Windows doesn't
allow it, and `scp` reads it as a machine name.

## Another date

`-d` takes a date, or a description of one:

```run
date -d '2025-03-02 + 30 days' +%F
date -d '2025-03-02' '+%A, %d %B %Y'
```

```output
2025-04-01
Sunday, 02 March 2025
```

`yesterday`, `'last friday'`, `'2 hours ago'` and `'tomorrow 08:00'` work as well. Write fixed dates as
`2025-03-02`: `02/03/2025` is read the American way, as 3 February.

## Seconds since 1970

Many logs and programs store times as one number. `@` turns it back, and two of them can be
subtracted:

```run
date -d @1740906000
start=$(date -d 2025-03-02 +%s)
end=$(date -d 2025-12-24 +%s)
echo "$(( (end - start) / 86400 )) days"
```

```output
Sun Mar  2 09:00:00 UTC 2025
297 days
```

Add `-u` to both when you count days. Otherwise a change to summer time in between makes one day an
hour shorter, and the result is one too few.

## When was a file changed?

```run
date -r orders.csv '+%F %H:%M'
```

```output
2025-03-02 09:00
```

## Time zones

Servers usually run on UTC. `TZ` changes the zone for one command. When it's 9:00 in UTC, what time is it
in New York?

```run
TZ=America/New_York date -d '2026-07-02 09:00 UTC' '+%F %T %Z'
```
```output
2026-07-02 05:00:00 EDT
```

The other way round, the zone belongs to the date you give. When it's 9:00 in Tokyo, what time is it here?

```run
date -d 'TZ="Asia/Tokyo" 2026-07-02 09:00' '+%F %T %Z'
```
```output
2026-07-02 00:00:00 UTC
```

The names are the files in `/usr/share/zoneinfo`. (This practice machine only has a selection.) A name with a
typing error gives no error message, but the time in UTC.

## Usual mistakes

- **`invalid date ‘31.12.2026’`**: `date` doesn't read this form, and also not `31/12/2026`. Write `2026-12-31`. The same message
  comes for a day that doesn't exist, such as `2026-02-30`, and for a word with a typing error.
- **"extra operand"**: the format has a space and no quotes. Write `date '+%F %T'`.
- **`date -d '1 month ago'` on the 31st** can land in the wrong month, because 31 February becomes
  3 March. Go from the first day of the month instead.
- **`%` in a crontab** means "new line" there. Write `\%`: `date +\%F`.
- **macOS has another `date`.** `-d` doesn't exist there: `date -v+30d +%F` adds 30 days, and
  `date -r 1740906000` reads a number of seconds. The formats after `+` are the same.
- **An empty variable**: `date -d "$day"` with nothing in `day` shows today at midnight, without an
  error.
