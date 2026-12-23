---
title: How do I go through a list?
description: Run a command for each element of a Bash array, with its number, together with a second list, or from a text.
category: Text and variables
keywords: [loop over array, iterate array, foreach, loop with index, for each element, loop through comma separated string, two arrays at once, enumerate]
related: [syntax/arrays, syntax/for-loop, syntax/break-continue, howto/split-text-at-a-comma, guides/safe-loops-over-files]
exercises: [once-for-each, a-list, skip-and-stop]
---

```run
cities=(Oslo "San José" Leeds)
for city in "${cities[@]}"; do
  echo "shipping to $city"
done
```

```output
shipping to Oslo
shipping to San José
shipping to Leeds
```

`"${cities[@]}"` is every element as a word of its own. The quotes keep `San José` together.

## With a number

`"${!cities[@]}"`, with a `!`, gives the numbers of the elements instead. They start at 0:

```run
for i in "${!cities[@]}"; do
  echo "$(( i + 1 )). ${cities[i]}"
done
```

```output
1. Oslo
2. San José
3. Leeds
```

The number is also what you need to change the list: `cities[i]=…`. A new value for `city` in the first loop doesn't
reach it.

## Two lists side by side

```run
prices=(5 12 8)
for i in "${!cities[@]}"; do
  echo "${cities[i]}: ${prices[i]} euros"
done
```

```output
Oslo: 5 euros
San José: 12 euros
Leeds: 8 euros
```

This depends on the same order in both lists. If one belongs to the other, an
[associative array](/syntax/associative-arrays/) such as `price[Oslo]=5` can't get out of step.

## The list is a text

A setting often holds several names with spaces between them. `read -a` makes a list of it:

```run
SERVERS="web01 web02 db01"
read -r -a servers <<< "$SERVERS"
for server in "${servers[@]}"; do echo "checking $server"; done
```

```output
checking web01
checking web02
checking db01
```

`for server in $SERVERS` without quotes does the same here, but it would also replace a `*` with the names of files. For
commas, see [splitting a text](/howto/split-text-at-a-comma/).

## Not all of them

```run
for city in "${cities[@]:1}"; do echo "$city"; done
```

```output
San José
Leeds
```

`:1` leaves out the first element. Inside a loop, `continue` goes on with the next element, and `break`
[stops](/syntax/break-continue/).

## Usual mistakes

- **`for city in $cities`** only sees the first element.
- **`for city in "${cities[*]}"`**, with a star, runs once, with all elements in one text.
- **`for (( i = 0; i <= ${#cities[@]}; i++ ))`** goes one too far: the last number is one less than the count. After
  `unset 'cities[1]'` there are gaps as well. `"${!cities[@]}"` is right in both cases.
- **Files in a list made with `$(ls)`.** Use a wildcard: `for file in *.csv`.
