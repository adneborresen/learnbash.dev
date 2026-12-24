---
title: "[: missing `]'"
description: "The closing ] wasn't found. It needs a space in front of it, and it has to come before && or ;."
category: Syntax errors
keywords: ["[: missing ]", "missing bracket", "bash if bracket space", "[1: command not found"]
related: [syntax/test, syntax/if, commands/test, errors/unary-operator-expected, errors/command-not-found]
exercises: [is-it-there, spot-the-typo]
setup: |
  printf 'lamp,2\n' > orders.csv
---

## What it means

`[` is a command, like `ls`. Its last argument has to be `]`, as a word of its own:

```run
if [ -f orders.csv]; then echo "there are orders"; fi
```

```output
-bash: [: missing `]'
```

Without a space, `orders.csv]` is one word, a file name. Put a space inside each bracket:

```run
if [ -f orders.csv ]; then echo "there are orders"; fi
```

```output
there are orders
```

It isn't a syntax error for Bash. The test only counts as failed, and a script goes on with `else` or
with the next line. That's why the message is easy to overlook. In `sh`, it's `[: missing ]`.

## Two conditions

`&&` ends the command `[`, before its `]` has come. The rest is run as a command of its own:

```run
status=open
stock=5
[ "$status" = open && "$stock" -gt 3 ]
```

```output
-bash: [: missing `]'
```

Give each condition its own brackets, or use `[[ ]]`, which can contain `&&`:

```run
[ "$status" = open ] && [ "$stock" -gt 3 ] && echo "sell"
[[ $status = open && $stock -gt 3 ]] && echo "sell"
```

```output
sell
sell
```

With `||`, the second half is run, and there is a second message:

```run
[ "$status" = closed || "$stock" -gt 3 ]
```

```output
-bash: [: missing `]'
-bash: 5: command not found
```

## The ; comes too early

In `if [ -f orders.csv; then`, the `]` was forgotten. `>` and `<` can also take a part of the test away:
in `[ "$stock" > 3 ]` they aren't comparisons but redirections, and create a file called `3`. There is
no message in that case, so it's worse. Use `-gt`:

```run
[ "$stock" -gt 3 ] && echo "enough"
```

```output
enough
```

## The first bracket

There, a missing space gives another message, because `[` and the next word become one name:

```run
if ["$status" = open ]; then echo "open"; fi
```

```output
-bash: [open: command not found
```

## Which one to use

In a Bash script, `[[ ]]` is the better choice: variables with spaces or without a value don't break it,
and `&&` works inside. It needs the same spaces. In scripts for `sh`, only `[ ]` exists.
