---
id: feed-a-file
title: "Feed it a file"
module: streams
concept: "Reading input from a file with <"
introduces: ["<"]
reuses: [">", cat, "|", "Ctrl+C", tr, wc, "./"]
check: state
---

## Story

The front desk has a small postage calculator, `~/postage.sh`. You start it, type a town and a weight
in grams, such as `Leeds;1200`, and it answers with the price. For one parcel that is quick enough.

Today there are fourteen. Their towns and weights are already in a file, `~/parcels.txt`, one per
line in exactly that form. Nobody wants to type them again.

## Goal

Let `~/postage.sh` work out the postage for all the parcels in `~/parcels.txt`, and save its answers in
`~/postage.txt`. Keep `~/parcels.txt` and the script unchanged.

Try the usual ways first: `./postage.sh parcels.txt`, then `./postage.sh` alone. If it just waits,
type `Leeds;1200` and <kbd>Enter</kbd> to see what it does. You already know how to get your prompt
back.

## Hint 1

The script doesn't open files. It reads its input, and that is normally your keyboard. You need to
connect its input to the file instead.

## Hint 2

`>` sends the output of a command into a file. The opposite arrow, `<`, takes the input of a command
from a file: `COMMAND < FILE`. You can use both arrows in one command, with two different files.

## Hint 3

Run `./postage.sh < ~/parcels.txt > ~/postage.txt`, then look at the result with
`cat ~/postage.txt`.

## Explanation

Every command has a **standard input**, stream 0. Usually it is connected to the keyboard. **`<`**
connects it to a file, and the command reads the lines as if somebody typed them very fast. At the
end of the file the input ends, and the command finishes.

```sh
./postage.sh < ~/parcels.txt > ~/postage.txt
```

So is that the same as a file name after a command, as in `cat notes.txt`? The result often is, but
someone else does the work:

| You type | Who opens the file | What the command knows |
|---|---|---|
| `wc -l notes.txt` | `wc` | the name, so it prints `14 notes.txt` |
| `wc -l < notes.txt` | the shell | only the lines, so it prints `14` |

Most commands that work with text offer both. A few read *only* their input, like this script. The
best-known one is `tr`. You have used it behind a pipe, `cat codes.txt | tr a-z A-Z`. With the arrow
it needs no `cat`: `tr a-z A-Z < codes.txt`.

Two usual mistakes:

- **The same file on both sides:** in `./postage.sh < parcels.txt > parcels.txt`, the shell empties
  the file for `>` before the script reads its first line. The whole list is lost. Always write to
  another file.
- **The wrong arrow:** `./postage.sh > parcels.txt` empties the file as well, and then waits for you
  to type. The arrow shows the direction: `< file` flows into the command, `> file` flows out of it.
