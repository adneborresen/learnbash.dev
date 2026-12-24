---
id: safe-to-repeat
title: Safe to run twice
module: robust-scripts
concept: "A script that you can run again: mkdir -p, and a line only if it's missing"
introduces: ["mkdir -p", "grep -q"]
reuses: [mkdir, grep, "||", ">>", "^ $", "set -e", echo, cp]
check: state
edit: [prepare.sh]
---

## Story

Paweł prepares the computers for the packing tables with `~/prepare.sh`. On Monday the script stopped
half way, because a file was missing. He put the file there and started the script again. Now it
stopped at once: `mkdir: cannot create directory … File exists`. He deleted the folder and tried once
more. Since then, every slip comes out of the printer twice.

## Goal

Change `~/prepare.sh` so that it doesn't matter how often it runs, or how far an earlier run got. Each
time, the result is the same:

- There is a folder `~/packing/slips`, and `address-label.txt` is in `~/packing`.
- `~/settings.conf` contains the line `printer=table-2` exactly **once**. Its other lines stay as they
  are.
- The script prints `This computer is ready.` and no error message, and ends with exit status 0.

Files that are already in `~/packing` must not be lost. `set -e` stays: a real problem should still stop
the script.

Read `~/settings.conf` before you start. One of the lines looks a lot like the new one.

## Hint 1

Go through the script and ask of each line: what happens if this has been done before? For `cp` the
answer is "the same again", which is fine. Two other commands need a different way to say it: not "do
this", but "make sure that this is so".

## Hint 2

`mkdir -p` creates a folder and doesn't mind if it is already there. It also creates the folders above
it. For the setting, look before you write: `grep -q` prints nothing and only answers with its exit
status. After `||` comes what to do if the line was not found.

## Hint 3

These two lines replace three:

```sh
mkdir -p ~/packing/slips
grep -q "^printer=table-2$" ~/settings.conf || echo "printer=table-2" >> ~/settings.conf
```

(The second one is a single line.) `^` and `$` make sure that `backup-printer=table-2` doesn't count. Run the
script twice, then look at `~/settings.conf`.

## Explanation

Scripts get interrupted, and people run them again to be safe. A script that can stand that describes
what should **be** there, not what should happen. The technical word for it is *idempotent*.

| Runs well only once | Can run again |
|---|---|
| `mkdir ~/packing` | `mkdir -p ~/packing` |
| `echo "…" >> file` | `grep -q "^…$" file \|\| echo "…" >> file` |
| `rm file` | `rm -f file` |
| `cp file folder/` | is fine as it is |

**`mkdir -p`** succeeds if the folder is there afterwards, whether it had to create it or not, and creates
missing folders above it on the way. If there is a *file* with that name, it still fails. That's right:
then something is wrong.

**`grep -q`** ("quiet") prints nothing. You get the answer from the exit status: 0 for found, 1 for not
found. Until now you sent the output to `/dev/null`; this says the same more clearly, and `grep` can stop
at the first match.

The pattern has to describe the whole line. Without `^` and `$`, `grep` finds `printer=table-2` inside
`backup-printer=table-2`, takes the work as done, and the setting is never written. The other mistake
shows only on the second run, so always try such a script twice.

A shortcut you may be tempted by is "if `~/packing` exists, everything has been done". It fails on
exactly the computer Paweł had: the folder was there, and the label wasn't. Ask about each thing by
itself.

`set -e` doesn't get in the way here. A command before `||` may fail without stopping the script.
