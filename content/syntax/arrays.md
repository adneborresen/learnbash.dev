---
title: "Array: `a=(…)`"
description: "A list in one variable. Each element stays whole, even with spaces in it, which makes arrays right for file names."
category: Variables and expansion
keywords: [list, list of values, loop over list, append to array, length of array, last element, number of elements, add to array, array length, array of strings, print array, array, bash arrays]
related: [syntax/associative-arrays, commands/mapfile, syntax/for-loop, syntax/word-splitting, commands/declare]
exercises: [a-list, grow-the-list, lines-into-a-list, csv-column, roman-numerals, tic-tac-toe]
setup: |
  touch 'desk lamp.png' chair.png rug.png
  printf 'Oslo\nSan José\nRome\n' > cities.txt
---

## Make a list and go through it

The elements stand in round brackets, separated by spaces. Quote the ones that contain spaces.

```run
items=(chair "desk lamp" rug)
for item in "${items[@]}"; do
  echo "in stock: $item"
done
```

```output
in stock: chair
in stock: desk lamp
in stock: rug
```

`"${items[@]}"` means all elements, each as its own word. The quotes are essential: without them,
`desk lamp` becomes two.

## The forms you need

```run
echo "${items[0]}"
echo "${items[-1]}"
echo "${#items[@]}"
echo "${items[@]:1:2}"
```

```output
chair
rug
3
desk lamp rug
```

| Form | What you get |
|---|---|
| `${items[0]}` | The first element; counting starts at 0 |
| `${items[-1]}` | The last one (not in the old Bash 3.2 on a Mac) |
| `"${items[@]}"` | All elements |
| `${#items[@]}` | How many there are |
| `"${items[@]:1:2}"` | Two elements, starting with number 1 |
| `"${!items[@]}"` | The numbers (indexes) of all elements |

There's no form that asks whether a value is in the list. Compare each one in a loop, or use an
[associative array](/syntax/associative-arrays/), which can answer that directly.

## Add, change, remove

```run
items+=(bin)
items[0]=armchair
unset 'items[1]'
echo "${items[@]}"
echo "${!items[@]}"
```

```output
armchair rug bin
0 2 3
```

`unset` leaves a gap: there's no number 1 any more. `items=("${items[@]}")` numbers them again.

## Fill it from files or commands

A wildcard gives one element for each file. For lines, use [`mapfile`](/commands/mapfile/):

```run
pictures=(*.png)
echo "${#pictures[@]} pictures"
mapfile -t cities < cities.txt
echo "${cities[1]}"
```

```output
3 pictures
San José
```

`cities=($(cat cities.txt))` looks shorter, but it splits `San José` into two elements.

If no file matches, `pictures` has one element, `*.png`. `shopt -s nullglob` before it gives an empty list
instead.

## Put a command together

An array is the right place for options that depend on something. Every element becomes exactly one argument:

```run
options=(-name '*.png')
only_new=yes
if [ "$only_new" = yes ]; then options+=(-mtime -7); fi
find . "${options[@]}" | sort
```

```output
./chair.png
./desk lamp.png
./rug.png
```

## Print it

`"${items[*]}"`, with a star, joins all elements into one text. The first character of `IFS` stands between
them:

```run
(IFS=,; echo "${items[*]}")
printf '%s\n' "${items[@]}" | sort
```

```output
armchair,rug,bin
armchair
bin
rug
```

`declare -p items` shows the contents exactly as they are, which helps when something looks odd.

## Usual mistakes

- **`$items`** is only the first element. All of them are `"${items[@]}"`.
- **`$items[1]`** without braces is the first element followed by the text `[1]`.
- **`${#items}`** isn't the number of elements but the length of the first one. The number is `${#items[@]}`.
- **`items=(a, b, c)`.** The commas become part of the elements. Only spaces separate them.
- **`items+=bin`** without brackets adds the text to the first element.
- **`export items`** has no effect on other programs. Only plain text can be exported: pass the elements as
  arguments.
- **`#!/bin/sh`** has no arrays. The message is `syntax error: unexpected "("`, on Debian and Ubuntu
  `Syntax error: "(" unexpected`. Write `#!/bin/bash`.
