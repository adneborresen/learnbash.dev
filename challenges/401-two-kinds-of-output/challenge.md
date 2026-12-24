---
id: two-kinds-of-output
title: "Two kinds of output"
module: streams
concept: "Error messages travel on their own stream"
introduces: ["2>"]
reuses: [">", "./", cat, "~"]
check: state
---

## Story

Every night `~/nightly.sh` counts yesterday's orders, one file per country. It prints the counts,
and an error message for every file it can't read. On the screen the two are mixed.

Nia in accounting wants only the counts. Marek, who looks after the files, wants only the error
messages.

## Goal

Run the script so that what it prints ends up in two files:

- `~/totals.txt`: its normal output, and nothing else
- `~/problems.txt`: its error messages, and nothing else

Start with a plain `./nightly.sh` to see everything together. Then save the output with `>`, as you
have done before, and watch what still appears on the screen. Leave the script itself as it is.

## Hint 1

After `./nightly.sh > ~/totals.txt` some lines still reach the screen, although the output should go
into the file. So those lines must leave the script by another way than the counts.

## Hint 2

A program has two outputs: number 1 for results and number 2 for error messages. `>` redirects
number 1. To redirect number 2, write its number directly before the arrow: `2>`. One command can
have both redirections.

## Hint 3

Run `./nightly.sh > ~/totals.txt 2> ~/problems.txt`, without a space between `2` and `>`. The screen
stays empty this time. Look at both files with `cat`.

## Explanation

A program starts with three connections to the outside, called **streams**. Each has a number:

| Number | Name | Used for | Usually connected to |
|---|---|---|---|
| 0 | standard input | what the program reads | your keyboard |
| 1 | standard output | results | your screen |
| 2 | standard error | error messages | your screen |

Outputs 1 and 2 both end on the screen, so they look like one. They only separate when you redirect
them:

```sh
./nightly.sh > ~/totals.txt 2> ~/problems.txt
```

`>` is short for `1>`: only the results. **`2>`** redirects only the error messages. The order of
these two doesn't matter, because each goes to its own file. `2>>` adds to the end of a file, just
like `>>`.

It is the program that decides which stream a line uses, not the words in the line. The count for
`payment-errors.txt` has "errors" in it, but it is an ordinary result. Searching the output for a
word would have sorted it wrongly.

Two usual mistakes:

- **A space:** in `./nightly.sh 2 > problems.txt` the `2` is an ordinary word that the script
  receives, and `>` redirects the results as always. The `2` must touch the arrow.
- **The same file twice:** `> all.txt 2> all.txt` damages the file, because the streams overwrite each
  other. A later challenge shows how to collect both in one file.

This is also why a saved result can look complete although something went wrong: the warning was on
the screen, not in the file.
