---
id: everything-in-one-log
title: "Everything in one log"
module: streams
concept: "Sending errors to the same place as the results"
introduces: ["2>&1"]
reuses: [">", "2>", "./", cat, "~"]
check: state
---

## Story

Before the shop opens, `~/new-products.sh` lists the new products in every supplier's price list.
Last week two suppliers were missing from the list. Farida wants to know which ones.

The error messages don't say. All suppliers call their file `prices.txt`, so an error only makes
sense together with the supplier's name in the line above it.

## Goal

Run `~/new-products.sh` and save **everything** it prints in `~/new-products.log`: results and error
messages together, in the same order as on the screen. Leave the script as it is.

Look at the plain `./new-products.sh` first, and compare the log with it at the end.

## Hint 1

`>` alone saves only the results, and a separate file for the errors loses their place. You need
both streams to flow into one file.

## Hint 2

First send the normal output to the file with `>`. Then tell Bash to send stream 2 to the same place
as stream 1. That is written `2>&1`. The `&` says that `1` is a stream and not a file name.

## Hint 3

Run `./new-products.sh > ~/new-products.log 2>&1`, with `2>&1` at the very end. Nothing should appear
on the screen. Then read the log with `cat ~/new-products.log`.

## Explanation

**`2>&1`** means "send stream 2 to wherever stream 1 goes right now". The last two words are the
important ones, because Bash works through redirections from left to right:

| You type | What Bash does | Result |
|---|---|---|
| `> file 2>&1` | 1 goes to the file; then 2 goes where 1 goes: the file | both in the file |
| `2>&1 > file` | 2 goes where 1 goes: the screen; then 1 goes to the file | errors on the screen |

The second one is the usual mistake. The connection isn't permanent: stream 2 gets a copy of where 1
pointed at that moment, and doesn't follow when 1 moves later.

The `&` matters too. Without it, `2>1` writes the errors into a new file named `1`.

Another tempting idea is to name the file twice:

```sh
./new-products.sh > new-products.log 2> new-products.log
```

Now the file is open twice, and each stream writes from its own position at the start. They overwrite
each other. Here is the beginning of the result, with the first three suppliers gone or cut in half:

```
grep: prices.txt: No such file or directory
grep: prices.txt: Permission denied
er Dubois
```

With `2>&1` the file is opened once and both streams share it, so every line lands after the one
before. To add to an existing log instead of replacing it, write `>> file 2>&1`.

Bash also has a shorter form, `&> file`, which means the same as `> file 2>&1`. It is handy when you
type. In scripts and in the settings of night jobs you will mostly see `2>&1`, because simpler shells
such as `sh` don't know `&>`.
