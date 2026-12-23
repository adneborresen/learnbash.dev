---
title: "Associative array: `declare -A`"
description: "A table that finds a value by its name: a price for an item, a count for a word. It needs declare -A first."
category: Variables and expansion
keywords: [dictionary, hash map, hash table, key value, lookup table, map, word frequency, loop over keys, associative array keys, hashmap, dict]
related: [syntax/arrays, commands/declare, syntax/for-loop, commands/awk]
exercises: [look-it-up, stock-report, count-by-extension, merge-configs, wordcount-table]
setup: |
  printf 'lamp\ndesk\nlamp\nrug\nlamp\ndesk\n' > orders.txt
---

## A name for every value

An ordinary array counts its elements: 0, 1, 2. In an associative one you choose the name (the key)
yourself.

```run
declare -A price=(
  [lamp]=24
  [desk]=180
  ["desk lamp"]=39
)
echo "A desk costs ${price[desk]}"
echo "A desk lamp costs ${price["desk lamp"]}"
```

```output
A desk costs 180
A desk lamp costs 39
```

`declare -A` is required, once, before the first use.

## Set, change, remove

```run
price[rug]=75
price[lamp]=22
unset 'price[desk]'
echo "${#price[@]} prices, lamp ${price[lamp]}"
```

```output
3 prices, lamp 22
```

## Go through all of them

`"${!price[@]}"` gives the keys. With a key you get the value:

```run
for item in "${!price[@]}"; do
  echo "$item: ${price[$item]}"
done | sort
```

```output
desk lamp: 39
lamp: 22
rug: 75
```

The keys come in no useful order, not the one in which you wrote them. Sort the output, as here, if the order
matters.

## Is the key there?

A missing key gives an empty text, without an error. There are two ways to deal with it:

```run
item=chair
echo "${price[$item]:-no price}"
if [[ -v price[$item] ]]; then echo "known"; else echo "unknown: $item"; fi
```

```output
no price
unknown: chair
```

`${…:-…}` uses a [default value](/syntax/default-values/). `[[ -v … ]]` asks whether the entry exists, so it
also tells a missing entry from an empty one.

## Count things

Use each word as a key, and add 1 whenever it comes up. `:-0` stands in for a key that isn't there yet:

```run
declare -A count
while read -r item; do
  count[$item]=$((${count[$item]:-0} + 1))
done < orders.txt
echo "lamps ordered: ${count[lamp]}"
```

```output
lamps ordered: 3
```

For counting the lines of a file on their own, `sort orders.txt | uniq -c` is shorter still. For large files
or several columns, use [`awk`](/commands/awk/).

## Usual mistakes

- **No `declare -A`.** Then it's an ordinary array, and every word used as a key means element 0. All values
  end up in the same place, and the last one wins.
- **A value instead of the keys.** `"${price[@]}"` gives the values, `"${!price[@]}"` the keys.
- **In a function**, `declare -A` makes a table that only exists there. Use `declare -gA` for one that remains.
- **An empty key** is an error: `bad array subscript`. Check the variable before you use it as a key.
- **`declare: -A: invalid option`** on a Mac. Its Bash 3.2 doesn't have associative arrays. Install a newer
  Bash, or use `case`.
