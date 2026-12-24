---
id: dates-turned-round
title: Dates turned round
kind: drill
level: Medium
topics: [regex, sed]
check: state
---

## Task

The dates in `~/events.txt` are written day first, as in `24/12/2026`. The new calendar only
understands year first, `2026-12-24`.

Change the file itself, so that every date in it is written year first:

```
Closed from 24/12/2026 to 02/01/2027   →   Closed from 2026-12-24 to 2027-01-02
```

- A date that has to change is two digits, a slash, two digits, a slash and four digits. It can be
  anywhere on a line.
- Everything else stays as it is, also the other things with slashes or dashes in them.

## Hint 1

The day, the month and the year move to another place, so the replacement has to remember all three.
Try the command without changing the file first, and look at every line of what it prints.

## Hint 2

With `sed -E`, each pair of parentheses in the pattern saves what it matched, and `\1`, `\2` and
`\3` write it back in any order. `[0-9]{2}` is exactly two digits. The pattern contains slashes, so
separate the parts of `s` with another character, such as `s|…|…|g`. When the output is right, add
`-i`.

## Explanation

```sh
sed -i -E 's|([0-9]{2})/([0-9]{2})/([0-9]{4})|\3-\2-\1|g' ~/events.txt
```

The three pairs of parentheses save the day, the month and the year. The replacement writes them
back as `\3-\2-\1`: year, month, day. The `g` is needed because some lines have more than one date.

`s` takes the character after it as the separator. With `|`, the slashes in the pattern are ordinary
characters. With the usual slashes you would have to write each of them as `\/`.

Saying exactly how many digits there are is what keeps the other text safe. A looser pattern such as
`([0-9]+)/([0-9]+)/([0-9]+)` also fits the address `/photos/2026/11/02`, which already has the year
first, and turns it into `/photos/02-11-2026`.

`-i` changes the file without asking, and there is no way back. Leave it out for the first try, or
write `-i.bak`, which keeps the original as `events.txt.bak`. The variant with a new file works too,
in two steps:

```sh
sed -E 's|([0-9]{2})/([0-9]{2})/([0-9]{4})|\3-\2-\1|g' ~/events.txt > ~/new.txt && mv ~/new.txt ~/events.txt
```

Never write `sed … ~/events.txt > ~/events.txt`: the shell empties the file before `sed` starts to
read it.

Dates written year first have another advantage. In alphabetical order they are also in order of
time, so `sort` puts them right.
