---
id: only-some-lines
title: Only some lines
module: regex-sed-awk
concept: "Telling sed which lines you mean"
introduces: [sed addresses]
reuses: ["sed s", "^ $", ">", quoting]
check: state
other_ways:
  other-tools: 'The tools you had before can do it as well. For the agenda, you have to work out that lines 4 to 9 are the last 6 of the first 9.'
---

## Story

After every staff meeting, Gwen sends the minutes to everybody who works with the shop: the courier, the
cleaning company, the accountant. The lines that begin with `INTERNAL` aren't meant for them. In October
she overlooked one, and the courier could read that the shop was looking for a new courier.

## Goal

Make two files from `~/minutes.txt`:

- `~/public.txt`: the minutes **without** the lines that begin with `INTERNAL`. All other lines stay,
  also the empty ones and those that mention the word further on.
- `~/agenda.txt`: only the agenda, for the notice board. These are the **lines 4 to 9** of
  `~/minutes.txt`.

Leave `~/minutes.txt` as it is.

`grep` could do the first, and `head` with `tail` the second, after some calculating. Here, try to do both
with a tool you have only used for replacing so far.

## Hint 1

`sed` goes through a file line by line, and it can do more with a line than replace something in it. You
only have to say two things: which lines you mean, and what should happen to them.

## Hint 2

In `sed`, the lines come first and a letter for the command follows. `/TEXT/` means the lines that fit a
pattern, `2,5` means the lines 2 to 5. `d` deletes a line from the output, `p` prints it.

`sed` prints every line anyway. When you use `p`, switch that off with the option `-n`.

## Hint 3

The first file is made with `sed '/^INTERNAL/d' ~/minutes.txt > ~/public.txt`.

For the second, the instruction is `'4,9p'`, with `-n` in front of it: `sed -n …`

## Explanation

`sed` is a small language of its own. For every line of its input, it does the same three things:

1. read the line
2. run your instructions on it
3. print it, unless `-n` says otherwise

An instruction is a **command**, a single letter. In front of it may stand an **address**, which says for
which lines the command is meant. Without an address, it's for all of them. That's why `s/…/…/` has worked
on every line so far.

| Address | Lines |
|---|---|
| `7` | line 7 |
| `4,9` | lines 4 to 9 |
| `$` | the last line |
| `/^INTERNAL/` | every line that fits the pattern |
| `/^4\./,/^5\./` | from a line that fits the first pattern to the next that fits the second |
| `/^INTERNAL/!` | every line that does **not** fit |

Any address goes with any command:

| Instruction | What it does |
|---|---|
| `sed '/^INTERNAL/d'` | delete these lines from the output |
| `sed -n '4,9p'` | print nothing but these lines |
| `sed '1d;$d'` | two instructions, with `;` between them: delete the first and the last line |
| `sed '2s/Thursday/Friday/'` | replace only on line 2 |

The whole program is in single quotes, because it isn't meant for Bash. Bash would try to replace the
`$` and take `;` for the end of the command.

Three usual mistakes:

- **`p` without `-n`** prints the chosen lines twice and all the others once.
- **`/INTERNAL/d` without the `^`** also deletes lines that only mention the word. When you delete, look at
  what goes: `sed -n '/INTERNAL/p'` shows exactly the lines that `d` would remove.
- **`-n` together with `-i`**: only what you print ends up in the file. The rest of it is gone.

To just delete lines, `grep -v '^INTERNAL'` is as good. `sed` pays off when you point at lines by their
number, or from here to there, or when you want to delete some and change others in one go.
