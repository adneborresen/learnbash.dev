---
title: How do I turn a timestamp into a date?
description: "Convert a Unix timestamp such as 1778504400 into a readable date and back, also with milliseconds or in a whole log file."
category: Numbers and dates
keywords: [unix time, epoch to date, epoch converter, seconds since 1970, milliseconds timestamp, convert timestamp, date -d @, strftime]
related: [commands/date, guides/dates-and-times, howto/days-between-two-dates, commands/jq]
exercises: [what-time-is-it, dates-turned-round]
setup: |
  printf '1778504400 login ada\n1778508000 login ben\n' > access.log
  printf '{"order":1041,"paid":1778504400}\n' > order.json
---

```run
date -d @1778504400 '+%F %T'
```

```output
2026-05-11 13:00:00
```

The `@` says that the number counts the seconds since 1 January 1970, 00:00 UTC. What's behind the `+` is the form:
`%F` is the date and `%T` the time. The output is in the time zone of the machine. `-u` shows UTC, and `TZ` any
other zone:

```run
TZ=Europe/Oslo date -d @1778504400 '+%F %T %Z'
```

```output
2026-05-11 15:00:00 CEST
```

## The number has 13 digits

Then it counts milliseconds, as JavaScript and Java do. Divide by 1000:

```run
ms=1778504400123
date -d "@$(( ms / 1000 ))" '+%F %T'
```

```output
2026-05-11 13:00:00
```

Without that, you get a date more than 50,000 years from now.

## From a date to the number

```run
date -d '2026-05-11 13:00 UTC' +%s
```

```output
1778504400
```

For the current time, `date +%s` or the variable `$EPOCHSECONDS`.

## A whole log file

One `date` for each line would be slow. GNU `awk` can convert the numbers itself:

```run
gawk '{ $1 = strftime("%F %T", $1); print }' access.log
```

```output
2026-05-11 13:00:00 login ada
2026-05-11 14:00:00 login ben
```

## In JSON

```run
jq -c '.paid |= todate' order.json
```

```output
{"order":1041,"paid":"2026-05-11T13:00:00Z"}
```

## Usual mistakes

- **`date: invalid date '1778504400'`**: the `@` is missing.
- **It's a few hours off.** Nothing is wrong with the number: it's the same moment, shown in another time zone.
  Print `%Z` as well.
- **It's slow in a long loop.** `printf '%(%F %T)T\n' "$seconds"` is Bash's own way and starts no program.
- **On a Mac** it's `date -r 1778504400`. On Linux, `-r` expects a file and prints when it was last changed.
