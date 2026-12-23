---
title: paste
description: Puts lines side by side - the lines of several files as columns, or all lines of one file in a single line.
category: Working with text
keywords: [merge files side by side, join lines, columns, lines to comma separated, combine files]
usage: paste [OPTION]... [FILE]...
options:
  - flags: ["-d", "--delimiters"]
    arg: LIST
    text: Put this character between the columns instead of a tab. Several characters take turns.
  - flags: ["-s", "--serial"]
    text: Join all lines of a file into one line, instead of placing files side by side.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines.
related: [commands/join, commands/cut, commands/column, commands/tr]
exercises: []
setup: |
  [ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd
  printf '%s\n' lamp desk chair > names.txt
  printf '%s\n' 24.90 180.00 45.50 > prices.txt
  printf '%s\n' 'Ada Olsen' ada@example.com 'Ben Baker' ben@example.com > contacts.txt
---

## Files side by side

The first lines of all files become the first line of the result, and so on:

```run
paste names.txt prices.txt
```

```output
lamp	24.90
desk	180.00
chair	45.50
```

There is a tab between the columns. `-d` puts another character there:

```run
paste -d ';' names.txt prices.txt
```

```output
lamp;24.90
desk;180.00
chair;45.50
```

If one file is shorter, its column stays empty at the end.

## All lines in one

`-s` joins the lines of a file. This is the usual way to make a comma-separated list, without a comma
too many at the end:

```run
paste -sd , names.txt
```

```output
lamp,desk,chair
```

It also works behind a pipe. A small trick: joined with `+`, a column of numbers becomes a sum for
`bc`.

```run
paste -sd + prices.txt
paste -sd + prices.txt | bc
```

```output
24.90+180.00+45.50
250.40
```

A Mac needs a `-` for the input: `… | paste -sd , -`. That works here too.

## Two lines into one row

A `-` stands for the input. Given twice, `paste` takes a line for the first column and the next line for
the second:

```run
paste -d , - - < contacts.txt
```

```output
Ada Olsen,ada@example.com
Ben Baker,ben@example.com
```

With three times `-` you get three columns.

## Output of commands as columns

`<( )` lets a command stand in for a file:

```run
paste -d ' ' <(seq 3) names.txt
```

```output
1 lamp
2 desk
3 chair
```

## Usual mistakes

- **The rows don't belong together.** `paste` goes by line number only. If the files are in a different
  order or a line is missing, prices end up behind the wrong names. To match by a common value, use
  `join`.
- **`-d ', '` doesn't put a comma and a space.** It's a list: a comma after the first column, a space
  after the second. Use `paste -d , a b | sed 's/,/, /'`.
- **The columns don't line up.** A tab only jumps to the next position. `paste a b | column -t` aligns
  them.
