---
id: split-the-record
title: Split the record
module: data-in-bash
concept: "Splitting a line at a separator with IFS"
introduces: [IFS]
reuses: [read, while read, "${ :-}", "<<<", cut, variables, "<"]
check: state
edit: [parcels.sh]
---

## Story

Every afternoon, `~/parcels.sh` prints a message for each parcel that has left. It reads the parcels
from `~/parcels.txt`. Until last week, the fields in that file were separated by spaces, which went
wrong with cities such as Cape Town. Now there is a `;` between them:

```
number;company;customer;city
```

Nobody has told the script. Today, its first message begins with
`20411;Bakken to Bakken;Oslo (&): Hello Sons;Ingrid`.

## Goal

Change `~/parcels.sh` so that it understands the new file and prints one line like these for each
parcel:

```
20411 to Oslo (Bakken & Sons): Hello Ingrid, your parcel is on its way.
20412 to Cape Town (private): Hello Thandi, your parcel is on its way.
```

- Private customers have no company. The field is then empty, and the message says `private`.
- The greeting only has the customer's first name. The script already takes care of both.

Leave `~/parcels.txt` as it is.

## Hint 1

`read -r number company customer city` divides each line at its spaces, and that is only what it does if
you don't say otherwise. Which character should it look for now? Mind the line below it: it takes the
first name off the customer's name, and there the space is still right.

## Hint 2

`read` finds its separators in a variable called `IFS` (internal field separator). If you put
`IFS=";"` directly in front of `read`, on the same line, it applies to this one `read` and to nothing
else.

## Hint 3

Only the first line of the loop changes:

```sh
while IFS=";" read -r number company customer city; do
```

The quotes are needed. A bare `;` would end the command.

## Explanation

**`IFS`** holds the characters at which Bash splits text. Usually these are the space, the tab and the
line break. With `IFS=";"` in front, `read` splits at each `;` instead:

```
20412;;Thandi Nkosi;Cape Town

number     20412
company    (empty)
customer   Thandi Nkosi
city       Cape Town
```

The spaces are ordinary characters now, and an empty field stays in its place.

`NAME=value command` on one line sets a variable for that one command only. That matters here. If
`IFS=";"` stands on a line of its own, it stays changed for the rest of the script. Then the second
`read` no longer finds a space to split at, and the message says `Hello Ingrid Bakken`. In a longer
script, the damage can appear far away from its cause.

So this is the rule: `IFS=… read …`, always together. You have met another form of it:
`IFS= read -r line`. There, `IFS` is empty, so nothing is split or trimmed and the line stays whole.

Some details that help with real files:

- **More fields than names:** the last variable gets all the rest, with its separators. If only the
  first two fields matter, write `IFS=";" read -r number company rest`.
- **Fields in an array:** `IFS=";" read -r -a fields` puts them into `${fields[0]}`, `${fields[1]}` and so
  on.
- **Tabs are different.** Bash takes several tabs in a row for one separator, as it does with spaces. So
  with `IFS=$'\t'`, a tab, an empty field disappears, and the following ones move up. Use `cut` for such tables.
- **Real CSV files** may have the separator inside quotes, as in `20413,"Rossi, Tea and Co",…`. `read`
  and `cut` don't understand that.

`cut` could take each line apart as well, but then the script starts a program for every single field.
With a few hundred lines, you notice that.
