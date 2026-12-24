---
title: How do I sort a list in Bash?
description: Put the elements of a Bash array in order, by letter or by number, with or without duplicates.
category: Text and variables
keywords: [sort array, sort numbers in array, remove duplicates from array, unique values, reverse array, largest number, smallest number, sort associative array by value, reverse array]
related: [commands/sort, commands/mapfile, syntax/arrays, syntax/process-substitution, howto/first-and-last-of-a-list]
exercises: [lines-into-a-list, put-lines-in-order]
---

```sh
mapfile -t sorted < <(printf '%s\n' "${items[@]}" | sort)
```

Bash can't sort an array itself, but `sort` can sort lines. So `printf` prints each element on a line, and
`mapfile` reads the sorted lines into a new array.

```run
items=(rug "desk lamp" chair rug)
mapfile -t sorted < <(printf '%s\n' "${items[@]}" | sort)
printf '%s\n' "${sorted[@]}"
```

```output
chair
desk lamp
rug
rug
```

`< <(…)` has a space between the two `<`. To keep only one of each, write `sort -u`:

```run
mapfile -t sorted < <(printf '%s\n' "${items[@]}" | sort -u)
echo "${#sorted[@]} different ones"
```

```output
3 different ones
```

## Numbers

Without `-n`, 100 would come before 9. After sorting, the smallest and the largest are at the ends:

```run
prices=(25 9 100 40)
mapfile -t sorted < <(printf '%s\n' "${prices[@]}" | sort -n)
echo "from ${sorted[0]} to ${sorted[-1]}"
```

```output
from 9 to 100
```

`-r` turns the order round. For versions such as `1.9` and `1.10`, use `-V`.

## Only print it

If you don't need the sorted list afterwards, leave out `mapfile`:

```run
printf '%s\n' "${prices[@]}" | sort -rn | head -n 2
```

```output
100
40
```

## A table by its values

An [associative array](/syntax/associative-arrays/) has no order. Print value and key on each line, and sort those:

```run
declare -A stock=([lamp]=12 [desk]=3 [rug]=40)
for item in "${!stock[@]}"; do
  echo "${stock[$item]} $item"
done | sort -rn
```

```output
40 rug
12 lamp
3 desk
```

## Usual mistakes

- **An empty list** becomes a list with one empty element, because `printf` prints one line in any case. Sort only if
  `(( ${#items[@]} ))` is true.
- **`sorted=($(… | sort))`** cuts `desk lamp` into two elements.
- **`… | sort | mapfile -t sorted`** leaves `sorted` empty: the last part of a pipe runs in a copy of the shell.
- **`mapfile: command not found`**: the old Bash on a Mac doesn't have it. See [`mapfile`](/commands/mapfile/).
- **An element with a line break in it** becomes two, because `sort` works with lines.
- **Capitals first, or not?** That depends on the language settings. `LC_ALL=C sort` gives the same order everywhere.
