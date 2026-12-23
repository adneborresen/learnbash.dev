---
id: no-blank-lines
title: No blank lines
kind: drill
level: Easy
topics: [text, sed, search]
check: state
---

## Task

`~/count.txt` is a stock count with far too much air in it. Save a compact copy to
`~/count-short.txt`:

- Leave out the empty lines, and also the lines that contain nothing but spaces.
- All other lines stay exactly as they are, in the same order. That includes the spaces at the start
  of a line.

Leave `~/count.txt` unchanged. So this:

```
Hall C

  vases
  3
```

becomes this:

```
Hall C
  vases
  3
```

## Hint 1

Describe the lines you don't want: from the start to the end, there are only spaces, or nothing at
all. You know a command that keeps all the lines that do **not** match a description.

## Hint 2

In a pattern, ` *` (a space and a star) means any number of spaces, also none. Put it between the
start `^` and the end `$` of the line, and use it with `grep -v`.

## Explanation

```sh
grep -v '^ *$' ~/count.txt > ~/count-short.txt
```

`^` is the start of the line, `$` the end, and ` *` in between allows any number of spaces, including
none. So the pattern describes both kinds of blank line, and `-v` keeps all the others.

The usual pattern for empty lines, `^$`, isn't enough here. A line with two spaces looks empty on the
screen, but there is something between its start and its end. To see such spaces, use `cat -A`: it
shows a `$` at the end of each line, and tabs as `^I`.

If there may be tabs as well, `[[:space:]]` stands for any of them: `'^[[:space:]]*$'`.

`sed` can delete the lines with the same pattern, and `awk` has the shortest way of all:

```sh
sed '/^ *$/d' ~/count.txt > ~/count-short.txt
awk NF ~/count.txt > ~/count-short.txt
```

`NF` is the number of words on a line. When it is 0, the condition is false and the line isn't
printed. Don't take `awk '$1'` instead: that also drops every line whose first word is `0`, and in a
stock count those matter.
