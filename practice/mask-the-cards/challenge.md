---
id: mask-the-cards
title: Mask the card numbers
kind: drill
level: Hard
topics: [regex, sed]
check: state
---

## Task

Customers sometimes write their card number into the support chat. Before the chat log
`~/support.txt` goes to the training team, the numbers have to disappear.

Save a copy as `~/support-masked.txt` in which every digit of a card number is a `*`, except for the
last four. Everything else in the text stays exactly as it is. For example:

```
paid with 1234 5678 9012 3456 today      →  paid with **** **** **** 3456 today
card 1234-5678-9012-3456, exp 04/29      →  card ****-****-****-3456, exp 04/29
1234567890123456 was refused             →  ************3456 was refused
```

- A card number has 16 digits: in one piece, or as four groups of four with a single space or a
  single dash between them. The spaces and dashes stay.
- Numbers with more or fewer digits (orders, phones, parcels, bank accounts) aren't card numbers.
- Leave `~/support.txt` unchanged.

## Hint 1

The three ways of writing a number differ only in what is between the groups: nothing, a space or a
dash. One pattern can cover them all. Then think about what may come directly before and after the 16
digits: a parcel number of 18 digits contains 16 digits too.

## Hint 2

Put what you want to keep in parentheses and write it back with `\1`, `\2` and so on:
the three separators, `([ -]?)`, and the last four digits. `[0-9]{4}` with `sed -E` is a group of four.
`\b` marks the edge of a word or number. And a line can have two card numbers.

## Explanation

```sh
sed -E 's/\b[0-9]{4}([ -]?)[0-9]{4}([ -]?)[0-9]{4}([ -]?)([0-9]{4})\b/****\1****\2****\3\4/g' ~/support.txt > ~/support-masked.txt
```

Read the pattern as four groups of four digits, with an optional space or dash between them. What
has to survive is in parentheses: the three separators and the last group. The replacement writes
stars for the rest and puts the saved pieces back in between. If a separator was missing, its `\1` is
simply empty, so the same rule handles numbers in one piece.

In the pattern a `*` would mean "any number of", but in the replacement it is an ordinary character.
Only `\` and `&` are special there, and the `/` that ends it.

`\b` matches the edge between a letter or digit and anything else. Without it, the pattern also fits
the first 16 digits of an 18-digit parcel number. The result is worse than a card number that was missed:
a parcel that nobody can trace any more. Without the `g` at the end, only the first number on each line
is masked, which is easy to overlook.

Three separate rules, one for each way of writing, work as well and are easier to read:

```sh
sed -E -e 's/\b[0-9]{12}([0-9]{4})\b/************\1/g' \
       -e 's/\b[0-9]{4} [0-9]{4} [0-9]{4} ([0-9]{4})\b/**** **** **** \1/g' \
       -e 's/\b[0-9]{4}-[0-9]{4}-[0-9]{4}-([0-9]{4})\b/****-****-****-\1/g' ~/support.txt
```

Check a job like this in both directions: search the result for 16 digits that are still there, and
compare it with the original to see that nothing else has changed. `diff` shows exactly the changed
lines.
