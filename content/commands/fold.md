---
title: fold
description: Breaks long lines into shorter ones of a fixed width.
category: Working with text
keywords: [wrap text, wrap long lines, line length, 80 characters, word wrap]
usage: fold [OPTION]... [FILE]...
options:
  - flags: ["-w", "--width"]
    arg: NUM
    text: Break lines after this many characters instead of 80.
  - flags: ["-s", "--spaces"]
    text: Break at a space, so that words stay in one piece.
  - flags: ["-b", "--bytes"]
    text: Count bytes instead of columns on the screen.
related: [commands/cut, commands/less, commands/column, commands/tr]
exercises: []
setup: |
  printf 'Your desk lamp left the warehouse this morning and should arrive on Friday.\n' > message.txt
---

## Wrap long lines

`-w` sets the width, and `-s` breaks only between words:

```run
fold -s -w 30 message.txt
```

```output
Your desk lamp left the
warehouse this morning and
should arrive on Friday.
```

The file isn't changed. Without `-s`, `fold` cuts exactly at the width, also in the middle of a word:

```run
fold -w 30 message.txt
```

```output
Your desk lamp left the wareho
use this morning and should ar
rive on Friday.
```

Without `-w`, lines are at most 80 characters long.

## Cut into groups

Cutting at an exact width is useful for long numbers and keys:

```run
echo GB29NWBK60161331926819 | fold -w 4 | paste -sd ' '
```

```output
GB29 NWBK 6016 1331 9268 19
```

With a width of 1, every character gets its own line. Then they can be counted:

```run
echo 4711471174 | fold -w 1 | sort | uniq -c
```

```output
      4 1
      3 4
      3 7
```

## Tidy up a paragraph

`fold` only makes lines shorter. It never joins short lines. `fmt` does both, and fills a paragraph
evenly: `fmt -w 60 letter.txt`.

To only look at a file with long lines, you don't need either: `less` wraps them on the screen, and
`less -S` cuts them off so that you can scroll sideways.

## Usual mistakes

- **There are spaces at the ends of lines.** With `-s`, the space at which a line was broken stays there.
  Remove them with `… | sed 's/ *$//'`.
- **Lines with accents come out too short.** The version here counts bytes, and é has two. The same
  can break such a letter in half when you don't use `-s`.
- **Folding a file that a program reads**, such as a script or a CSV file. A line break means something
  there.
