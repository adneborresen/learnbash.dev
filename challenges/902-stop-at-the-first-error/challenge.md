---
id: stop-at-the-first-error
title: Stop at the first error
module: robust-scripts
concept: "set -e: stop when a command fails"
introduces: ["set -e"]
reuses: ["|| exit", "||", "$?", if, grep, cp, sort, ">", "$1"]
check: state
edit: [update-site.sh]
other_ways:
  only-status-one-is-fine: 'This forgives `grep` only for finding nothing (status 1). If the file is missing, the script still stops. `set -o errexit` is the long name of `set -e`.'
---

## Story

Three times a week the office sends new products and prices, and Seo-yeon puts them on the website
with `~/update-site.sh`. On Wednesday the office had given the price list another name. The script
said `Site updated.` all the same, and until Thursday the website showed new products next to old
prices.

## Goal

Change `~/update-site.sh` so that it stops at the first command that fails, whichever one that is.
There are three deliveries to try it on:

| Command | What should happen |
|---|---|
| `./update-site.sh wednesday` | `prices.txt` is missing. The script stops there: no later steps, no `Site updated.`, and an exit status other than 0. |
| `./update-site.sh monday` | Works as before and prints `Site updated.` |
| `./update-site.sh tuesday` | Works as before, too. On that day nothing is sold out, so `~/site/sold-out.txt` is empty. |

You could put `|| exit 1` behind every line. This time, look for a way to say it once for the whole
script. Then try all three days: one of them will need a second change.

## Hint 1

There is a setting for Bash that belongs at the top of a script, before the first command: end the
script as soon as a command fails. With it, Wednesday is solved. If Tuesday stops working, think of
what `grep` reports when it finds nothing.

## Hint 2

The setting is `set -e`. "Fails" means any exit status other than 0, and `grep` ends with 1 if no line
matches. For this script that is a normal day. `set -e` leaves a command alone if you deal with its
failure yourself, for example with `||` and something to do instead.

## Hint 3

Put `set -e` on a line of its own below `#!/bin/bash`. Then finish the line with `grep`:

```sh
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt || true
```

`true` is a command that does nothing and always succeeds.

## Explanation

**`set -e`** makes Bash end the script as soon as a command fails, with the exit status of that command.
It is worth having at the top of nearly every script. But it knows only one thing about a command: 0 or
not 0. Whether a failure matters is for you to say:

```sh
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt || true
```

This reads "look for it, and if there is none, fine". (It forgives every failure of that line, even a
misspelt file name. So write it only where you have thought about it.) Without `|| true`, the script
stops on Tuesday without a word, because `grep` prints no error message when it finds nothing. If a
script with `set -e` ends for no visible reason, look for a `grep`, a `diff` or a test in the place
where it stopped.

`set -e` deliberately ignores a failure when you seem to be asking a question:

| Where the command stands | Does `set -e` stop the script? |
|---|---|
| on a line of its own | yes |
| after `if`, `elif`, `while`, `until` or `!` | no |
| before `&&` or `\|\|` | no |
| in a pipe, but not at the end | no |
| in `$( )` as part of another command: `echo "Rows: $(…)"` | no |
| in `$( )` in an assignment: `rows=$(…)` | yes |
| the same with `local` in front: `local rows=$(…)` | no |

The same goes for a whole function: after `if my_function`, a failure inside it doesn't stop the
script.

One more surprise is arithmetic. `((count++))` ends with status 1 if the result is 0, so with
`count=0` it stops a script that has `set -e`. `count=$((count + 1))` never does.

Because of these gaps, `set -e` is a safety net and not a substitute for thinking. Where stopping
really matters, as with `cd`, many people still write `|| exit 1`.
