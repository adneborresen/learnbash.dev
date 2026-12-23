---
id: normalise-case
title: "One way to write it"
module: clean-export
concept: "Changing characters one by one with tr"
introduces: [tr]
reuses: [cat, "|", ">", "~"]
check: state
---

## Story

Three people have made up voucher codes for the shop, and each has a style of their own:
`spring-24`, `WELCOME10`, `Jazz-and-Tea`. On the printed vouchers everything is in capitals. The
till compares character by character, so it only knows a code if the list has it in capitals too.

## Goal

Save the codes from `~/codes.txt` to `~/codes-upper.txt` with every letter in capitals:
`Jazz-and-Tea` becomes `JAZZ-AND-TEA`. Digits, `-` and `_` stay as they are, and so does the order.
Leave `~/codes.txt` unchanged.

## Hint 1

This isn't about words, only about characters: every `a` becomes an `A`, every `b` a `B`, and so on.
There is a small tool that translates characters like this.

## Hint 2

`tr` (translate) takes two sets of characters. Each character from the first set is replaced by the
one in the same place in the second. `a-z` is short for all small letters, `A-Z` for all capitals.
`tr` takes no file name: it works on what comes through a pipe.

## Hint 3

Run `cat ~/codes.txt | tr a-z A-Z > ~/codes-upper.txt`, then look at the result with
`cat ~/codes-upper.txt`.

## Explanation

**`tr`** replaces characters, one at a time. It lines up the two sets and swaps each character of the
first for its partner in the second:

```
a b c d … z
A B C D … Z
```

Characters that aren't in the first set, such as digits and dashes, pass through untouched.

`tr` doesn't know about words, which surprises many people:

```
$ echo "act" | tr cat dog
odg
```

This doesn't mean "replace cat by dog". It means c becomes d, a becomes o, and t becomes g,
wherever they are. Replacing a word takes a different tool, and the next challenge is about that one.

`tr` can do two more things that help with messy data:

| Command | Does |
|---|---|
| `tr -d " "` | **deletes** every space |
| `tr -s " "` | **squeezes** repeated spaces into one |

Most tools in this part accept a file name. `tr` doesn't: `tr a-z A-Z codes.txt` only gives
`tr: extra operand ‘codes.txt’`. It reads what is sent to it, so start with `cat` and a pipe. (Part
4 shows a shorter way.)

`a-z` covers the 26 plain letters. An `é` or `ø` stays as it is.

Making everything look the same is worth doing early. To `sort`, `uniq` and `grep`, `Oslo` and
`OSLO` are two different words, and every count that follows would be wrong.
