---
id: no-comments
title: Without the comments
kind: drill
level: Easy
topics: [search, sed]
check: state
---

## Task

`~/shop.conf` has a few settings and a lot of comments. Save only what the program really reads to
`~/shop-short.conf`.

- Leave out comment lines: lines that start with `#`, also when there are spaces before it.
- Leave out empty lines and lines with only spaces.
- Every other line stays exactly as it is, in the same order, also if there is a `#` further on in
  the line.

Leave `~/shop.conf` unchanged. For example, of these four lines only the last one stays:

```
# The printer in the office

  # paper = A5
  paper = A4   # or letter
```

## Hint 1

Both kinds of lines start the same way: perhaps some spaces, and then either a `#` or nothing more.
Describe that, and keep all the lines that don't fit the description.

## Hint 2

`grep -vE '^ *(…|…)'` leaves out the lines that begin with any number of spaces and then one of two
things. What stands for the end of the line?

## Explanation

```sh
grep -vE '^ *(#|$)' ~/shop.conf > ~/shop-short.conf
```

Read the pattern from left to right: from the start of the line (`^`), any number of spaces (` *`),
and then a `#` or the end of the line (`$`). That is every comment line and every blank line. `-v`
keeps the rest, and `-E` gives the brackets and the `|` their special meaning.

The start of the line is what matters. `grep -v '#'` throws away every line with a `#` in it: the
colours, the motto, and the timeout with its remark. The program would run with other settings, and
nothing would tell you why.

The other half of the mistake is `^#` without the spaces. It leaves the indented comments in.

In two steps it is a little longer, and perhaps easier to read:

```sh
grep -v '^ *#' ~/shop.conf | grep -v '^ *$' > ~/shop-short.conf
```

With `sed` you delete the same lines: `sed -E '/^ *(#|$)/d'`. If a file is indented with tabs, write
`[[:space:]]*` instead of ` *`.

This is also a good way to read a long configuration file of a server: a thousand lines of
explanations, and the ten settings that count.
