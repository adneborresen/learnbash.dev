---
id: whole-words
title: Whole words
module: regex-sed-awk
concept: "Finding a word, but not as a part of longer words"
introduces: ["grep -w"]
reuses: [grep, wc, "|"]
check: answer
answer_label: Number of calls
expected_answer: "14"
---

## Story

Ms Li buys for three hotels. She has written that she keeps phoning about her towels and nobody ever
calls back. Before Noura answers, she wants to know how many calls there were. Everybody who picks up
the phone in the shop writes one line into `~/calls.txt`.

## Goal

Count the lines in `~/calls.txt` in which the name `Li` appears **as a word of its own**. Enter the
number.

`Li's order` and `for Li (hotels)` count. `Lisbon`, `Linen` and `Lina` don't. Read the lines you find
before you count them.

## Hint 1

`grep Li ~/calls.txt` also finds every longer word with `Li` in it. A space on both sides, as in
`' Li '`, finds too little: after the name there may be a comma, a full stop, or the end of the line.

## Hint 2

`grep -w` (for "word") only accepts a match if there is no letter, digit or underscore directly before
or after it. Whatever else is there doesn't matter, not even whether there is anything at all.

## Hint 3

Run `grep -w Li ~/calls.txt` and read what comes back. Then count the lines:
`grep -w Li ~/calls.txt | wc -l`.

## Explanation

To `grep`, `Li` is just two characters. It finds them wherever they are. With **`-w`**, the match must
be a whole word:

| Search | Lines | |
|---|---|---|
| `grep Li` | 37 | Lisbon, Linen, Lina and many others are among them |
| `grep ' Li '` | 7 | misses `Li,` and `Li.` and `Li's`, and the name at the end of a line |
| `grep -w Li` | 14 | the name, whatever stands around it |

What is a word? For `grep` it is made of letters, digits and the underscore `_`. Everything else ends a
word: spaces, punctuation, the beginning and the end of the line. A dash ends it as well, so `-w Li`
would also find `Li-Anne`. And `-w` works for numbers: `grep -w 20` finds `20`, but not `200` or `2026`.

There is also a sign for this, which you can put into the pattern itself. **`\b`** stands for the
border of a word. Like `^` and `$`, it is a place and not a character:

| Pattern | Finds |
|---|---|
| `\bLi\b` | the word `Li`, the same as with `-w` |
| `\bLi` | words that begin with `Li` |
| `Li\b` | words that end with `Li` |

You need `\b` when only one side matters, or when the word is only a part of your pattern. GNU `sed` knows
it too, which helps because `sed` has no option like `-w`: `s/\bLi\b/Li Wei/`.

Put a pattern with `\b` in single quotes. Without quotes, Bash takes the backslash away, and `grep`
searches for `bLib`.

A word is still not a person. If the shop had another customer called Li, those calls would be in the
result as well. That's why reading the lines comes before counting them.
