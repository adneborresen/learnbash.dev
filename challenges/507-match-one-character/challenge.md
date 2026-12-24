---
id: match-one-character
title: Match one character
module: your-shell
concept: "Matching a single character with ? and [ ]"
introduces: ["? [ ]"]
reuses: ["*", mv, ls, cd]
check: state
---

## Story

It is stocktaking day. The warehouse has 14 aisles and 8 racks, and there is a counting list for
each in `~/lists`. Two aisles are being rebuilt and have no list. Kofi counts the low aisles, Mei
counts three of the racks, and Lucía does everything else.

## Goal

Move the lists into the folders that are already in `~/lists`:

- into `kofi`: the lists of the aisles with a **one-digit** number (`aisle-1.txt`, `aisle-2.txt` and
  so on)
- into `mei`: the lists of the racks **B, D and E**

All other files stay where they are, directly in `~/lists`.

## Hint 1

`aisle-*.txt` also matches `aisle-10.txt`, because `*` stands for any amount of text. You need
something that stands for exactly one character. For the racks you need to say which characters are
allowed.

## Hint 2

In a file name pattern, `?` matches exactly one character, whatever it is. Square brackets match one
character out of those you list: `[xyz]` is an x or a y or a z. Look at what a pattern matches with
`ls` before you move anything.

## Hint 3

```sh
cd ~/lists
ls aisle-?.txt
mv aisle-?.txt kofi
```

The racks work the same way, with the letters between square brackets: `rack-[…].txt`.

## Explanation

Three wildcards cover almost everything you need for file names:

| Pattern | Stands for | Here it matches |
|---|---|---|
| `*` | any text, also none | `aisle-*.txt`: every aisle, and `aisle-map.txt` |
| `?` | exactly one character | `aisle-?.txt`: only the one-digit aisles |
| `??` | exactly two characters | `aisle-??.txt`: aisles 10 to 14 |
| `[BDE]` | one of these characters | `rack-[BDE].txt`: racks B, D and E |
| `[1-5]` | one character from this range | `aisle-[1-5].txt`: aisles 1, 2, 3 and 5 |
| `[!A]` | one character, but not this one | `rack-[!A].txt`: every rack but A |

However much you write between the square brackets, they match **one** character. `[10-12]` doesn't
mean 10, 11 or 12. It means a `1`, or something from `0` to `1`, or a `2`.

Aisle 4 shows how patterns differ from braces. `aisle-{1..9}.txt` writes out nine names, whether the
files exist or not, and `mv` complains about the missing ones. `aisle-?.txt` only gives you files
that are really there.

Trying a pattern with `ls` first costs two seconds. After `mv` or `rm` with too wide a pattern,
sorting it out takes much longer.

Ranges of digits, such as `[0-9]`, are safe everywhere. Ranges of letters like `[a-e]` work too, but
in versions before Bash 5 they could also match capitals, depending on the language settings.
Listing the letters, as in `[BDE]`, always means the same.
