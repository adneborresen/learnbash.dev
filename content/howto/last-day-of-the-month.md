---
title: How do I get the last day of the month?
description: "The last day of this month or any other in Bash with date, February in leap years, and a cron job that runs on the last day only."
category: Numbers and dates
keywords: [end of month, days in month, how many days has february, leap year, is today the last day, cron last day of month, first day of next month, last day of previous month, month end]
related: [commands/date, guides/dates-and-times, howto/yesterdays-date, guides/cron, commands/cal]
exercises: [what-time-is-it, leap-year, days-between]
---

```sh
date -d "$(date +%Y-%m-01) + 1 month - 1 day" +%F
```

`date +%Y-%m-01` is the first day of this month. One month later is the first day of the next one, and the day before
that is the last day of this month. `date` knows the leap years:

```run
month=2028-02
date -d "$month-01 + 1 month - 1 day" +%F
```

```output
2028-02-29
```

With `+%d` instead of `+%F` you get only the day, which is also the number of days in the month:

```run
for month in 2026-02 2026-04 2026-12; do
  echo "$month: $(date -d "$month-01 + 1 month - 1 day" +%d) days"
done
```

```output
2026-02: 28 days
2026-04: 30 days
2026-12: 31 days
```

## Last month

The day before the first of this month. For a report on last month, these are the two dates you need:

```sh
first=$(date -d "$(date +%Y-%m-01) - 1 month" +%F)
last=$(date -d "$(date +%Y-%m-01) - 1 day" +%F)
```

## Is today the last day?

Then tomorrow is the first. `is_last_day` without an argument asks about today:

```run
is_last_day() {
  [[ $(date -d "${1:-today} + 1 day" +%d) == 01 ]]
}
is_last_day 2026-11-30 && echo "yes"
is_last_day 2026-12-30 || echo "no"
```

```output
yes
no
```

## A cron job for the last day

Cron can't say "the last day". Let it start on all days that could be the last, and check in front of the command:

```
0 22 28-31 * * [ "$(date -d tomorrow +\%d)" = 01 ] && /usr/local/bin/month-end
```

The backslash is needed because `%` means a new line in a crontab. Often it's easier to start the job shortly after
midnight on the first, `10 0 1 * *`, and let it work with the dates of last month, as above.

## Without GNU `date`

- On a Mac: `date -v1d -v+1m -v-1d +%F`.
- In small containers with BusyBox, `date` can't calculate. There, the last number in the calendar is the answer. `cal`
  is part of BusyBox; on Debian and Ubuntu it's in the package `ncal`:

```run
cal 2 2028 | awk 'NF { last = $NF } END { print last }'
```

```output
29
```

## Usual mistakes

- **`date -d '2026-01-31 + 1 month'`** gives 3 March, because there's no 31 February. Always start from the first of the
  month.
- **`date -d "$month"` with only `2028-02`** is an invalid date. Add the day: `"$month-01"`.
- **A list of the 12 lengths in the script** is wrong every fourth February. To ask only whether it's a leap year:
  `date -d "$year-02-29" > /dev/null 2>&1` succeeds if that day exists.
