---
id: watch-and-keep
title: "Watch and keep"
module: streams
concept: "tee shows the output and saves it at the same time"
introduces: [tee]
reuses: ["|", ">>", ">", "./", cat]
check: state
---

## Story

Every evening Kwame runs `~/stocktake.sh`, which asks the scanner of each shelf how many items it
sees. He wants to watch the numbers arrive, because now and then a scanner hangs and he has to walk
over.

The office needs the same numbers in `~/stocktake.log`, where the earlier evenings already are. So
far Kwame copies them by hand.

## Goal

Run `~/stocktake.sh` so that you see each line when it arrives **and** the same lines are added at
the end of `~/stocktake.log`. The entries of 14 and 15 October must stay as they are.

Look at the log first, and run `./stocktake.sh` once to see how it behaves. It takes a few seconds.

## Hint 1

`./stocktake.sh >> ~/stocktake.log` would save everything, but you would look at an empty screen the
whole time. You need something in between that passes the lines on to both places.

## Hint 2

`tee` reads its input, prints it on the screen, and writes a copy into the file you name. It goes
behind a pipe. By default it replaces the file. Its option `-a` (append) adds to the end instead.

## Hint 3

Run `./stocktake.sh | tee -a ~/stocktake.log`. The numbers appear one by one. Afterwards
`cat ~/stocktake.log` shows three evenings.

## Explanation

**`tee`** is named after the T-shaped piece that splits a water pipe in two. It copies its input to
the screen and to a file:

| You type | Screen | File |
|---|---|---|
| `./stocktake.sh > file` | nothing | replaced |
| `./stocktake.sh \| tee file` | everything | replaced |
| `./stocktake.sh \| tee -a file` | everything | added at the end |

The usual mistake is to forget **`-a`**. Like `>`, plain `tee` empties the file first, and the
earlier evenings are gone.

`tee` doesn't have to be the last command. What it prints can go on through the next pipe. This saves
the full list and shows you only the total:

```sh
./stocktake.sh | tee stock.txt | grep total
```

A pipe carries only the normal output, so error messages would be on the screen but not in the file.
To keep both, join the streams first: `./stocktake.sh 2>&1 | tee -a stocktake.log`.

If a program shows its lines one by one on the screen but in large blocks through `| tee`, nothing is
broken. Many programs collect their output when it goes into a pipe, because that is faster.
