---
id: skip-and-stop
title: Skip and stop
module: loops-functions
concept: "Leaving out one round, or ending the loop early"
introduces: [continue, break]
reuses: [for over files, if, grep, "(( ))", "$(( ))", "$1", mv, /dev/null, "^ $"]
check: state
edit: [load-bike.sh]
other_ways:
  one-condition: "One condition for both questions, without `continue` or `break`. The loop still looks at every card, even when the bike is full. `grep -q` finds without printing."
---

## Story

Emeka delivers parcels in the town centre by bike. For every parcel there is a card in `~/parcels`.
The cards in `~/bike` are his next round. `./load-bike.sh 3` should give him the next three small
parcels, but it moves every card there is, even the one for a folding table.

## Goal

Change `~/load-bike.sh` so that `./load-bike.sh NUMBER` moves at most NUMBER cards from `~/parcels`
to `~/bike`:

- It goes through the cards in the order of their names, as it does now.
- A card with the line `size: large` stays in `~/parcels`, for the van. It doesn't count.
- When NUMBER cards have been moved, all the others stay where they are.

If there are fewer small parcels than NUMBER, all small ones are moved, without an error message.

There is always at least one card in `~/parcels`, and `~/bike` is empty at the beginning. To put the
cards back after a try: `mv ~/bike/* ~/parcels/`

## Hint 1

Inside the loop there are now two questions for each card. Is this parcel large? Then only this
round should be left out. Is the bike full? Then no further round makes sense. And the loop has to
count, but only what it really moves.

## Hint 2

`continue` ends the current round: Bash goes back to the top and takes the next file. `break` ends
the whole loop: Bash goes on below `done`. Both usually stand in an `if`.

For the count, set a variable to 0 before the loop, and add 1 after each `mv`.

## Hint 3

Put this into the loop, above the `mv`:

```sh
  if (( loaded == $1 )); then
    break
  fi
  if grep "^size: large$" "$card" > /dev/null; then
    continue
  fi
```

What's missing is `loaded=0` above the loop, and a line below the `mv` that adds 1 to it. Try
`./load-bike.sh 3`, then `ls ~/bike`.

## Explanation

Two commands change the course of a loop from the inside:

| Command | Ends | Bash goes on with |
|---|---|---|
| **`continue`** | this round | the next round |
| **`break`** | the loop | the first command below `done` |

`continue` is for "not this one", `break` for "that's enough". With `break` in place of `continue`,
the first large parcel would end everything, and Emeka would ride with one parcel instead of three.

`continue` skips everything below it in the round, so the place matters. Here the line that counts
comes after it. A parcel that was skipped isn't counted, and the bike still gets its three.

The question "is the bike full?" comes first in the round, before anything is moved. That way it also
works for 0 parcels. If you ask after the `mv` instead, one card has already gone.

You could write the same with one `if` around the rest of the loop. For a single condition that is
just as good. With several, `continue` keeps the lines from moving further and further to the right:

```sh
for card in ~/parcels/*.txt; do
  [ -f "$card" ] || continue
  …
done
```

This first line is the short way to handle "no file matches". You will see it in many scripts.

`break` and `continue` work in every kind of loop, also with `while` and `until`. In a loop inside a
loop they mean the inner one; `break 2` leaves both. `exit` is stronger than both: it ends the whole
script, with everything below the loop.
