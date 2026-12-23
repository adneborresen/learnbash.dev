---
id: rows-that-match
title: Rows that match
module: regex-sed-awk
concept: "Selecting lines by the values of their fields"
introduces: ["awk -F"]
reuses: [awk, "&&", ">", quoting]
check: state
---

## Story

A water pipe burst in hall A last night. The insurance company pays for the damage, but it wants a list
first: everything that stood there and was worth 1500 euros or more. Everything the shop owns is in
`~/inventory.txt`, one thing per line and without a header line:

```
item;room;year;value
```

## Goal

Save every line of `~/inventory.txt` to `~/damage.txt` in which

- the room is exactly `Hall A`, and
- the value is **1500 or more**.

Keep the complete lines, in the same order. Leave `~/inventory.txt` as it is.

The file has 40 lines. Look closely at a few of them: there is a hall A2 as well, and some of the items have
a hall or a large number in their name.

## Hint 1

`grep` finds text, but it can't tell whether 950 is less than 1500. You need a tool that sees the fields
of a line and can compare them. You already know one that numbers the words of a line. It has to be told
that here the fields end at a `;`.

## Hint 2

`awk -F ';'` splits the lines at `;`, so `$2` is the room and `$4` the value.

If there is a condition in the program instead of the braces, `awk` prints the lines for which it's true:
`awk -F ';' '$3 < 2015' FILE` prints everything bought before 2015. Text in a condition needs double
quotes. Two conditions are joined with `&&`, as in Bash.

## Hint 3

The value is `$4 >= 1500`. Write the condition for the room where the three dots are, with `==` and
`"Hall A"`:

```sh
awk -F ';' '$4 >= 1500 && ...' ~/inventory.txt > ~/damage.txt
```

## Explanation

An `awk` program is made of pairs: a **condition**, and behind it an **action** in braces.

```sh
awk -F ';' '$4 >= 1500 { print $1, $4 }' ~/inventory.txt
```

For each line, `awk` looks at the condition and runs the action if it's true. You may leave out one of the
two. Without a condition, the action runs for every line, as in the last challenge. Without an action, `awk`
prints the whole line, as you did here.

| Condition | True if |
|---|---|
| `$4 >= 1500` | field 4 is at least 1500 |
| `$2 == "Hall A"` | field 2 is exactly this text |
| `$2 != "Hall A"` | field 2 is anything else |
| `$1 ~ /printer/` | the pattern fits somewhere in field 1 |
| `/printer/` | the pattern fits somewhere in the line |

`&&` means "and", `||` means "or", `!` means "not".

**`-F`** sets the separator. Without it, `awk` would split at spaces, and in
`Label printer;Hall A;2021;1450` the second field would be `printer;Hall`. Put the `;` in quotes, or Bash
takes it for the end of the command.

Three mistakes give you a wrong list without an error message:

- **`$4 >= "1500"`** compares text, because of the quotes. Text is compared from left to right, one
  character at a time. So 950 is more than 1500, since 9 comes after 1, and 10400 is less. Write numbers
  without quotes. (In Bash, it isn't the quotes that decide: `[[ $a > $b ]]` always compares text, and
  `(( a > b ))` numbers.)
- **`$2 == Hall A`** finds nothing. Without quotes, `Hall` and `A` are the names of variables, and
  these are empty.
- **`$2 = "Hall A"`**, with a single `=`, doesn't compare. It writes `Hall A` into the second field of every
  line. In the result, everything the shop owns stands in hall A, and the `;` have become spaces.

If a file has a header line, look at whether it got through. A word such as `value` isn't a number, so
`awk` compares it with 1500 as text, and as text it is more.
