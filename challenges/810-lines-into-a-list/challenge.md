---
id: lines-into-a-list
title: Lines into a list
module: data-in-bash
concept: "Reading a file into an array, one item per line"
introduces: [mapfile]
reuses: [arrays, "$( )", "<", "<( )", "$@", quoted variables, "*"]
check: state
edit: [cards.sh]
other_ways:
  loop-that-adds: "The same list without `mapfile`, which also works with the old Bash on macOS. The part after `||` keeps a last line that has no line break."
---

## Story

The shop is ten years old, and there is a dinner for everybody who helped. `~/card-sheet.sh` prints the
place cards: you give it the names, and it puts up to eight on a sheet. Mehmet's script `~/cards.sh`
passes on the names from `~/guests.txt`, where each guest has a line. A star at the end of a line stands
for the vegetarian menu.

There are five guests. Mehmet got eighteen cards on three sheets. One says `Mary`, another `Ann`, and on
some there are the names of files.

## Goal

Change `~/cards.sh` so that every **line** of `~/guests.txt` becomes one card. `./cards.sh` must print
exactly this:

```
--- sheet 1 ---
[ Mary Ann Okafor ]
[ Priya Nair * ]
[ Lars Holm ]
[ Carmen del Rio * ]
[ Yusuf Demir ]
Guests: 5
```

- Everything on a line belongs on the card, also the star.
- Each run of `~/card-sheet.sh` begins a new sheet. So it has to get all the names at once.
- The last line of the list may lack its line break, because some editors don't add one. That guest
  counts too.

Leave `~/card-sheet.sh` and `~/guests.txt` as they are. The check brings its own list.

## Hint 1

Look at the script with `cat ~/cards.sh`. Two of its three commands are right. The mistake is where the
list is made: `$(cat …)` without quotes is split at every space, so each word becomes an item, and the
star is a wildcard. With quotes, the whole file would be a single item. You need something in between.

## Hint 2

`mapfile` reads lines from its input and puts them into an array, one item per line. `-t` (trim) leaves
out the line break at the end of each. As it reads its input, the file comes with `<`.

## Hint 3

Replace the line that begins with `guests=(` by:

```sh
mapfile -t guests < ~/guests.txt
```

`guests` stands there without a `$`, as with `read`: it's the name of the array to fill.

## Explanation

**`mapfile -t guests < file`** reads all lines of a file into the array `guests`: the first line becomes
`${guests[0]}`, the second `${guests[1]}`, and so on. Spaces, stars and quotes in a line have no special
meaning. An empty line becomes an empty item.

| You write | Items for the five guests |
|---|---|
| `guests=($(cat guests.txt))` | one per word, and each `*` turns into the names of your files |
| `guests=("$(cat guests.txt)")` | one, with everything in it |
| `mapfile guests < guests.txt` | five, but with their line breaks |
| `mapfile -t guests < guests.txt` | five |

Without `-t`, the result looks almost right. The line break ends up on the card, and the `]` moves to
the next line.

You could also use a loop with `while IFS= read -r guest`. It handles one line at a time, which is
fine for most jobs. Here the program wants all names at once, and for that you need the whole list.

The output of a command works too, with the `<(…)` you know:

```sh
mapfile -t errors < <(grep ERROR ~/shop.log)
echo "${#errors[@]} errors, the last one: ${errors[-1]}"
```

There is a space between the two `<`. The obvious way, `grep ERROR ~/shop.log | mapfile -t errors`, looks
as if it works, but afterwards `errors` is empty. Bash runs each part of a pipe in a shell of its own,
and the array disappears together with that shell. The same happens with `… | read -r name`.

`readarray` is another name for the same command. The old Bash on macOS has neither. There, a loop with
`guests+=("$line")` does the job.
