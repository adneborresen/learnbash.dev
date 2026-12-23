---
id: any-digit
title: Any digit
module: regex-sed-awk
concept: "Describing a kind of character in a pattern"
introduces: ["[0-9]"]
reuses: [grep, quoting]
check: answer
answer_label: Number plate
expected_answer: "KV48TR"
---

## Story

Last night a van scraped the shop's gate and drove off. A neighbour saw part of its number plate. It
began with `KV`, then came two digits. The next character was covered in mud. The last one was an `R`.

The camera at the gate writes every vehicle into `~/gate.log`: the time, `in` or `out`, and the number
plate, which always has six characters.

## Goal

Exactly one number plate in `~/gate.log` fits what the neighbour saw: `KV`, two **digits**, one
character that could be anything, `R`. Enter that plate.

It is in the log twice, because the van came in and went out again. Take care, there are other plates
that look much like it. Some have a letter where the neighbour is sure that she saw a digit.

## Hint 1

`grep KV ~/gate.log` finds far more than one vehicle, and `4B` is easily taken for `48`. Better let
`grep` do the reading. You know what kind of character belongs in each place, and a pattern can say so.

## Hint 2

In a pattern, `[0-9]` stands for one digit, whichever it is. A dot, `.`, stands for one character of any
kind. Go through the plate from left to right and write down one sign for each of its characters.

## Hint 3

Two digits are two signs: `[0-9][0-9]`. Run `grep 'KV[0-9][0-9].R' ~/gate.log`. The two lines it prints
are about the same van.

## Explanation

A pattern can describe a character without naming it. `grep` goes along the line and compares, one
character after the other:

| In the pattern | Stands for | In this plate |
|---|---|---|
| `KV` | exactly these letters | `KV` |
| `[0-9]` | one digit | `4` |
| `[0-9]` | one digit | `8` |
| `.` | any one character | `T` |
| `R` | exactly this letter | `R` |

`KV...R` would have found this plate too, and `KV4BTR` and three others with it. That pattern isn't
wrong. It just says less than you know. The more exactly you describe what you are looking for, the less
you have to sort out by eye.

Between the square brackets you list the characters that are allowed. A dash makes a range:

| Pattern | One character that is |
|---|---|
| `[0-9]` | a digit |
| `[A-Z]` | a capital letter |
| `[A-Za-z0-9]` | a letter or a digit |
| `[48B]` | a 4, an 8 or a B |
| `[^0-9]` | anything but a digit |

This looks like the square brackets you know from file names, and it is the same idea. But the two
languages differ in the details. A single unknown character is `?` in a file name and `.` in a pattern.
"None of these" is written `[!…]` in a file name and `[^…]` in a pattern. The language of `grep` has a
name of its own, **regular expressions**, often shortened to *regex*. You will meet it again in `sed`,
in `awk`, and when you search in `less`.

Two usual mistakes:

- **`[10-25]` isn't a number from 10 to 25.** Square brackets always stand for one character. This one
  is a `1`, something from `0` to `2`, or a `5`.
- **`\d`** means a digit in many programming languages, and you will see it in examples on the web.
  `grep` takes it for the letter `d`. Newer versions at least warn about a `stray \ before d`.

Keep the single quotes around a pattern. Without them, Bash takes `[0-9]` and `*` for file names first,
and if a file happens to fit, `grep` gets its name instead of your pattern.
