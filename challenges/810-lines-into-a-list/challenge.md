---
id: lines-into-a-list
title: Lines into a list
module: data-in-bash
concept: "Reading a file into an array, one item per line"
introduces: [mapfile]
reuses: [arrays, "$( )", "<", "<( )", for, "$(( ))", quoted variables]
check: state
edit: [box-labels.sh]
---

## Story

Furniture is delivered in several boxes, and customers often call because "something is missing", when
one box is still in the van. So every box gets a label such as `Box 2 of 4: Doors`. Mehmet has written
a script for that, `~/box-labels.sh`. For a sideboard in four boxes, it prints sixteen labels. The first
is `Box 1 of 16: Top`, and on some of the others there is the name of a file.

## Goal

The script gets a file with one line for each box. Change `~/box-labels.sh` so that every **line**
becomes one label. `./box-labels.sh sideboard.txt` must print exactly this:

```
Box 1 of 4: Top and back panel
Box 2 of 4: Doors (2 * 60 cm)
Box 3 of 4: Legs
Box 4 of 4: Screws, hinges and glue
```

- The text on the label is the line as it is in the file, including double spaces and signs like `*`.
- The last line of a list may lack its line break, because some editors don't add one. That box counts
  too.

`~/bunk-bed.txt` is a second list to try. The check uses others. Leave both files as they are.

## Hint 1

Look at the script with `cat ~/box-labels.sh`. The loop is right. The mistake is where the list is
made: `$(cat …)` without quotes is split at every space, so each word becomes an item, and the `*` is a
wildcard. With quotes, the whole file would be a single item. You need something in between.

## Hint 2

`mapfile` reads lines from its input and puts them into an array, one item per line. `-t` (trim) leaves
out the line break at the end of each. It reads its input, so the file comes with `<`.

## Hint 3

Replace the line that begins with `boxes=(` by:

```sh
mapfile -t boxes < "$1"
```

`boxes` stands there without a `$`, as with `read`: it's the name of the array to fill.

## Explanation

**`mapfile -t boxes < file`** reads all lines of a file into the array `boxes`: the first line becomes
`${boxes[0]}`, the second `${boxes[1]}`, and so on. Spaces, stars and quotes in a line have no special
meaning. An empty line becomes an empty item.

| You write | Items for `sideboard.txt` |
|---|---|
| `boxes=($(cat sideboard.txt))` | one per word, and the `*` turns into the names of your files |
| `boxes=("$(cat sideboard.txt)")` | one, with everything in it |
| `mapfile boxes < sideboard.txt` | four, each with its line break |
| `mapfile -t boxes < sideboard.txt` | four |

Without `-t` it looks almost right: there is an empty line after each label, because `echo` adds a
second line break to the first.

You could also use a loop with `while IFS= read -r line`. It sees one line at a time, which is fine for
long files and simple jobs. Here the script needs the total before it can print the first label, so
it's handy to have the whole list at once.

The output of a command works too, with the `<(…)` you know:

```sh
mapfile -t errors < <(grep ERROR ~/shop.log)
echo "${#errors[@]} errors, the last one: ${errors[-1]}"
```

There is a space between the two `<`. The obvious way, `grep ERROR ~/shop.log | mapfile -t errors`, looks
as if it works, but afterwards `errors` is empty. Bash runs each part of a pipe in a shell of its own,
and the array disappears together with that shell. The same happens with `… | read -r name`.

`readarray` is another name for the same command. The old Bash on macOS has neither. There, a loop with
`boxes+=("$line")` does the job.
