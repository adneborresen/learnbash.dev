---
title: "Quotes: `'…'` and `\"…\"`"
description: Quotes keep a text with spaces together. Single quotes keep everything as it is, double quotes still replace variables.
category: Basics
keywords: [single quotes, double quotes, quotation marks, text with spaces, string literal, "difference between ' and \"", variable not expanding in single quotes, single quotes vs double quotes]
related: [guides/quoting, syntax/word-splitting, syntax/escape, syntax/ansi-c-quoting, errors/unexpected-eof-matching]
exercises: [names-with-spaces, keep-it-together]
setup: |
  printf 'desk lamp 24\n' > 'price list.txt'
  touch march.csv april.csv
  mkdir -p 'old lists'
  touch 'old lists/february.csv'
---

## Why you need them

Bash splits a line at the spaces. A name with a space in it becomes two:

```run
cat price list.txt
cat "price list.txt"
```

```output
cat: price: No such file or directory
cat: list.txt: No such file or directory
desk lamp 24
```

The quotes are for Bash. `cat` never sees them: it gets one argument, `price list.txt`.

## Single or double

```run
shop=Lumen
echo 'Welcome to $shop'
echo "Welcome to $shop"
```

```output
Welcome to $shop
Welcome to Lumen
```

| Written as | What Bash does inside |
|---|---|
| `'…'` | Nothing. Every character stays as it is. |
| `"…"` | Replaces `$name`, `$(command)` and `$((1 + 1))`. A `\` makes the next `$`, `"`, `` ` `` or `\` ordinary. |
| no quotes | Everything: splits at spaces, replaces `*` with file names, and so on. |

Use single quotes for text that is only text, such as a pattern for `grep` or a program for `awk`. Use
double quotes as soon as there is a variable in it.

## Put double quotes around variables

`"$name"` is one argument, whatever the value is. `$name` without quotes is split at spaces, and a `*`
in it becomes a list of file names.

```run
file="price list.txt"
wc -l $file
wc -l "$file"
```

```output
wc: price: No such file or directory
wc: list.txt: No such file or directory
0 total
1 price list.txt
```

If you remember one rule about quotes, take this one: always write `"$name"`.
[Word splitting](/syntax/word-splitting/) explains what happens without them.

## Quotes inside quotes

Each kind can contain the other. For the same kind, a backslash works in double quotes:

```run
echo "It's 5 o'clock"
echo 'She said "yes"'
echo "She said \"yes\""
```

```output
It's 5 o'clock
She said "yes"
She said "yes"
```

A single quote can't be inside single quotes, not even with a backslash. End the text, add `\'`, and
begin again: `'It'\''s 5'`. This works because quotes don't separate words, only spaces do.

## Where quotes are wrong

Quotes switch wildcards and `~` off. Leave those parts outside:

```run
ls "*.csv"
ls *.csv
dir="old lists"
ls "$dir"/*.csv
```

```output
ls: cannot access '*.csv': No such file or directory
april.csv  march.csv
'old lists/february.csv'
```

In the last command only the variable is quoted. The quotes in its output come from `ls`: it puts them around
names with spaces.

## Usual mistakes

- **The prompt changes to `>`.** A quote is still open, and Bash waits for the end. Press Ctrl+C and look
  for the missing one. Often it's an apostrophe: `echo It's late`.
- **Curly quotes.** `“…”` and `‘…’` from a web page or a word processor aren't quotes for Bash. Type them
  again.
- **`"~/exports"`** looks for a folder called `~`. Write `~/exports` or `"$HOME/exports"`.
- **`event not found`.** At the prompt, a `!` in double quotes can still call up an earlier command:
  `echo "wow!wow"`. Use single quotes. In scripts this doesn't happen. More on
  [the message](/errors/event-not-found/).
- **Variables in single quotes.** `awk '{ print $1 }'` wants this: the `$1` is meant for awk. In
  `echo 'Hello $name'` it's usually a mistake.
