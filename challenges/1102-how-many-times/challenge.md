---
id: how-many-times
title: How many times
module: regex-sed-awk
concept: "Saying how often a character may appear"
introduces: [quantifiers]
reuses: ["[0-9]", "^ $", "grep -E", ">", quoting]
check: state
other_ways:
  whole-line-option: '`grep -x` only accepts a match that fills the whole line. Then the pattern needs no `^` and no `$`.'
---

## Story

The shop sells gift cards. On its website, customers can type in the number of their card and see how
much is left on it. Last week many of them were told that their card doesn't exist, and Jelena wants to
know who really had a problem. Everything they typed is in `~/typed.txt`, one entry per line. A good
part of it was never a card number at all.

## Goal

Save every line of `~/typed.txt` that is a correct card number **from beginning to end** to
`~/cards.txt`, in the same order. A card number has three parts:

| Part | |
|---|---|
| the branch that sold the card | capital letters: at least one, there is no upper limit |
| a dash | one, or none at all |
| the number | exactly six digits |

So `LYON-204518`, `CARDIFF418822` and `X-118904` are correct. `LYON-20451` is too short, and
`my card is LYON-204518` isn't only a card number. Leave `~/typed.txt` as it is.

## Hint 1

You already know how to describe one capital letter and one digit. Here you also have to say how many
of them may follow each other. And if nothing else is allowed on the line, the pattern must begin where
the line begins, and end where it ends.

## Hint 2

With `grep -E`, a sign behind a character says how often it may appear: `+` means at least once, `?`
means once or not at all, `{6}` means exactly six times. The sign can also stand behind square brackets,
as in `[a-z]+`.

`^` and `$` are the beginning and the end of the line.

## Hint 3

The letters are `[A-Z]+`, the digits are `[0-9]{6}`. Where it says `DASH`, write a dash and the sign for
something that may be missing:

```sh
grep -E '^[A-Z]+DASH[0-9]{6}$' ~/typed.txt > ~/cards.txt
```

## Explanation

Signs that say how often something may appear are called **quantifiers**. A quantifier belongs only to
what stands directly before it, which is one character or a pair of square brackets:

| Sign | The character before it appears | Example | Fits |
|---|---|---|---|
| `*` | any number of times, or never | `A*` | an empty text, `A`, `AA`, `AAA` |
| `+` | at least once | `A+` | `A`, `AA`, `AAA` |
| `?` | once or never | `A?` | an empty text, `A` |
| `{6}` | exactly 6 times | `A{6}` | `AAAAAA` |
| `{2,4}` | 2 to 4 times | `A{2,4}` | `AA`, `AAA`, `AAAA` |
| `{2,}` | at least twice | `A{2,}` | `AA`, `AAA` and so on |

So `^[A-Z]+-?[0-9]{6}$` reads: beginning of the line, one or more capital letters, perhaps a dash, six
digits, end of the line.

**Too long can still fit.** `grep` looks for a place where the pattern fits, and it doesn't mind what
comes before or after. In `LYON-2045187` there are seven digits, and the first six are enough for
`[0-9]{6}`. Only the `$` says that the line has to end there. (`grep -x` does the same as `^` and `$`
together: the pattern must fit the whole line.)

**`*` accepts none at all.** With `[A-Z]*` instead of `[A-Z]+`, `-204521` would count as a card number,
because "any number of letters" includes none.

**Without `-E`, nothing is found.** Plain `grep` takes `+`, `?` and `{ }` for ordinary characters, and
nobody typed a `{`. There is no error message. In older scripts you will see `\+`, `\?` and `\{6\}`,
which is how plain `grep` writes the same thing. `*` works in both.

Don't confuse this with file names. There, `*` stands for any text by itself, and `?` for any one
character. In a regular expression, both only say something about the character before them. "Any text"
is `.*`: any character, any number of times.
