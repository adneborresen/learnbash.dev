---
id: pieces-of-text
title: Pieces of text
module: data-in-bash
concept: "Length and pieces of a value"
introduces: ["${#}"]
reuses: ["(( ))", if, exit, ">&2", "$1", chmod, "#!", echo]
check: state
edit: [article.sh]
other_ways:
  last-three-from-the-end: "Negative numbers count from the end: `${1: -3}` is the last three characters. The space is needed, because `:-` would be a default."
---

## Story

Every article in the warehouse has a number of exactly ten characters, such as `LMP0452BLK`. The first
three say who made it, the next four which product it is, and the last three its colour. Aiyana at
goods-in has to write the three parts on a form. There is nothing between them that `cut -d` could cut
at. And sometimes the scanner catches only half of the number.

## Goal

Write `~/article.sh`, so that

```sh
./article.sh LMP0452BLK
```

prints exactly these three lines:

```
Maker: LMP
Product: 0452
Colour: BLK
```

If the number doesn't have exactly ten characters, the script prints nothing on the normal output.
Instead, it reports the number and its length on the error output and ends with exit status 1. For
`./article.sh LMP045` the message is

```
Not an article number: LMP045 (6 characters)
```

There are more numbers to try in `~/scanned.txt`.

## Hint 1

You need two things from the same value: how long it is, and three pieces from known places. Look at
the length first. Pieces of an incomplete number would only be misleading.

## Hint 2

`${#number}` is the number of characters in `number`. `${number:START:LENGTH}` is a piece of it. START
says how many characters to skip, so the first piece starts at 0.

## Hint 3

The top of the script, below `#!/bin/bash`:

```sh
number=$1
if (( ${#number} != 10 )); then
  echo "Not an article number: $number (${#number} characters)" >&2
  exit 1
fi
echo "Maker: ${number:0:3}"
```

For the product, skip those 3 characters and take 4. For the colour, skip 7 and take 3. The new file
also needs `chmod u+x ~/article.sh`.

## Explanation

**`${#number}`** is the length of a value, and **`${number:start:length}`** cuts a piece out of it. Bash
counts the places from 0:

```
L M P 0 4 5 2 B L K
0 1 2 3 4 5 6 7 8 9
```

| You write | Result | |
|---|---|---|
| `${number:0:3}` | `LMP` | skip none, take 3 |
| `${number:3:4}` | `0452` | skip 3, take 4 |
| `${number:7:3}` | `BLK` | skip 7, take 3 |
| `${number:7}` | `BLK` | skip 7, take the rest |
| `${number: -3}` | `BLK` | the last 3 |

"How many do I skip?" is an easier question than "at which place does it start?", and it gives the same
number. The usual mistakes come from other ways of counting:

- `${number:1:3}` starts at the second character and gives `MP0`.
- `${number:3:7}` isn't "from 3 to 7". The second number is a length, so you get `0452BLK`.
- `${number:-3}` without the space is a default value, the form you know from `${name:-text}`.

A piece that isn't there is no error. `${number:7:3}` of `LMP045` is simply empty, and the form would
have had a blank colour on it. That's why the script looks at the length first.

You could also count with `wc -c`, but `echo "$number" | wc -c` says 11: `echo` adds a line break, and
`wc -c` counts that as well. It also counts bytes, not characters. With the usual language settings
(UTF-8), the `ë` in `Zoë` takes two bytes: `${#name}` says 3, and `wc -c` counts 4 for the name alone.
