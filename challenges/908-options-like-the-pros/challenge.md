---
id: options-like-the-pros
title: Options like the pros
module: robust-scripts
concept: "getopts: options for your own script"
introduces: ["getopts"]
reuses: ["usage message", while, case, functions, "$( )", "$(( ))", "for (( ))", "${ ^^}", "$#", exit]
check: state
edit: [label.sh]
---

## Story

`~/label.sh` prints labels for the shelves: first the text, then the number of copies, then `yes` or
`no` for capital letters. Nobody can remember that. Hyun-woo typed `./label.sh 3 Mugs yes`, got nothing
at all and wrote the labels by hand. `sort -n -r` is so much easier: each option has a name, and those
you don't need you leave out.

## Goal

Change `~/label.sh` so that it is used like this. Square brackets mark what may be left out:

```
./label.sh [-u] [-n COPIES] TEXT
```

| Command | Prints |
|---|---|
| `./label.sh "Fragile glass"` | `[ Fragile glass ]`, once |
| `./label.sh -u Mugs` | `[ MUGS ]` |
| `./label.sh -n 3 Mugs` | `[ Mugs ]`, three times |
| `./label.sh -n 2 -u Mugs`, `./label.sh -u -n 2 Mugs` and `./label.sh -un 2 Mugs` | `[ MUGS ]`, twice |
| `./label.sh -x Mugs`, `./label.sh -n`, `./label.sh` | nothing on the normal output |

In the last row, the option doesn't exist, the number is missing, or there is no text. Then the line
`Usage: ./label.sh [-u] [-n COPIES] TEXT` appears on the error output, and the exit status is 2.

The part of the script that makes and prints the labels is right and can stay.

## Hint 1

Give the copies and the capitals a value first, for people who use no options: 1 and `no`. Then go
through the options one after the other and change these values. Whatever is left is the text. Bash has
a command for the part in the middle.

## Hint 2

`getopts "un:" option` puts the next option into `option`: `u`, `n`, or `?` for one that isn't in the
list. The colon after `n` says that a value follows, which you then find in `$OPTARG`. When there are no
more options, `getopts` fails. That makes it the perfect condition for `while`, with a `case` inside.

## Hint 3

This replaces the first lines. Write a function `usage` above it that prints the usage line and exits
with 2:

```sh
copies=1
capitals=no
while getopts "un:" option; do
  case $option in
    u) capitals=yes ;;
    n) copies=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
```

The last line removes the options, so that `$1` is the text again and `$#` should be 1. Check that, then
continue with `text=$1`.

## Explanation

**`getopts`** reads the options of a script the way other commands do. For free, you get everything
people expect: any order, `-un 2` as well as `-u -n 2`, and `-n2` without a space.

```sh
while getopts "un:" option; do
```

| Part | Meaning |
|---|---|
| `"un:"` | the letters your script knows; a colon means "with a value" |
| `option` | the variable for the letter that was found |
| `$OPTARG` | the value, for a letter with a colon |
| `$OPTIND` | the number of the next argument to look at |

For a letter that isn't in the list, or a missing value, `getopts` prints a message and puts a `?` into
the variable. It doesn't stop the script. Without the line `*) usage ;;` an unknown option would be
ignored, and people would believe that it did something.

**`shift N`** throws away the first N arguments, and the others move up: after `shift 2`, the old `$3` is
`$1`. When the loop ends, `$OPTIND` is the number of the first argument that isn't an option, so
`shift $((OPTIND - 1))` removes exactly the options. If you forget it, the label says `[ -n ]`.

Typical slips:

- **The colon forgotten**: with `"un"`, `-n 3 Mugs` leaves `$OPTARG` empty and `3 Mugs` over. That is one
  word too many, so you only get the usage line.
- **No value to start with**: then `copies` is empty if nobody uses `-n`, and nothing is printed.
- **An option after the text**: `./label.sh Mugs -u` doesn't work. `getopts` stops at the first argument
  that isn't an option.

`getopts` doesn't look at the value. If somebody types `-n three`, that is for your script to notice.

What about a text that begins with a dash? `./label.sh -- "-20 °C"`: the two dashes say "no more options
from here on". `getopts` understands that by itself, and so do most other commands. The next challenge
is about it.

`getopts` only knows single letters. For long options such as `--copies 3`, people write a loop with
`case` and `shift`. `getopt`, without the s, is a different program.
