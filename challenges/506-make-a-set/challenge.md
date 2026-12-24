---
id: make-a-set
title: Make a whole set
module: your-shell
concept: "Making many names from one with braces"
introduces: ["{ , }"]
reuses: [mkdir, cd, ls, echo]
check: state
---

## Story

The accountant, Mr Adeyemi, wants the paperwork for 2027 in one folder per month, with the invoices
and the receipts kept apart. That is 12 folders with 2 folders in each. He has asked for month
numbers with two digits, because otherwise `10` is listed before `2`.

## Goal

In `~/accounts/2027`, make:

- twelve folders, named `01`, `02`, `03` and so on up to `12`
- in every one of them, two folders: `invoices` and `receipts`

There is nothing else in `~/accounts/2027` at the end.

## Hint 1

You could type 36 names. But they follow a pattern: twelve numbers in a row, and the same two words
in each. Bash can write such a list of names for you.

## Hint 2

Braces make several words out of one. `{invoices,receipts}` stands for both words, and `{01..12}`
for all the numbers from 01 to 12. Try it with `echo {01..12}`: it only prints what Bash makes of
it.

## Hint 3

Inside `~/accounts/2027`, make the months first and then what goes into them:

```sh
mkdir {01..12}
mkdir {01..12}/{invoices,receipts}
```

`rmdir NAME` removes an empty folder that came out wrong. If there is a lot to undo, press Reset.

## Explanation

Braces are a short way to write a list of words. Bash replaces them with the full list before the
command runs (*brace expansion*):

| You type | The command gets |
|---|---|
| `{invoices,receipts}` | `invoices receipts` |
| `{01..12}` | `01 02 03 04 05 06 07 08 09 10 11 12` |
| `{a..e}` | `a b c d e` |
| `week-{1..3}.txt` | `week-1.txt week-2.txt week-3.txt` |
| `{01..02}/{in,out}` | `01/in 01/out 02/in 02/out` |

The last row shows what happens with two pairs: you get every combination. That's how one short line
made 24 folders. The months had to be there first, because `mkdir` doesn't create the folder
*around* a new one by itself. (With the option `-p` it does.)

Braces are not wildcards. `*` looks for names that **exist**; braces just write out words, whether
there is such a file or not. So they work for making new things.

What goes wrong most often:

- **A space inside the braces.** `{invoices, receipts}` is no list for Bash. You get two folders,
  called `{invoices,` and `receipts}`.
- **Quotes around them.** `mkdir "{01..12}"` makes a single folder with exactly that name.
- **A missing zero.** `{1..12}` gives `1`, `2`, `3`. The leading zero in `{01..12}` asks for equal
  width. (The old Bash 3.2 on a Mac ignores it.)

A handy use for every day: `cp prices.txt{,.old}` becomes `cp prices.txt prices.txt.old`. The first
word in those braces is empty.
