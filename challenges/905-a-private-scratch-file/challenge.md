---
id: a-private-scratch-file
title: A private scratch file
module: robust-scripts
concept: "mktemp: a temporary file nobody else uses"
introduces: ["mktemp"]
reuses: ["$( )", variables, quoted variables, rm, "|", sort, cut, "|| exit"]
check: state
edit: [slip.sh]
---

## Story

`~/slip.sh` prints the packing slip for an order. It collects the products in a scratch file,
`/tmp/slip.txt`, gives that to the printer and deletes it. For years there was one packing table.
Since Monday there are two, and now and then a parcel leaves the house with somebody else's products
on the slip.

## Goal

Run `./both-tables.sh`. It does what the two tables did at 9:14 on Tuesday: it prints the slips of the
orders 1041 and 1042 at the same moment and shows them to you. Compare them with `~/orders.txt`.

Then change `~/slip.sh`:

- Two slips can be printed at the same time, and each has the right products. That must hold even if
  both tables print the **same** order.
- When a run is over, its scratch file is gone.

Leave `~/print-slip` and `~/orders.txt` alone.

## Hint 1

`/tmp` is the folder for temporary files, and everybody on the machine shares it. Follow both runs line
by line: what happens to `/tmp/slip.txt` if the second one starts while the first is waiting for the
printer? Each run needs a file with a name that no other run has.

## Hint 2

`mktemp` creates a new, empty file in `/tmp`, with a random name that nobody uses, and prints that name.
Keep the name in a variable, since you need it three times.

## Hint 3

Above the line with `grep`:

```sh
scratch=$(mktemp)
```

Then write `"$scratch"` in all three places where `/tmp/slip.txt` is now, and run `./both-tables.sh`
again.

## Explanation

The script was right for one user at a time. With two, this happened:

| Table 1 (order 1041) | Table 2 (order 1042) |
|---|---|
| writes its products to `/tmp/slip.txt` | |
| waits for the printer | replaces `/tmp/slip.txt` with its own |
| prints `/tmp/slip.txt`: the wrong products | |
| deletes the file | finds it gone: an empty slip, or at least `rm: cannot remove …` |

Which table gets the wrong slip is a matter of chance. If both write at exactly the same time, the file
can even hold a mixture: a line `e` at the end of a slip is what was left of a longer list. A mistake
like this only shows when the timing is unlucky. Nobody finds it by trying the script once.

**`mktemp`** creates an empty file and prints its name, such as `/tmp/tmp.kQ3vX9aPzL`. It keeps trying
until it has a name that isn't taken, so two runs can never get the same file. Only you may read and
write it, which is good for data that others shouldn't see.

```sh
scratch=$(mktemp) || exit 1
```

With `|| exit 1`, the script stops if no file could be made, for example because the disk is full.

Call `mktemp` **once** and keep the name. Every `$(mktemp)` makes another file, so writing to one and
reading from the next gives you nothing.

A name of your own with the order number in it, like `/tmp/slip-1041.txt`, is not enough: two people
can print the same order. On a machine with many users, a name that can be guessed is a risk, too.
Someone else could put a file or a link there before you do.

`mktemp` makes the file, but nobody deletes it for you. Here the last line does. What if the script
never gets that far? That is the next challenge.
