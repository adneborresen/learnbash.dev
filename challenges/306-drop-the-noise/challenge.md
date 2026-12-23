---
id: drop-the-noise
title: "Keep everything else"
module: clean-export
concept: "Keeping the lines that do not match with grep -v"
introduces: ["grep -v"]
reuses: [grep, "^ $", cat, ">", quoting, "~"]
check: state
---

## Story

Bao has counted the stock in hall B with a hand scanner. Between the products, the scanner writes
remarks of its own into the file: the aisle, the state of its battery, a typing error. They all
start with `#`.

The stock system can't read them. It stops at the first remark and reports an error.

## Goal

Save everything from `~/stock-count.txt` except the remarks to `~/stock.txt`. Keep every product,
in the same order. Leave `~/stock-count.txt` unchanged.

A remark is a line that **starts** with `#`. A product can have a `#` in its name, such as
`Cable reel #3`.

## Hint 1

It is hard to describe what all the products have in common, and easy to describe the remarks. So
describe the lines you don't want, and ask for all the others.

## Hint 2

`grep -v PATTERN FILE` turns the search round: it prints the lines that do **not** match. The
pattern needs an anchor, so that only a `#` at the start of a line counts.

## Hint 3

Run `grep -v '^#' ~/stock-count.txt > ~/stock.txt`. Read the result with `cat ~/stock.txt`: there
should be no remarks, and the cable reels should still be there.

## Explanation

**`grep -v`** (for "invert") prints every line that does not match:

| Command | Prints |
|---|---|
| `grep '^#' stock-count.txt` | only the remarks |
| `grep -v '^#' stock-count.txt` | everything except the remarks |

Each line is in exactly one of the two outputs, so nothing gets lost between them. You can check
that by counting both with `wc -l`: the two numbers add up to the length of the file.

When you leave something out, a pattern that is too broad does silent damage. `grep -v "#"` also
throws away the cable reels, and nothing tells you. A quick look at what you are removing
helps: run the search without `-v` first.

Keep the quotes, too. A `#` at the start of a word tells Bash to ignore the rest of the line, so
`grep -v # stock-count.txt` is only `grep -v`, and you get a usage message.

Leaving out several kinds of lines works in steps. Many configuration files on Linux are full of
remarks and empty lines; this shows only the settings that count:

```sh
grep -v '^#' settings.conf | grep -v '^$'
```

And as always, don't write to the file you are reading. With `> stock-count.txt` at the end, Bash
would empty the file before `grep` could read its first line.
