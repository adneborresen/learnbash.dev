---
id: rearrange
title: Rearrange
module: regex-sed-awk
concept: "Remembering parts of a match and putting them back"
introduces: [groups]
reuses: ["sed s", quantifiers, "[0-9]", "grep -o", ">", quoting]
check: state
other_ways:
  two-groups: 'Only the year has to move, so two groups are enough: month and day together, and the year.'
---

## Story

The shop buys its lamps from a supplier in Chicago. In his list, `~/orders.txt`, the month comes first:
`04-12-2027` is the 12th of April, not the 4th of December. Last spring Sigrid mixed up two such dates,
and nobody was there when the truck came. With the year first, as in `2027-04-12`, a date means the same
to everybody.

## Goal

Save a copy of the list as `~/orders-iso.txt` in which every date is written year, month, day. The first
of these lines becomes the second:

```
Order 11-2044, placed 11-30-2026, arrives 01-14-2027: 40 desk lamps
Order 11-2044, placed 2026-11-30, arrives 2027-01-14: 40 desk lamps
```

- In the supplier's list, a date is always two digits, a dash, two digits, a dash, four digits. There may
  be more than one on a line.
- Everything else stays, also order numbers, phone numbers and the names of models, even if they look
  a little like a date.
- `~/orders.txt` doesn't change.

## Hint 1

The parts of a date only change places. So the new text is a different one for each date: it's made of what
the pattern has just found, in another order.

First you need a pattern that fits the dates and nothing else. You can try it out with `grep -oE`.

## Hint 2

With `sed -E`, round brackets in the pattern make a **group**. `sed` remembers the text that each group
has fitted. In the replacement, `\1` is the text of the first group, `\2` that of the second, and so on:

```sh
echo "mug blue" | sed -E 's/([a-z]+) ([a-z]+)/\2 \1/'
```

This prints `blue mug`. You need three groups.

## Hint 3

The month is group 1, the day group 2, the year group 3. Write the right group in place of `MONTH` and
`DAY`:

```sh
sed -E 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-MONTH-DAY/g' ~/orders.txt > ~/orders-iso.txt
```

Then look at the result with `cat`. A day over 12 shows you at once whether month and day are in the
right places.

## Explanation

Round brackets do two things. They hold a part of a pattern together, so `([0-9]{2}-){2}` fits two digits
and a dash, twice. And they make `sed` remember the text that this part has fitted. The groups are
numbered from left to right:

```
s/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\1-\2/g
  └─── 1 ──┘ └─── 2 ──┘ └─── 3 ──┘
```

| | Group 1 | Group 2 | Group 3 | Result |
|---|---|---|---|---|
| `11-30-2026` | `11` | `30` | `2026` | `2026-11-30` |
| `01-14-2027` | `01` | `14` | `2027` | `2027-01-14` |

The dashes are outside the groups, so `sed` doesn't remember them. The replacement writes its own. You
could just as well put dots there.

Some results only look right at first sight:

- **Without the `g`**, only the first date on each line changes, and the list is half in one order and half
  in the other.
- **`\3-\2-\1`** makes `2027-14-01` out of `01-14-2027`. There is no month 14, so you notice. With
  `04-12-2027` you wouldn't.
- **A loose pattern** finds more than dates. `(..)-(..)-(....)` turns the model `TX-40-2200` into
  `2200-TX-40`, and `([0-9]+)-([0-9]+)-([0-9]+)` stirs up phone numbers.

If you forget `-E`, round brackets are ordinary characters. `sed` then says ``invalid reference \3 on `s'
command's RHS``. RHS is the right-hand side, so: you use group 3, but there isn't one. The old way
of writing groups without `-E` is `\(` and `\)`.

When you need the whole match, you don't need a group. `&` in the replacement stands for all of it:
`sed -E 's/[0-9]+ watt/about &/'` turns `60 watt` into `about 60 watt`.

Dates with the year first have another advantage. If you sort them as text, they are also in order of
time. The format has a number, ISO 8601, and most programs understand it.
