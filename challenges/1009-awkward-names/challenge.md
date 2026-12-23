---
id: awkward-names
title: Awkward names
module: many-files
concept: "Handing over names with spaces safely"
introduces: ["xargs -0"]
reuses: [xargs, find, cat, "|", "sort -u", ">"]
check: state
---

## Story

At markets and fairs, the shop puts out a sheet where visitors can sign up for the newsletter. In the
evening somebody types it in and saves it in `~/sign-ups`, under a name such as `Leeds market.txt` or
`Farmers' market.txt`. Now Bilal needs all the addresses in one list. Some people have signed up at
three fairs, and they should get one newsletter, not three.

## Goal

Make `~/addresses.txt` with every address from **all 11** `.txt` files in `~/sign-ups` and the folders in
it. One address per line, each only once. The order doesn't matter.

With what you know, this should do it. Run it and look closely at what comes out:

```sh
find ~/sign-ups -name '*.txt' | xargs cat | sort -u
```

There are a lot of error messages, and even two lines that aren't addresses. The sheets themselves are
fine, so leave their names and contents as they are.

## Hint 1

Read the errors: `cat` was asked for a file called `shop.txt`, but the sheet is called `museum shop.txt`.
`xargs` takes every space for the end of a name, and it stumbles over the apostrophe in `Farmers'`. The
names need something else between them, something that never occurs in a name.

## Hint 2

There is one character that can't be in a file name: the null byte. `find` writes it after each name if
you end the command with `-print0`. `xargs -0` splits its input only there, and takes everything else
literally. The two belong together: use both or neither.

## Hint 3

```sh
find ~/sign-ups -name '*.txt' -print0 | xargs -0 cat | sort -u
```

If only addresses come out, 31 of them, send the result to `~/addresses.txt`.

## Explanation

By default, `xargs` splits its input at spaces, tabs and line ends, and quotes and backslashes have a
special meaning. For names of files, that goes wrong in two ways:

| Name | What `xargs` makes of it |
|---|---|
| `museum shop.txt` | two names, `museum` and `shop.txt` |
| `Farmers' market.txt` | `unmatched single quote`, and it stops |

**`-print0`** and **`-0`** (a zero, not the letter O) agree on another separator: the **null byte**. A
file name may contain almost anything, even a line break. Only two characters are forbidden, the `/` and
the null byte. So nothing in a name can be mistaken for its end.

The error messages were the harmless part. Did you see the line `Stall 14, Leeds market`? It isn't in
any sheet. `Leeds market.txt` was split into two names, and your home folder happens to contain a file
called `market.txt`. `cat` opened it, without any error. Now imagine `rm` in place of `cat`.

For this task, `find ~/sign-ups -name '*.txt' -exec cat {} + | sort -u` works just as well, since
`-exec` never splits names either. You need `xargs -0` when the names come from somewhere else than
`find`, or when something happens to them on the way. Other commands know the null byte too:

| Command | Option for null bytes |
|---|---|
| `grep -rl` | `-Z`: `grep -rlZ TEXT ~/sign-ups \| xargs -0 …` |
| `sort`, `head`, `tail`, `uniq` | `-z`: read and write names separated that way |

If you use only one of the pair, you see it at once. `xargs -0` without `-print0` takes the whole list
for one enormous name. `-print0` without `-0` gives a warning about a `NUL character` in the input.
