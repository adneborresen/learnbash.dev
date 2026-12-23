---
id: how-do-i-use-this
title: How do I use this?
module: robust-scripts
concept: "Checking the arguments, and a usage message"
introduces: ["usage message"]
reuses: ["$#", "$1", "(( ))", if, exit, ">&2", "set -u", quoting]
check: state
edit: [refund.sh]
---

## Story

The bank sent the list of refunds back. One line was empty: Lucía had started `~/refund.sh` just to see
what it does. Another gave `too` as the reason. Whoever typed that wanted to say `too small`, but
without quotes. The script had written down both without a murmur.

## Goal

Change `~/refund.sh` so that it only works with exactly three arguments, and otherwise explains
itself:

- `./refund.sh 1041 12.50 "broken handle"`: three arguments. A line is added to `~/refunds.txt` and the
  script prints `Refund noted: …`, both as before.
- **Fewer or more than three**, such as `./refund.sh` or `./refund.sh 1041 12.50 broken handle`: nothing
  is added. The script prints this line on the error output and ends with exit status **2**:

```
Usage: ./refund.sh ORDER AMOUNT REASON
```

Nothing may appear on the normal output then. You can leave the two bad lines in `~/refunds.txt`.

## Hint 1

The script should count before it does anything else. You know a variable that holds the number of
arguments. If that isn't what it should be, print the line and stop.

## Hint 2

`$#` is the number of arguments, and `(( … ))` compares numbers. Two arguments are as wrong as four, so
ask whether the number is different from 3: `!=`. The message goes to the error output with `>&2`, and
`exit 2` ends the script.

## Hint 3

At the top, before the first `echo`:

```sh
if (( $# != 3 )); then
  echo "Usage: $0 ORDER AMOUNT REASON" >&2
  exit 2
fi
```

`$0` is the name that the script was started with, here `./refund.sh`.

## Explanation

A script that is called the wrong way should say how it is called the right way. The custom is a
**usage message**: the word `Usage:`, the name of the command, and a word in capitals for each argument.
You have seen many of them, for example at the top of `cp --help`:

```
Usage: cp [OPTION]... [-T] SOURCE DEST
```

Square brackets mark what may be left out, and three dots what may be repeated.

Three more customs belong to it:

| | Why |
|---|---|
| Check **first**, before the script changes anything | A half-finished job is worse than none |
| Print it on the **error output** | It must not end up in a file or a pipe that expects results |
| End with status **2** | 1 means "it didn't work", 2 means "you called me the wrong way". `grep` and `ls` do the same |

Compare the number with `!=`, not with `<`. "At least three" would let `broken handle` without quotes
through: four arguments, the reason is `broken`, and `handle` is lost.

`[ -z "$1" ]` answers a different question. It only looks at the first argument, and can't tell one that
is missing from one that is there but empty. `set -u` does stop at a missing `$1`, but all it says is
`$1: unbound variable`. That helps the person who wrote the script, not the one who is using it.

`$0` keeps the message right if someone renames the script. Use `"${0##*/}"` for the name without its
folder.
