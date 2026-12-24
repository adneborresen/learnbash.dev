---
title: "And, or: `&&` and `||`"
description: "Run a command only if the one before worked (&&), or only if it failed (||)."
category: Basics
keywords: [double ampersand, double pipe, run if successful, run if failed, chain commands, "|| true", "|| exit 1", short circuit, two conditions, run command if previous succeeds]
related: [syntax/exit-status, syntax/if, syntax/semicolon, syntax/command-group, syntax/strict-mode]
exercises: [and-or, it-carried-on]
setup: |
  mkdir -p site
  echo '<h1>Lumen</h1>' > site/index.html
  echo 'shop=open' > settings.conf
---

## Only if it worked: `&&`

The command after `&&` runs only if the one before it succeeded, that is, if its
[exit status](/syntax/exit-status/) is 0.

```run
mkdir backup && cp site/index.html backup/ && echo "copied"
mkdir backup && echo "a new folder"
```

```output
copied
mkdir: cannot create directory ‘backup’: File exists
```

The second time, `mkdir` failed, so nothing after it ran.

## Only if it failed: `||`

```run
grep -q '^language=' settings.conf || echo "language=en" >> settings.conf
cat settings.conf
```

```output
shop=open
language=en
```

Read it as "or else": the line must be there, or else add it. Run it twice and there's still only one.

The most important use in scripts is to stop when something essential fails. If `cd` fails, everything
after it would happen in the wrong folder:

```sh
cd /srv/uploads || exit 1
rm -f -- *.tmp
```

That's for scripts. At the prompt, `exit` would close your terminal: write `cd /srv/uploads && rm -f -- *.tmp`.

## Several things at once

Braces make one group of several commands. Mind the spaces and the last semicolon:

```run
[ -f prices.txt ] || { echo "prices.txt is missing"; echo "asking for it"; }
```

```output
prices.txt is missing
asking for it
```

## `a && b || c` isn't if-then-else

`c` runs when `a` fails, but also when `b` fails:

```run
[ -d backup ] && rmdir backup || echo "there is no backup folder"
```

```output
rmdir: failed to remove 'backup': Directory not empty
there is no backup folder
```

The folder is there; `rmdir` failed. When both branches matter, use [`if`](/syntax/if/).

## Over several lines

A line may end with `&&` or `||`. Bash then knows that more is coming, and no backslash is needed.

```run
[ -d site ] &&
  [ -f site/index.html ] &&
  echo "ready to publish"
```

```output
ready to publish
```

## Usual mistakes

- **Mixing them and expecting `&&` to go first.** Both have the same rank and are read from left to right.
  `a || b && c` means "(a or b), then c". Group with `{ …; }` when you mean something else.
- **`&` instead of `&&`.** A single `&` starts the first command in the
  [background](/syntax/background/) and doesn't wait for its answer.
- **`&&` between two tests in single brackets.** `[ "$a" = 1 && "$b" = 2 ]` gives
  ``[: missing `]'``. Write `[ "$a" = 1 ] && [ "$b" = 2 ]`, or use `[[ … && … ]]`.
- **`cmd || true` everywhere.** It hides every failure of `cmd`, not only the one you expected.
- **A last line like `[ -f x ] && echo "found"`** in a script. If the file isn't there, the script ends with
  status 1, as if it had failed. With `if` it ends with 0.
