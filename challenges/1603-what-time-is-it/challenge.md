---
id: what-time-is-it
title: What time is it?
module: servers
concept: "Printing a date in the form you want, for any day and any time zone"
introduces: [date]
reuses: [">>", quoting, variables]
check: state
other_ways:
  zone-in-a-loop: "A loop over the zones, with names built from the end of each zone's own name."
---

## Story

The company that hosts the shop's website will replace a machine. For an hour, there won't be a website.
Their mail is in `~/mail.txt`. It gives the time in UTC, the world time that servers use, and it writes
the date the British way: `04/03/2027`, the fourth of March.

Takeshi in Tokyo and Dana in New York answer the shop's mails while Europe sleeps. Pia wants to tell
them exactly when it happens, by the clock on their own wall.

## Goal

Write `~/times.txt` with the start of the work in three time zones. It should have these three lines, in
this order, where the dots stand for the day of the week, the date and the time:

```
UTC: Thursday 2027-03-04 21:30
Tokyo: … … …
New York: … … …
```

The first line is complete already. The other two have the same form, down to the last space.

Let the computer do the counting. In your head it is easy to go wrong, and in Tokyo it isn't even the
same day.

## Hint 1

You need a command that knows the calendar. Type `date`, and it shows the time of this moment. It can do
more: show another moment than now, show it in the form you ask for, and show it for another place.

## Hint 2

There are three parts to it:

- `-d "2027-03-04 21:30 UTC"` says which moment you mean. Write the year first, then nobody can mix up
  day and month.
- `"+%A %F %H:%M"` says what to print: `%A` is the day of the week, `%F` the date, `%H` the hour and
  `%M` the minute. Everything else in there is printed as it is.
- `TZ=Asia/Tokyo` **before** the command, with only a space in between, sets the time zone for this one
  command. New York is `America/New_York`.

## Hint 3

The line for Tokyo comes from this command:

```sh
TZ=Asia/Tokyo date -d "2027-03-04 21:30 UTC" "+Tokyo: %A %F %H:%M"
```

Try it, then add `>> ~/times.txt`. Do the same for the other two. For UTC, this machine needs no `TZ`.

## Explanation

**`date`** prints a moment in time. Without anything else it takes this moment, the time zone of the
machine and a form of its own. Each of the three can be changed:

| Part | Example | Decides |
|---|---|---|
| `-d TEXT` | `-d "2027-03-04 21:30 UTC"` | which moment |
| `TZ=ZONE` in front | `TZ=Asia/Tokyo` | in which place |
| `+FORMAT` | `"+%A %F %H:%M"` | in which form |

These are the letters you will need most:

| Code | Prints | | Code | Prints |
|---|---|---|---|---|
| `%F` | `2027-03-04` | | `%H:%M` | `21:30` |
| `%Y` `%m` `%d` | year, month, day | | `%S` | seconds |
| `%A` | `Thursday` | | `%s` | seconds since 1970 |

Mind the capitals: `%m` is the month and `%M` the minute. The format needs quotes as soon as there is a
space in it.

**Day and month.** `date -d 04/03/2027` is read the American way: the third of April. There is no
warning, and everything after that is wrong by a month. (For New York even the hour would have been
wrong, because clocks go forward there on 14 March.) `2027-03-04` can only be read in one way. It also
sorts correctly as text, which is why it's the best form for the names of files:

```sh
cp orders.csv "orders-$(date +%F).csv"
```

**The zone of the text.** Without `UTC` inside the quotes, `date` believes that you mean 21:30 in the
zone it is working in. `TZ=Asia/Tokyo date -d "2027-03-04 21:30"` calmly answers 21:30.

**Zones** have names like `Continent/City`. `ls /usr/share/zoneinfo` shows them; this practice machine
only has some of the larger cities. If you misspell a name, there is no error either: you get the time
in UTC. So look twice.

`-d` understands words too, such as `yesterday`, `"next friday"` or `"2 hours ago"`. It belongs to the
`date` of Linux. The one on a Mac has other options for this.
