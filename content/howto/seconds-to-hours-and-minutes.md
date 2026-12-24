---
title: How do I turn seconds into hours and minutes?
description: "Print a number of seconds as 1:23:05 or as 1 d 3 h 26 min in Bash, and turn hours, minutes and seconds back into seconds."
category: Numbers and dates
keywords: [seconds to hh:mm:ss, convert seconds, format duration, human readable time, seconds to days, "hh:mm:ss to seconds", minutes to hours, elapsed time format]
related: [howto/measure-the-time, howto/timestamp-to-date, commands/printf, syntax/arithmetic, commands/uptime]
exercises: [count-with-the-shell, neat-columns]
setup: |
  printf 'backup 4985\nimport 312\nphotos 90061\n' > jobs.txt
---

```run
seconds=4985
printf '%d:%02d:%02d\n' "$(( seconds / 3600 ))" \
  "$(( seconds % 3600 / 60 ))" "$(( seconds % 60 ))"
```

```output
1:23:05
```

An hour has 3600 seconds. `/` tells how many times that fits, and `%` what remains. `%02d` writes a number with two
digits, so that 5 becomes `05`.

From minutes to hours it's the same with 60: `printf '%d:%02d\n' "$(( minutes / 60 ))" "$(( minutes % 60 ))"`.

## With days, and only what's needed

```run
duration() {
  local s=$1 text=
  (( s >= 86400 )) && text+="$(( s / 86400 )) d "
  (( s >= 3600 )) && text+="$(( s % 86400 / 3600 )) h "
  (( s >= 60 )) && text+="$(( s % 3600 / 60 )) min "
  echo "$text$(( s % 60 )) s"
}
duration 98765
duration 125
```

```output
1 d 3 h 26 min 5 s
2 min 5 s
```

For the time a script has been running, call `duration "$SECONDS"`. Bash counts that variable up by itself.

## Less than a day: `date`

```run
date -u -d @4985 +%T
```

```output
01:23:05
```

`date` takes the number for a moment, 4985 seconds after midnight on 1 January 1970, and `%T` prints its time. `-u` is
important: without it, your time zone is added. From 24 hours on, it starts at 00:00:00 again. On a Mac, it's
`date -u -r 4985 +%T`.

## Back to seconds

Take the parts from left to right. For each new one, multiply what you have by 60 and add the part:

```run
to_seconds() {
  local part parts total=0
  IFS=: read -r -a parts <<< "$1"
  for part in "${parts[@]}"; do
    total=$(( total * 60 + 10#$part ))
  done
  echo "$total"
}
to_seconds 1:23:05
to_seconds 08:09
```

```output
4985
489
```

It works for `h:mm:ss` and for `mm:ss`. `10#` is there because Bash would take `08` for an
[octal number](/errors/value-too-great-for-base/) and stop.

## A column of a file

`awk` can do the same for every line:

```run
awk '{ printf "%s %d:%02d:%02d\n",
  $1, $2 / 3600, $2 % 3600 / 60, $2 % 60 }' jobs.txt
```

```output
backup 1:23:05
import 0:05:12
photos 25:01:01
```

`%d` cuts off the decimals that `awk` gets from the division.

## Usual mistakes

- **The number has a decimal point**, such as the first one in `/proc/uptime`. Bash can't calculate with it. Cut it off
  first: `${seconds%.*}`.
- **The number is a thousand times too large.** Then it's milliseconds: `$(( ms / 1000 ))`.
- **The number has ten digits**, such as 1778504400. That isn't a duration but a date:
  [How do I turn a timestamp into a date?](/howto/timestamp-to-date/)
- **`printf '%d:%d'`** without `02` prints `1:5` for one hour and five minutes.
