---
title: "Braces: `{a,b}` and `{1..5}`"
description: Writes several similar words for you, for example a series of file names or numbers.
category: Variables and expansion
keywords: [curly braces, range, sequence of numbers, count from 1 to 10, create several files, leading zeros]
related: [syntax/glob, syntax/for-loop, commands/seq, commands/mkdir, commands/cp]
exercises: [make-a-set, folders-for-the-year]
setup: |
  echo 'port=8080' > server.conf
---

## A list

Bash writes one word for every item between the commas. What stands before and after the braces is
repeated:

```run
echo page-{home,shop,contact}.html
```

```output
page-home.html page-shop.html page-contact.html
```

The command gets the finished words. So one `mkdir` creates a whole set of folders:

```run
mkdir -p site/{css,images,pages}
ls site
```

```output
css  images  pages
```

## A range

Two dots mean "from … to":

```run
echo {1..5}
echo {a..e}
echo {10..0..5}
touch day-{01..12}.log
ls day*
```

```output
1 2 3 4 5
a b c d e
10 5 0
day-01.log  day-03.log  day-05.log  day-07.log  day-09.log  day-11.log
day-02.log  day-04.log  day-06.log  day-08.log  day-10.log  day-12.log
```

A third number is the step. A leading zero gives all numbers the same width, so that the names sort in the
right order. The old Bash 3.2 on a Mac knows neither the step nor the leading zero.

It's often seen in loops: `for i in {1..5}; do …; done`.

## A quick backup copy

An item can be empty. This saves typing the name twice:

```run
cp server.conf{,.bak}
ls server*
```

```output
server.conf  server.conf.bak
```

Bash turns it into `cp server.conf server.conf.bak`. For renaming: `mv report.{txt,md}`.

## Several braces

You get every combination:

```run
echo {S,M,L}-{black,white}
```

```output
S-black S-white M-black M-white L-black L-white
```

## Look first

Put `echo` in front of a command to see what Bash makes of the braces:

```run
echo rm day-{01..03}.log
```

```output
rm day-01.log day-02.log day-03.log
```

## Braces or wildcards?

Braces only write text. Bash doesn't look whether files with these names exist. That's what you need to create
files. To find existing ones, use a [wildcard](/syntax/glob/): `day-0[1-3].log` only gives the names that are
there.

## Usual mistakes

- **A space after the comma.** `{css, images}` isn't expanded; you get the words `{css,` and `images}`.
- **Quotes.** `"site/{css,images}"` is one name with braces in it. Leave the braces outside the quotes:
  `"$dir"/{css,images}`.
- **A variable in a range.** `{1..$n}` gives the text `{1..5}`, because braces are expanded before variables. Use
  `for ((i = 1; i <= n; i++))` or `$(seq "$n")`.
- **A range between commas.** `{1,3..5}` gives `1` and `3..5`. Put the range in braces of its own:
  `{1,{3..5}}`.
- **In `sh`** on Debian, Ubuntu and this machine they don't exist: `mkdir {a,b}` creates one folder called
  `{a,b}`.
