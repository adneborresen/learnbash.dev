---
id: folders-for-the-year
title: Folders for the year
kind: drill
level: Easy
topics: [files]
check: state
---

## Task

The bookkeeper keeps one folder per month. Prepare the ones for 2027, in `~/2027`:

- twelve folders for the months, `01` to `12`, always with two digits
- in each of them two folders, `invoices` and `receipts`

```
2027/01/invoices
2027/01/receipts
2027/02/invoices
...
```

All the new folders are empty, and there is nothing else in `~/2027`. This year's folder, `~/2026`,
shows what it looks like. Leave that one as it is.

## Hint 1

Twenty-four folders are a lot of typing. The shell can write out such a list for you: it turns one
word with braces into many words.

## Hint 2

`{01..12}` becomes `01 02 03` and so on up to `12`, and `{invoices,receipts}` becomes both words. Put
them into one path. `mkdir -p` also creates the folders on the way.

## Explanation

```sh
mkdir -p ~/2027/{01..12}/{invoices,receipts}
```

This is called **brace expansion**. Before `mkdir` starts, Bash replaces the word by all its
combinations: 12 months times 2 kinds, so `mkdir` gets 24 paths. Put `echo` in front to see
them without creating anything.

`-p` (parents) creates the missing folders above each path as well. Without it, `mkdir` says
`No such file or directory`, because `2027/01` doesn't exist yet.

Three details decide whether it works:

- **`{01..12}`, not `{1..12}`.** When a number is written with a leading zero, Bash gives all of them
  the same number of digits. Without it you get a folder called `1`, and `10` is listed before `2`.
- **No spaces inside the braces.** `{invoices, receipts}` is no longer one word, and you get folders
  with names like `{invoices,`.
- **No quotes around the braces.** In quotes they are ordinary characters.

A copy of last year is tempting, but `cp -r ~/2026 ~/2027` takes the old invoices along. A loop does
work, and is what you need when more should happen for each month:

```sh
for month in {01..12}; do mkdir -p ~/2027/"$month"/{invoices,receipts}; done
```
