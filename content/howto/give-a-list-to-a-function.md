---
title: How do I give a list to a function?
description: Pass a Bash array to a function, alone or with other arguments, and let the function change it.
category: Text and variables
keywords: [pass array to function, array as argument, function with array parameter, array by reference, nameref, "local -n", return array from function, list parameter]
related: [syntax/functions, syntax/arrays, syntax/positional-parameters, commands/declare, howto/get-a-result-from-a-function]
exercises: [function-inputs, every-argument]
---

```run
total() {
  local sum=0 price
  for price in "$@"; do sum=$(( sum + price )); done
  echo "$sum"
}
prices=(25 140 12)
total "${prices[@]}"
```

```output
177
```

A function gets words, not a list. `"${prices[@]}"` hands over every element as a word of its own, and inside the
function, `"$@"` is all of them. Elements with spaces stay whole, as long as both are in quotes.

A script gets a list in the same way: `bash total.sh "${prices[@]}"`.

## Something else as well

Put the single values first. `shift` removes them, and the rest is the list:

```run
pack() {
  local city=$1
  shift
  local items=("$@")
  echo "to $city: ${#items[@]} items, the first is ${items[0]}"
}
order=("desk lamp" rug)
pack Oslo "${order[@]}"
```

```output
to Oslo: 2 items, the first is desk lamp
```

## The function should change the list

The elements above are copies. To work on the list itself, pass its *name* and make a second name for it with
`local -n`:

```run
add_item() {
  local -n list_ref=$1
  list_ref+=("$2")
}
add_item order "office chair"
printf '%s\n' "${order[@]}"
```

```output
desk lamp
rug
office chair
```

In the call, there's no `$` in front of `order`. This is also the way to pass two lists, or an
[associative array](/syntax/associative-arrays/). It needs Bash 4.3.

## Get a list back

Let the function print one element per line, and read the lines into an array:

```run
above() {
  local limit=$1 price
  shift
  for price in "$@"; do
    if (( price > limit )); then echo "$price"; fi
  done
}
mapfile -t large < <(above 20 "${prices[@]}")
echo "${#large[@]} prices above 20: ${large[*]}"
```

```output
2 prices above 20: 25 140
```

## Usual mistakes

- **`total "$prices"`** passes only the first element.
- **`total "${prices[*]}"`**, with a star, makes one single argument of all elements.
- **`circular name reference`**: the name after `local -n` is the same as the name of the list outside. Choose one that
  nobody else uses, such as `list_ref`.
- **`export prices`** doesn't help another script. Only plain text can be exported.
