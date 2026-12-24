---
title: "For loop: `for … in …; do … done`"
description: Repeats commands once for each word, file, number or array element in a list.
category: Loops and functions
keywords: [bash for loop, loop over files, foreach, for i in, count from 1 to 10, repeat command, iterate, for each file in folder]
related: [syntax/while-loop, syntax/read-lines, syntax/break-continue, syntax/brace-expansion, guides/safe-loops-over-files]
exercises: [once-for-each, every-file, count-to-ten, loop-as-a-stage, fizzbuzz, tidy-downloads]
setup: |
  mkdir orders
  printf 'sofa\nlamp\n' > orders/april.txt
  printf 'desk\n' > 'orders/early may.txt'
---

## A complete example

```run
for product in desk lamp sofa; do
  echo "checking $product"
done
```

```output
checking desk
checking lamp
checking sofa
```

The commands between `do` and `done` run once for each word after `in`. Each time, the variable holds the
next word. You choose its name, and write it without `$` after `for`.

## Every file

The shell replaces the pattern by the names of the files that match:

```run
for file in orders/*.txt; do
  echo "lines in $file: $(wc -l < "$file")"
done
```

```output
lines in orders/april.txt: 2
lines in orders/early may.txt: 1
```

Names with spaces arrive in one piece. They stay in one piece as long as you write `"$file"` in double quotes.

When nothing matches, the pattern itself is left, and the loop runs once with that. To be safe, skip what
doesn't exist:

```run
for file in orders/*.csv; do
  [[ -e $file ]] || continue
  echo "reading $file"
done
```

There are no CSV files here, so it prints nothing. `shopt -s nullglob` at the start
of a script does the same for all patterns: those without a match disappear.

## Count

For fixed limits, use a range:

```run
for i in {1..3}; do echo "try $i"; done
for n in {08..10}; do echo "backup-$n"; done
```

```output
try 1
try 2
try 3
backup-08
backup-09
backup-10
```

`{0..20..5}` counts in steps of five. When a limit is in a variable, use the form with double brackets. Its
three parts are the start, the condition for going on, and what happens after each round:

```run
count=3
for (( i = 1; i <= count; i++ )); do
  echo "page $i of $count"
done
```

```output
page 1 of 3
page 2 of 3
page 3 of 3
```

## Every argument of a script, every element of an array

```run
sizes=(small medium "extra large")
for size in "${sizes[@]}"; do echo "size: $size"; done
```

```output
size: small
size: medium
size: extra large
```

In a script, `for name in "$@"` goes through its arguments. The quotes are needed in both cases.

## All results together

A redirection or a pipe after `done` applies to everything the loop prints:

```run
for file in orders/*.txt; do head -n 1 "$file"; done | sort > first.txt
cat first.txt
```

```output
desk
sofa
```

`first.txt` contains the first line of each file, in alphabetical order.

## Usual mistakes

- **`for file in $(ls)`** splits names at spaces. Write `for file in *`.
- **`for file in "*.txt"`** runs once, with the text `*.txt`. The pattern must not be in quotes.
- **`{1..$count}`** isn't a range: the braces are handled before the variable is filled in. Use `(( ))`.
- **`for $file in …`** gives `not a valid identifier`. No `$` after `for`.
- **Going through the lines of a file** with `for line in $(cat list.txt)` gives single words. Use a
  [`while read` loop](/syntax/read-lines/).
- **A dry run is missing.** Before a loop that renames or deletes, put `echo` in front of the command and look
  at what it would do.
