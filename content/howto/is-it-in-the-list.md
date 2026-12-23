---
title: How can I tell whether a value is in a list?
description: Look for a value in a Bash array, among a few fixed words, or in the lines of a file.
category: Text and variables
keywords: [array contains, check if value in array, in_array, element in list, one of several values, find index in array, member of list, allowed values]
related: [syntax/arrays, syntax/associative-arrays, syntax/case, commands/grep, howto/string-contains]
exercises: [look-it-up, choose-a-path]
setup: |
  printf 'ada@example.com\nben@example.com\n' > customers.txt
---

```run
in_list() {
  local wanted=$1 item
  shift
  for item in "$@"; do
    [[ $item == "$wanted" ]] && return 0
  done
  return 1
}
items=(lamp "desk lamp" rug)
if in_list rug "${items[@]}"; then echo "we sell rugs"; fi
in_list desk "${items[@]}" || echo "no desks"
```

```output
we sell rugs
no desks
```

Bash has no test for this, so the function compares one element after the other. The first argument is the value,
`shift` removes it, and `"$@"` is then the list. `return 0` means yes, `return 1` means no.

## A few fixed values

If you know the values when you write the script, `case` needs no list:

```run
size=medium
case $size in
  small | medium | large) echo "size $size" ;;
  *) echo "unknown size: $size" >&2 ;;
esac
```

```output
size medium
```

## Many values, or many questions

An [associative array](/syntax/associative-arrays/) finds a key directly, without a loop. Use the values as keys:

```run
declare -A known
for item in "${items[@]}"; do known[$item]=1; done
for order in rug chair; do
  if [[ -v known[$order] ]]; then
    echo "$order: yes"
  else
    echo "$order: no"
  fi
done
```

```output
rug: yes
chair: no
```

## The list is a file

```run
if grep -qxF "ada@example.com" customers.txt; then echo "a customer"; fi
```

```output
a customer
```

`-x` only accepts whole lines, `-F` takes the dots literally, and `-q` prints nothing.

## Where in the list?

Go through the numbers of the elements:

```run
for i in "${!items[@]}"; do
  [[ ${items[i]} == "desk lamp" ]] && echo "at position $i"
done
```

```output
at position 1
```

## Usual mistakes

- **`[[ ${items[*]} == *desk* ]]`** makes one text of the list and finds `desk` in `desk lamp`. Spaces around the word
  don't help either, because the elements can contain spaces themselves.
- **`[[ $items == rug ]]`** only compares the first element.
- **Forgotten quotes in `in_list rug ${items[@]}`.** `desk lamp` becomes two elements, and suddenly there's a `desk` in
  the list.
