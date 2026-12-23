---
title: "Compare text: `==`, `!=`, `-z`, `<`"
description: Check whether two texts are equal, whether a text is empty, contains a word or starts with something.
category: Tests and decisions
keywords: [compare strings, string equals, string contains, starts with, ends with, empty string, not equal, ignore case, if string is empty, string starts with, case insensitive comparison]
related: [syntax/test, syntax/compare-numbers, syntax/regex-match, syntax/case, syntax/string-operations]
exercises: [compare-words, choose-a-path]
---

## Equal or not

```run
status=shipped

if [[ $status == "shipped" ]]; then
  echo "on its way"
fi
[[ $status != "paid" ]] && echo "not paid"
```

```output
on its way
not paid
```

The spaces around `==` and `!=` are required. `=` means the same as `==` here. In `[ ]`, which works in
every shell, use a single `=` and quote the variables: `[ "$status" = "shipped" ]`.

## Empty or not

`-z` is true for an empty text, `-n` for one that isn't empty:

```run
name=""
[[ -z $name ]] && echo "please give a name"
name="Ada"
[[ -n $name ]] && echo "hello, $name"
```

```output
please give a name
hello, Ada
```

A variable that was never set counts as empty. `[[ -v name ]]` tells the difference: it's true when the
variable is set, even to an empty text.

## Contains, starts with, ends with

On the right of `==`, a `*` outside quotes stands for any text, also none:

```run
file="2026-05 orders.csv"
[[ $file == *orders* ]] && echo "contains orders"
[[ $file == 2026* ]] && echo "starts with 2026"
[[ $file == *.csv ]] && echo "ends with .csv"
```

```output
contains orders
starts with 2026
ends with .csv
```

The other [wildcards](/syntax/glob/) work too: `?` for one character, `[0-9]` for one from a set. Text
with spaces has to be quoted, but the `*` has to stay outside: `*"05 orders"*`.

For the same reason, quote a variable on the right. Otherwise its contents are a pattern:

```run
wanted='*'
[[ $file == $wanted ]] && echo "without quotes, * matches everything"
[[ $file == "$wanted" ]] || echo "with quotes, it's only a star"
```

```output
without quotes, * matches everything
with quotes, it's only a star
```

## Ignore upper and lower case

`${name,,}` is the text in lower case:

```run
answer=YES
[[ ${answer,,} == "yes" ]] && echo "confirmed"
```

```output
confirmed
```

(The Bash that comes with macOS, version 3.2, doesn't know `,,`. There, use `[[ $answer == [Yy][Ee][Ss] ]]`.)

## Which comes first?

`<` and `>` compare in dictionary order. Dates written as year-month-day sort correctly this way:

```run
[[ 2026-05-12 < 2026-11-03 ]] && echo "May is before November"
```

```output
May is before November
```

Whether capitals come before small letters depends on the language settings (`LC_COLLATE`).

## One value out of several

```run
day=sun
if [[ $day == sat || $day == sun ]]; then echo "closed"; fi
```

```output
closed
```

With more than two or three values, [`case`](/syntax/case/) is easier to read.

## Usual mistakes

- **`[[ $status == paid || shipped ]]` is always true.** `shipped` alone is a text that isn't empty. Repeat
  the variable: `$status == paid || $status == shipped`.
- **`[[ $a==$b ]]` is always true**, because without spaces it's one single text.
- **`[ $status = paid ]` with an empty variable** gives
  [`unary operator expected`](/errors/unary-operator-expected/). Quote it.
- **Numbers compared as text.** `[[ 10 > 9 ]]` is false, because `1` comes before `9`. Use
  [`(( 10 > 9 ))`](/syntax/compare-numbers/).
- **`if (( $status == "paid" ))`**: `(( ))` is only for numbers. Two different words are both 0 there, so they
  seem equal.
