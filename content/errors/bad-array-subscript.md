---
title: "bad array subscript"
description: "The part in the square brackets can't be used: usually a variable that is empty, or a place counted from the end of a list that is too short."
category: Scripts
keywords: ["bash: bad array subscript", "associative array empty key", "bash last element of empty array", "bash negative index", "bash dictionary empty key", "bash script loop stops array"]
related: [syntax/associative-arrays, syntax/arrays, errors/unbound-variable, howto/first-and-last-of-a-list, guides/read-csv-and-json]
exercises: [look-it-up, a-list]
setup: |
  printf '%s\n' 'lamp;12' ';4' 'chair;45' > stock.csv
---

## What it means

The brackets hold the key or the number of an element. Bash can't use what is in there:

```run
declare -A price
name=""
price[$name]=12
```

```output
-bash: price[$name]: bad array subscript
```

There are two usual causes: the key is empty, or the list is shorter than you think.

## The key is empty

In a lookup table (`declare -A`), any text can be a key, except an empty one. Mostly, the variable gets its value from a
file, and one line of the file has a gap:

```run
cat stock.csv
declare -A price
while IFS=';' read -r name value; do
  price[$name]=$value
done < stock.csv
echo "${#price[@]} goods"
```

```output
lamp;12
;4
chair;45
-bash: price[$name]: bad array subscript
1 goods
```

Look at the last line. The mistake didn't only skip one line of the file: **it ended the whole loop**, and the chair is missing. A script
goes on after the loop as if nothing had happened.

So check the key first:

```run
declare -A price
while IFS=';' read -r name value; do
  if [[ -z $name ]]; then
    echo "no name in the line with $value, left out" >&2
    continue
  fi
  price[$name]=$value
done < stock.csv
echo "${#price[@]} goods"
```

```output
no name in the line with 4, left out
2 goods
```

If empty keys are normal in your data, for example when you count words, put a character in front of every key:

```run
declare -A count
for city in Rome "" Oslo Rome; do
  key="_$city"
  count[$key]=$(( ${count[$key]:-0} + 1 ))
done
echo "Rome: ${count[_Rome]}, unknown: ${count[_]}"
```

```output
Rome: 2, unknown: 1
```

Reading with an empty key gives the message too, and the result is empty.

## The list is too short

`-1` is the last element, `-2` the one before it. If there are fewer, there's nothing to count from:

```run
files=()
echo "newest: ${files[-1]}"
```

```output
-bash: files: bad array subscript
newest:
```

This command doesn't fail, and only the message shows that something is wrong. Ask for the number of elements first:

```run
if (( ${#files[@]} > 0 )); then
  echo "newest: ${files[-1]}"
else
  echo "no files"
fi
```

```output
no files
```

With a number from the front, there is no message at all: `${files[7]}` is just empty if there is no such element.

## On a Mac

The Bash that comes with macOS is version 3.2. It doesn't know negative numbers, so even `${list[-1]}` with a full list gives this
message. This works everywhere:

```run
list=(lamp desk chair)
echo "${list[${#list[@]}-1]}"
```

```output
chair
```

`declare -A` doesn't exist there either: [which version has what](/guides/bash-versions/).

## Usual mistakes

- **A forgotten `declare -A`.** Then `price[lamp]=12` is a list, and `lamp` counts as a variable with a number. All goods land in place 0. There is
  no message for that.
- **`list[]=x`** to add something at the end, as in PHP. In Bash, it's `list+=(x)`.
- **A space as the key by accident** doesn't give a message, but you'll never find the element again. [Trim the
  spaces](/howto/trim-spaces/) before you use the text.
- **`2> /dev/null` behind the loop.** It hides the message, and the loop still ends too early.
