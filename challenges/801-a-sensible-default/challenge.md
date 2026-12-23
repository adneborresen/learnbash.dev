---
id: a-sensible-default
title: A sensible default
module: data-in-bash
concept: "A value to use when none is given"
introduces: ["${ :-}"]
reuses: ["$1", variables, quoted variables, "[[ ]]"]
check: state
edit: [label.sh]
---

## Story

Ingrid prints address labels with `~/label.sh`. She types the order number, how many copies she
wants, and which printer to use. Nearly always it is one copy, on the printer at the packing table.
When she leaves those two words out, the script says `Order 1187: copies , printer` and she gets no
label.

## Goal

Change `~/label.sh` so that the number of copies and the printer can be left out:

| Command | Prints |
|---|---|
| `./label.sh 1187 3 cellar` | `Order 1187: copies 3, printer cellar` |
| `./label.sh 1187 3` | `Order 1187: copies 3, printer packing-table` |
| `./label.sh 1187` | `Order 1187: copies 1, printer packing-table` |
| `./label.sh 1187 "" cellar` | `Order 1187: copies 1, printer cellar` |

As the last line shows, an empty word counts as left out. That way, Ingrid can choose a printer
without having to think about copies.

## Hint 1

An argument that isn't given is simply empty. You could test both with `[[ -z … ]]`, one `if` for
each. Bash can also say "this value, or else that one" in the place where the value is used.

## Hint 2

You know `$name` and `${name}`. Inside the braces you can add what to do when there is no value:
`${name:-text}` is the value of `name`, or `text` if `name` is empty or was never set. It works for
`$1`, `$2` and `$3` too.

## Hint 3

Change the two lines in the middle of the script. The first becomes:

```sh
copies=${2:-1}
```

The one for the printer works the same way, with `3` and `packing-table`. Then try all four commands
from the goal.

## Explanation

**`${name:-text}`** gives you the value of a variable, or the text after `:-` if there is no value.
That text is called a **default**.

```sh
copies=${2:-1}
printer=${3:-packing-table}
```

| Call | `${2:-1}` |
|---|---|
| `./label.sh 1187 3` | `3` |
| `./label.sh 1187` | `1` |
| `./label.sh 1187 ""` | `1` |

The form without the colon, `${2-1}`, uses the default only if the argument is missing altogether. An
empty one stays empty. The colon is nearly always what you want.

`$2` itself doesn't change. Further down in the script, `$2` is still empty, so save the result in a
variable, as above, and use that from then on.

The default can be anything that makes a value, such as another variable or a command:

```sh
folder=${1:-$HOME}
printer=${3:-$(cat ~/usual-printer.txt)}
```

It is also a good way to read a setting from outside. With `printer=${PRINTER:-packing-table}`, a
branch can `export` its own `PRINTER`, and everybody else needs to do nothing.

Watch the small signs:

- `${2:1}`, without the `-`, means something else: the value of `$2` without its first character. There
  is no error message, only a strange result.
- `$2:-1`, without the braces, is the value of `$2` followed by the text `:-1`.
- `${2 :-1}`, with a space, gives `bad substitution`.

Choose defaults that do no harm. "One copy" is a good one. For a script that deletes things, it is
better to stop and ask than to guess a folder.
