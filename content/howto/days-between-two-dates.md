---
title: How do I count the days between two dates?
description: "The number of days between two dates in Bash, days until a deadline, and only the working days, without an error at the change to summer time."
category: Numbers and dates
keywords: [date difference, days until, days since, subtract dates, how many days, working days, weekdays between, age in days]
related: [guides/dates-and-times, commands/date, howto/yesterdays-date, howto/timestamp-to-date, syntax/arithmetic]
exercises: [days-between, what-time-is-it, count-with-the-shell]
---

```run
from=2026-05-04
to=2026-07-31
echo "$(( ( $(date -ud "$to" +%s) - $(date -ud "$from" +%s) ) / 86400 )) days"
```

```output
88 days
```

`date` can't subtract, but it can turn each date into a number: `+%s` prints the seconds since 1970. Bash
subtracts them, and a day has 86400 seconds.

`-u` calculates in UTC. Leave it out, and the day when summer time begins has only 23 hours: the result can be one
day too small.

## How many days until …?

Take today's date without the time, or the hours count too:

```run
days_until() {
  local today
  today=$(date +%F)
  echo "$(( ( $(date -ud "$1" +%s) - $(date -ud "$today" +%s) ) / 86400 ))"
}
days_until "$(date -d 'today + 10 days' +%F)"
days_until "$(date -d yesterday +%F)"
```

```output
10
-1
```

A date in the past gives a negative number. For "days since", put it in a variable, `days=$(days_until 2026-01-15)`,
and leave out the minus: `${days#-}`.

## Only Monday to Friday

`seq` writes a line for each day, `date -f -` reads them all at once, and `grep` counts those with a number from
1 (Monday) to 5:

```run
seq -f "$from + %g days" 0 87 | date -f - +%u | grep -c '[1-5]'
```

```output
64
```

87 is one less than the number of days, so the last day itself isn't counted. In a script, that's
`$(( days - 1 ))`.

## Is it more than 30 days old?

For that you don't have to count. Dates in the form `2026-05-04` can be compared as text:

```run
invoice=2026-05-04
limit=$(date -d '30 days ago' +%F)
if [[ $invoice < $limit ]]; then echo "remind the customer"; fi
```

```output
remind the customer
```

For files, `find -mtime +30` does it: see [How do I delete old files?](/howto/delete-old-files/)

## Usual mistakes

- **Does the last day count?** From Monday to Friday is 4 days here. If both ends count, as for a holiday, add 1.
- **`05/04/2026` is read the American way**, as 4 May. If you meant 5 April, the result is a month off. Write the year
  first.
- **On a Mac**, `-d` doesn't exist. There, the seconds are
  `date -juf '%F %T' "$from 00:00:00" +%s`.
