---
id: a-list
title: A list
module: data-in-bash
concept: "Several values under one name: arrays"
introduces: [arrays]
reuses: [for, "$@", "$#", quoting, variables, "${#}", echo]
check: state
edit: [closing-round.sh]
other_ways:
  one-per-line: "With one item per line, the list is easier to extend, and there is room for notes. `printf` uses its format again for each item, so there is no need for a loop."
---

## Story

In the evening, someone walks through all rooms of the warehouse and checks the lights and the doors.
Noor's script `~/closing-round.sh` prints the checklist. There are four rooms, but the list shows six,
and yesterday a new colleague spent ten minutes looking for a room called "bay".

## Goal

Change `~/closing-round.sh` so that it keeps the rooms in a real list, an **array** called `rooms`, and
prints exactly this:

```
Rooms to check: 4
[ ] Kitchen
[ ] Cold store
[ ] Loading bay
[ ] Office
```

The number in the first line must come from the list. Rooms are added now and then, and nobody should
have to remember to change it. (The check adds one to your list to see whether everything follows.)

## Hint 1

`rooms` is one long text at the moment. The loop cuts it at every space, and it has no way to know that
"Loading bay" belongs together. Quotes around `$rooms` don't help either: then there is one line with
everything on it. The names have to be kept apart from the start.

## Hint 2

Round brackets make a list: `colours=(red "dark blue" green)` has three items. The quotes keep an item
with a space together. `"${colours[@]}"` stands for all items, each in one piece, just as `"$@"` does
for all arguments. `${#colours[@]}` is their number.

## Hint 3

The list, with the other two rooms still to be added:

```sh
rooms=(Kitchen "Cold store")
echo "Rooms to check: ${#rooms[@]}"
for room in "${rooms[@]}"; do
```

The rest of the loop stays as it is.

## Explanation

An **array** is a variable with several values in it. Each value is an *item* or *element*, and each has
a number, starting with 0:

```sh
rooms=(Kitchen "Cold store" "Loading bay" Office)
```

| You write | You get |
|---|---|
| `"${rooms[@]}"` | all items, each as a word of its own |
| `${#rooms[@]}` | how many there are: `4` |
| `${rooms[0]}` | the first item: `Kitchen` |
| `${rooms[1]}` | the second: `Cold store` |
| `${rooms[-1]}` | the last: `Office` |

You know most of this already. The arguments of a script are a list too: `"$@"` corresponds to
`"${rooms[@]}"`, and `$#` to `${#rooms[@]}`.

The braces are needed here, and so are the quotes. Most mistakes with arrays give no error message, only
a strange result:

| Mistake | What happens |
|---|---|
| `${rooms[@]}` without quotes | the items are split at their spaces after all |
| `$rooms` or `${rooms}` | only the first item |
| `${#rooms}` | the length of the first item: `7` |
| `"${rooms[*]}"` | all items in a single text |
| `(Kitchen, Office)` | the comma becomes part of the name: `Kitchen,` |

Items are separated by spaces or line breaks, never by commas. For a longer list, put one item on each
line between the brackets.

`declare -p rooms` shows exactly what is in an array. It's the quickest way to find out why a list
doesn't do what you expect.

An array can be handed to any command: `mkdir "${folders[@]}"` creates all the folders at once. It lives
only in the shell or script where it was made: arrays can't be exported.
