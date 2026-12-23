---
id: swap-the-columns
title: Swap the columns
kind: drill
level: Medium
topics: [text, awk, sed]
check: state
---

## Task

The address book in `~/contacts.txt` lists people as `Last, First`. For the labels, the names should
be the way people say them. Save the changed list to `~/labels.txt`:

| `~/contacts.txt` | `~/labels.txt` |
|---|---|
| `Turing, Alan` | `Alan Turing` |
| `de Beauvoir, Simone` | `Simone de Beauvoir` |
| `Berg & Sons` | `Berg & Sons` |

- The comma disappears, and there is one space between the two parts.
- Last and first names can have more than one word.
- A line without a comma is a company. It stays exactly as it is.
- The order of the lines doesn't change, and neither does `~/contacts.txt`.

## Hint 1

What separates the two parts isn't a space, because names contain spaces too. It is a comma with a
space after it. Think about what happens to a line where that is missing.

## Hint 2

With `sed -E`, two groups in brackets catch the two parts: `(.*), (.*)`. In the replacement, `\1` and
`\2` stand for what they caught, and you can write them in any order.

## Explanation

```sh
sed -E 's/(.*), (.*)/\2 \1/' ~/contacts.txt > ~/labels.txt
```

`(.*), (.*)` describes the whole line: anything, then a comma and a space, then anything. The
brackets remember the two parts, and `\2 \1` writes them back in the other order. The comma is
outside the groups, so it isn't written back.

On a line without a comma the pattern doesn't match, and `sed` leaves the line alone. That is why the
companies need no extra care.

`awk` splits the line at the comma. Here the companies do need care:

```sh
awk -F ', ' 'NF == 2 { $0 = $2 " " $1 } { print }' ~/contacts.txt > ~/labels.txt
```

`-F ', '` makes the comma and the space the separator, so `$1` is the last name and `$2` the first.
`NF == 2` picks the lines that really have two parts.

These are the usual mistakes:

- `awk '{ print $2, $1 }'` splits at spaces. The comma stays, as in `Alan Turing,`, and Simone
  de Beauvoir becomes `Beauvoir, de`.
- `awk -F ', ' '{ print $2, $1 }'` is right for people, but puts a space in front of every company:
  the second part is empty there.
