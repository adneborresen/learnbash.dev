---
title: "Line continuation: `\\`"
description: A backslash at the very end of a line joins the next line to it, so that a long command can be written over several.
category: Basics
keywords: [break long command, multi-line command, wrap long line, backslash at end of line, split command over lines]
related: [syntax/escape, syntax/pipe, syntax/arrays, syntax/here-document]
exercises: []
setup: |
  mkdir -p shop/cache
  printf 'lamp 24\n' > shop/prices.txt
  touch shop/cache/page1.tmp
---

## A long command over several lines

Bash removes a backslash at the end of a line together with the line break. The command goes on as if it
were one line.

```run
tar -czf shop.tar.gz \
  --exclude='*.tmp' \
  --exclude='.git' \
  shop
tar -tzf shop.tar.gz | sort
```

```output
shop/
shop/cache/
shop/prices.txt
```

While you type, the prompt changes to `>`: Bash is waiting for the rest. Indent the following lines, so that
readers see that they belong together.

## Where you don't need it

After `|`, `&&` and `||` Bash knows that the command isn't complete. The same goes for an open quote or
round bracket.

```run
printf '%s\n' desk lamp desk bin desk |
  sort |
  uniq -c |
  sort -rn |
  head -n 1
```

```output
      3 desk
```

Many people put the pipe at the beginning of the next line instead. Then the backslash is needed:

```run
printf '%s\n' desk lamp desk \
  | sort \
  | uniq
```

```output
desk
lamp
```

## In quotes

In double quotes the line break disappears too. In single quotes, a backslash is an ordinary character
and the line break stays.

```run
echo "one \
line"
echo 'two \
lines'
```

```output
one line
two \
lines
```

For a text of several lines, a [here-document](/syntax/here-document/) is easier to read.

## Comments between the lines

A comment can't stand between continued lines. An [array](/syntax/arrays/) can hold them, and needs no
backslashes at all:

```run
options=(
  --exclude='*.tmp'
  --exclude='.git'   # never in a release
)
tar -czf release.tar.gz "${options[@]}" shop
tar -tzf release.tar.gz | wc -l
```

```output
3
```

## Usual mistakes

- **A space after the backslash.** Then it's the space that is escaped, and the command ends there, with a space
  as an extra argument: `ls` would say `cannot access ' '`. The next line becomes a command of its own, usually with
  `command not found`. `grep -nE '\\ +$' SCRIPT` finds such lines.
- **A forgotten backslash** has the same effect. The error message names the line that ran by itself; the
  backslash is missing one line above it.
- **A backslash on the last line** joins whatever comes next to the command.
- **Windows line endings.** An invisible character stands between the backslash and the end of the line.
  `sed -i 's/\r$//' SCRIPT` removes it.
