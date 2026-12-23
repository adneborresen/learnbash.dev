---
id: spot-the-typo
title: Spot the typo
module: robust-scripts
concept: "bash -n: find syntax errors without running anything"
introduces: ["bash -n"]
reuses: [if, "(( ))", for, quoting, echo, "bash -x"]
check: state
edit: [close-day.sh]
---

## Story

`~/close-day.sh` moves the day's orders to the archive every evening. This afternoon Babak made it
friendlier and typed a little too fast. Yesterday's script is gone. The first thing this one does is
collect all orders in the archive and delete the originals, so nobody dares to find out how far it gets.

## Goal

Babak left three mistakes in `~/close-day.sh`: each time, something is missing that Bash needs in order
to understand the script. Find and repair them **without running the script**, so that the orders in
`~/today` are still there when it works:

- Bash can read the script from the first line to the last.
- It does what Babak had in mind. With the orders of today it would print:

```
A good day: 6 orders.
Archived: web
Archived: phone
Archived: shop
The day is closed. Good night!
```

When Bash has nothing left to complain about, you can run it.

## Hint 1

Bash runs a script line by line. With a mistake in the middle, everything above it has already happened
when Bash finds it. But Bash can also only read a script: it reports what it doesn't understand and runs
nothing. As with the last challenge, that is an option of `bash`.

## Hint 2

`bash -n ./close-day.sh` reads the script and stops at the first thing it can't understand. The message names
a line. The mistake is on that line **or somewhere above it**: Bash only notices that something is
missing when something else turns up. Repair one, then run `bash -n` again for the next.

## Hint 3

- Line 7: `if (( orders > 5 ))` lacks its `; then`.
- Line 17: the text has no closing `"`.
- The loop from line 13 lacks its `done`. It belongs below `echo "Archived: $desk"`, on line 16.

At the end, `bash -n ./close-day.sh` prints nothing. That means there is nothing to complain about.

## Explanation

**`bash -n SCRIPT`** reads a script completely and runs none of it. If it prints nothing, Bash understands
every line. These are the three messages you met, and what they mean:

| Message | Usually missing |
|---|---|
| ``line 9: syntax error near unexpected token `else'`` | the word that should come before it, here `then` |
| ``line 17: unexpected EOF while looking for matching `"'`` | a closing `"` (or `'`, or `)`) |
| `line 18: syntax error: unexpected end of file` | a `done`, `fi`, `esac` or `}` |

"EOF" is short for "end of file". The line in the message is where Bash gave up, not always where the
mistake is. In the last case that is even below the last line, because until then a `done` could still have
come. So read upwards from there, and check that each `if` has its `then` and `fi`, and each `for` its `do`
and `done`. Indented lines make that easy to see.
(Bash 5.3 also names the command that is still open and the line where it began.)
<!-- TODO-REVIEW: described like this in an article about Bash 5.3 (Linux Magazine 305), but not tried: the machine has 5.2. -->

An editor with colours helps with quotes: if half of the script suddenly has the colour of text, a `"`
is missing where it begins.

Why not simply run it? Because Bash doesn't read ahead. The two lines that moved the orders would have
worked, and only then would the script have stopped. Do a `bash -n` after each bigger change to a script
that matters.

`bash -n` only checks the grammar. A misspelt command such as `ehco`, a wrong variable name or a wrong
number is perfectly good grammar. That is what `set -u`, `bash -x` and trying it out are for.
