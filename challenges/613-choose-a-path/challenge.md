---
id: choose-a-path
title: Choose a path
module: first-scripts
concept: "One word, several possibilities: case"
introduces: [case]
reuses: ["$1", exit, ">&2", ">", "*", cat]
check: state
edit: [shop.sh]
---

## Story

`~/shop.sh open` opens the online shop and `~/shop.sh closed` closes it. The script writes the word
into `~/website/state.txt`, where the website reads it. On Friday evening Linh typed `clsoe`. The
script wrote that down too, the website didn't know the word, and customers saw an empty page all
weekend.

## Goal

Change `~/shop.sh` so that it only does what it knows:

| Command | `~/website/state.txt` | Output |
|---|---|---|
| `./shop.sh open` | becomes `open` | `The shop is open.` |
| `./shop.sh close` or `./shop.sh closed` | becomes `closed` | `The shop is closed.` |
| `./shop.sh state` | stays as it is | the word in the file |
| `./shop.sh clsoe`, or any other word, or none | stays as it is | `Unknown command: clsoe` on the error output, and exit status 1 |

The words must match completely: `opened` is unknown.

## Hint 1

You could write this with `if`, three times `elif` and `else`, each comparing the same `$1` with
another word. Bash has a shorter form for "one word, several possibilities".

## Hint 2

`case` compares a word with one pattern after another and runs the commands of the first that fits.
A `|` between two patterns means "or". The pattern `*` fits everything, so at the end it catches all
the rest:

```sh
case WORD in
  yes | y) commands ;;
  *) commands ;;
esac
```

## Hint 3

The beginning and the end:

```sh
case $1 in
  open)
    echo open > ~/website/state.txt
    echo "The shop is open."
    ;;
  …
  *)
    echo "Unknown command: $1" >&2
    exit 1
    ;;
esac
```

In between go a branch for `close | closed` and one for `state`, which only needs `cat`. Don't
forget the `;;` after each.

## Explanation

**`case`** takes one word and looks for the first pattern that fits. It runs the commands up to
**`;;`** and then goes on after **`esac`** (`case` backwards). The other branches aren't tried.

```sh
case $1 in
  open)           … ;;   # exactly "open"
  close | closed) … ;;   # one of the two
  *)              … ;;   # everything else
esac
```

The patterns are the ones you know from file names: `*` is any text, `?` one character and `[Yy]` one
of the two. So `*.jpg)` would fit every name that ends in `.jpg`, and `open*)` would also accept
`opened`. Upper and lower case are different, as everywhere in Bash.

The order counts because the first fit wins. **`*)`** has to be the last branch. If it comes first,
no other branch is ever reached.

Without a `*)` branch, `case` does nothing for a word it doesn't know. It reports no error and the
exit status is 0, so a typing mistake looks like success. That's why almost every `case` on user
input ends with `*)`, a message and `exit 1`.

If you forget a `;;`, Bash reports ``syntax error near unexpected token `)'``. The error is above the
line it names: Bash only notices when the next pattern begins.

When to use which: `case` for one word with several known values, `if` for everything else, such as
files, numbers or the success of a command.
