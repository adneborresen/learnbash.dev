---
title: How do I remove an element from a list?
description: Take an element out of a Bash array by its position or by its value, without leaving a gap or an empty element.
category: Text and variables
keywords: [remove from array, delete array element, unset array, remove by value, filter array, array without element, remove first element, remove last element, reindex array]
related: [syntax/arrays, commands/unset, howto/first-and-last-of-a-list, howto/is-it-in-the-list, howto/loop-over-a-list]
exercises: [a-list, grow-the-list]
---

```run
items=(lamp "desk lamp" rug chair)
unset 'items[2]'
items=("${items[@]}")
declare -p items
```

```output
declare -a items=([0]="lamp" [1]="desk lamp" [2]="chair")
```

Counting starts at 0, so `items[2]` is the third element. `declare -p` shows the list with its numbers.

The second step is there because `unset` leaves a gap: without it, the numbers would be 0, 1 and 3, and `${items[2]}`
would be empty. `items=("${items[@]}")` makes a new list with new numbers. If you only go through the list with
`for item in "${items[@]}"`, the gap does no harm.

## By its value

Make a new list of everything you want to keep:

```run
kept=()
for item in "${items[@]}"; do
  [[ $item == lamp ]] || kept+=("$item")
done
items=("${kept[@]}")
declare -p items
```

```output
declare -a items=([0]="desk lamp" [1]="chair")
```

This removes every `lamp`, and leaves `desk lamp` alone. If the value is in a variable, put it in quotes:
`[[ $item == "$unwanted" ]]`. Otherwise a `*` in it matches anything.

Any other test works in the same place. `[[ -z $item ]]` leaves out the empty elements, `[[ $item == *lamp* ]]`
everything with `lamp` in it.

## Several values

```run
servers=(web01 web02 test01 db01 test02)
kept=()
for server in "${servers[@]}"; do
  case $server in
    test* | web02) ;;
    *) kept+=("$server") ;;
  esac
done
echo "${kept[@]}"
```

```output
web01 db01
```

`case` compares with wildcards, so `test*` covers both test servers. If the unwanted values are a list themselves, use
the function from [Is a value in a list?](/howto/is-it-in-the-list/)

## The first or the last

```run
queue=(anna ben carla dora)
queue=("${queue[@]:1}")
unset 'queue[-1]'
echo "${queue[@]}"
```

```output
ben carla
```

`:1` takes everything from number 1 on, and the numbers start at 0 again. At the end there's no gap, so `unset` is
enough. The old Bash on a Mac needs `queue=("${queue[@]:0:${#queue[@]}-1}")` instead.

## By its key

In an [associative array](/syntax/associative-arrays/), the key takes the place of the number:

```run
declare -A price=([lamp]=25 [rug]=70)
unset 'price[rug]'
echo "${!price[@]}"
```

```output
lamp
```

## Usual mistakes

- **`items=("${items[@]/lamp}")`** is often recommended, but it removes text, not elements: `desk lamp` becomes `desk `,
  and `lamp` becomes an empty element that still counts.
- **`unset items[2]` without quotes.** If the folder has a file called `items2`, Bash puts its name there, and nothing
  is removed.
- **`unset items`** removes the whole list.
- **`for i in "${!items[@]}"` with `items=("${items[@]}")` inside the loop.** The numbers change while you go through
  them, and elements are skipped. Renumber after the loop.
