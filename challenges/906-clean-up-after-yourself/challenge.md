---
id: clean-up-after-yourself
title: Clean up after yourself
module: robust-scripts
concept: "trap … EXIT: do this when the script ends, however it ends"
introduces: ["trap"]
reuses: ["mktemp", "set -e", "set -u", "pipefail", rm, "$?", "tail -n +", "sort -u"]
check: state
edit: [import.sh]
---

## Story

The disk of the shop's computer was full. When Farid looked into `/tmp`, he found 4,000 folders with
names like `tmp.Xq3hT9vLwa`. They come from `~/import.sh`, which adds a supplier's price list to
the catalogue. It does delete its scratch folder, on the last line but one. It just doesn't always get
that far.

## Goal

Look at the script first. `mktemp -d` is new: it works like `mktemp`, but creates an empty folder, handy
for a script that needs several scratch files.

Then change `~/import.sh` so that its scratch folder is gone after **every** run:

- after a good import, such as `./import.sh lists/lund.txt`
- after a failure, such as `./import.sh lists/rossi.txt`, where a price is missing, or with a list that
  doesn't exist. The script still stops at the same place with the same message and exit status, and
  leaves `~/catalogue.txt` as it was.
- if someone stops it with Ctrl+C, or a shutdown does. (It is too quick for you to try this by hand. The
  check does it.)

Look into `/tmp` with `ls /tmp` before and after each try. You can remove the three folders from earlier
runs with `rm -r /tmp/tmp.*`, but you don't have to. Leave `~/check-prices` alone.

## Hint 1

`set -e` can end this script on any line, so there is no place where you could put the `rm` to be sure
that it runs. You need a way to tell Bash in advance: "when this script ends, do that". Give the order
as soon as the folder exists.

## Hint 2

`trap 'COMMANDS' EXIT` does that. Bash remembers the commands and runs them when the script ends, for
whatever reason. The single quotes keep the commands together until then.

## Hint 3

Directly below the line with `mktemp`:

```sh
trap 'rm -rf "$work"' EXIT
```

The line `rm -r "$work"` near the end isn't needed any more. Then import both lists and look into `/tmp`
after each.

## Explanation

**`trap 'COMMANDS' EXIT`** gives Bash an order for later: run this when the script ends. It counts for
every way out:

| The script ends because … | Last line runs | Trap runs |
|---|---|---|
| it has reached its end | yes | yes |
| `set -e` or `set -u` stopped it | no | yes |
| it came to an `exit` | no | yes |
| someone pressed Ctrl+C, or the machine is shutting down | no | yes |
| it was killed by force (`kill -9`), or the power failed | no | no |

That Ctrl+C counts, too, is a kindness of Bash. In a script for another shell (`#!/bin/sh`), the trap may
not run then.

The exit status stays what it was. Farid's script still ends with 4 when `check-prices` does. Two things
can spoil that: an `exit` inside the trap, and, with `set -e`, a command in the trap that fails. This is
why the trap says `rm -rf` and not `rm -r`: with `-f`, `rm` doesn't mind if there is nothing to delete.

Where to put it:

- **Directly after the thing it cleans up is made.** Until Bash has read the `trap` line, there is no
  order. On the last line it would be as useless as the `rm` was.
- **Not before.** If the script ends in between, `$work` isn't set yet, and with `set -u` the trap fails
  itself.

Use single quotes, so that `$work` is filled in when the trap runs. With double quotes that happens at
once, which works here too, but not if the variable changes later.

There is one trap for `EXIT` per script. A second `trap … EXIT` replaces the first. If you have several
things to do at the end, put them in a function and name that: `trap clean_up EXIT`.

These few lines are a good beginning for almost any script:

```sh
#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
```
