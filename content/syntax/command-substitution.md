---
title: "Command substitution: `$(…)`"
description: Puts what a command prints into the middle of another command, or into a variable.
category: Variables and expansion
keywords: [backticks, store output in variable, command output, capture output, result of a command, "`", set a variable to the output of a command, store output in a variable]
related: [syntax/variables, syntax/word-splitting, syntax/process-substitution, commands/xargs, syntax/exit-status]
exercises: [use-a-result]
setup: |
  mkdir -p inbox
  touch inbox/a.csv inbox/b.csv inbox/c.csv
  printf 'lamp 24\ndesk 180\n' > prices.txt
  echo 1.4.2 > VERSION
---

## Use the output of a command

Bash runs the command in the brackets first, and puts its output in the place of `$(…)`.

```run
echo "There are $(ls inbox | wc -l) files in the inbox"
```

```output
There are 3 files in the inbox
```

The most common use is to keep the result in a variable:

```run
version=$(cat VERSION)
echo "Building version $version"
```

```output
Building version 1.4.2
```

For a whole file, Bash can read it without `cat`: `version=$(< VERSION)`.

## In file names

A date in the name of a backup:

```run
cp prices.txt "prices-$(date -d '2026-03-14' +%F).txt"
ls prices*
```

```output
prices-2026-03-14.txt  prices.txt
```

Without `-d`, `date` gives today's date: `$(date +%F)`.

## Quote it

The output follows the same rules as a variable: without quotes it's split at spaces and line breaks.

```run
echo $(cat prices.txt)
echo "$(cat prices.txt)"
```

```output
lamp 24 desk 180
lamp 24
desk 180
```

Quotes inside `$(…)` are separate from those outside, so this is right, and needs no backslashes:
`"$(basename "$file")"`.

Line breaks at the very end of the output are always removed, with or without quotes. That's why the text
after `$(…)` continues on the same line.

## Did it work?

An assignment has the exit status of the command in it, so you can check it directly:

```run
if price=$(grep chair prices.txt); then
  echo "found: $price"
else
  echo "no price for a chair"
fi
```

```output
no price for a chair
```

Only the normal output is caught. Error messages still go to the screen; add `2>&1` inside the brackets to
catch them too.

## The old form: backticks

`` `command` `` does the same as `$(command)`. You'll see it in older scripts. Prefer `$(…)`: it's
easier to see, and one can stand inside another.

```run
echo "This folder is called $(basename "$(pwd)")"
```

```output
This folder is called learner
```

## Usual mistakes

- **`$(ls)` in a loop.** `for f in $(ls)` breaks names at every space. Write `for f in *`.
- **Running the result by accident.** A line with only `$(cat VERSION)` tries to start a command called
  `1.4.2`. To print the output you don't need `$(…)` at all: write `cat VERSION`.
- **`$( )` and `$(( ))`.** Two brackets [calculate](/syntax/arithmetic/), one runs a command.
- **`local x=$(command)`** hides a failure, because the status is then that of `local`. Write `local x` on a
  line of its own first. In the same way, `echo "$(command)"` has the status of `echo`.
- **Variables set inside** are gone afterwards. The command runs in a [subshell](/syntax/subshell/).
