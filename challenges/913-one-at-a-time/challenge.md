---
id: one-at-a-time
title: One at a time
module: robust-scripts
concept: "flock: only one copy of a job may run"
introduces: ["flock"]
reuses: ["||", "{ }", exit, ">&2", "$?", "mktemp", "|| exit"]
check: state
edit: [update-stock.sh]
---

## Story

A button on the screen in the warehouse runs `~/update-stock.sh`, which books the latest delivery into
the stock list. That takes a while, and nothing moves on the screen. So Goran pressed it again, and
Li Na, who was passing by, pressed it once more. Now the shop is selling 120 mugs, and there are 40.

## Goal

Run `./press-twice.sh`. It does what two impatient people do, and then shows you the log: two imports
started before the first had finished.

A scratch file of their own wouldn't help these two. They change the same stock list, so the second one
mustn't start at all. Change `~/update-stock.sh`:

- **While an import is running**, another start does nothing. It doesn't wait, either: it ends **at
  once**, with a message of your choice on the error output and an exit status other than 0.
- **When no import is running**, everything works as before, with status 0.
- That must be true even if the last import was killed or the machine lost its power. Nobody should have
  to remove anything by hand.

Leave `~/import-stock` alone.

## Hint 1

You could write a file "import is running" and delete it at the end. But who deletes it after a power
cut? And two people could still look for the file at the same moment. Better is a lock that Linux itself
looks after: it opens by itself when the program that holds it ends, for whatever reason.

## Hint 2

`flock FILE COMMAND` locks the file, runs the command, and unlocks it again. The file only stands for the
lock: it may be empty, and `flock` creates it if it isn't there. If somebody else has the lock,
`flock` waits. With the option `-n` it fails at once instead, and you know what `||` is for.

## Hint 3

The line `~/import-stock` becomes

```sh
flock -n ~/stock.lock ~/import-stock || { echo "Already running?" >&2; exit 1; }
```

Mind the spaces inside the braces and the `;` before the last one. Then run `./press-twice.sh` again.

## Explanation

**`flock -n FILE COMMAND`** runs a command only if nobody else holds the lock on that file.

| The lock is … | `flock FILE COMMAND` | `flock -n FILE COMMAND` |
|---|---|---|
| free | runs the command | runs the command |
| taken | waits, then runs it | fails at once with status 1 |

Waiting is right when every run has its own work to do. Here, the second run would book the same delivery
again, only a little later.

The lock isn't the file. The file stays where it is, usually empty, and that means nothing. The lock is
a note that Linux keeps for as long as the program is running. It is gone when the program ends, even
after a power cut. That is what a file "import is running" can't do. If the script is killed, the file
stays, and from then on nobody can import anything.

All scripts that must not run together have to use **the same file**. With `flock -n "$(mktemp)" …`,
everyone would have a lock of their own, and nobody would be kept out.

Two things to know:

- If `import-stock` itself fails with 1, that looks the same as a lock that was taken. If you need to
  tell them apart, give the second case a number of its own: `flock -n -E 75 …`.
- In other people's scripts you will meet this form, which locks everything below it:

```sh
exec 9> ~/stock.lock
flock -n 9 || exit 1
```

Most often you need `flock` for jobs that are started by the clock: every five minutes, and one day the
job takes six.
