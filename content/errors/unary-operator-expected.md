---
title: "[: unary operator expected"
description: "A variable in [ ] was empty and vanished, so half of the comparison is missing. Put it in double quotes."
category: Scripts
keywords: ["[: =: unary operator expected", "[: ==: unary operator expected", "[: -eq: unary operator expected", "empty variable in if", "binary operator expected", "[: unexpected operator", "sh: unexpected operator"]
related: [syntax/test, syntax/quoting, errors/too-many-arguments, errors/integer-expression-expected, syntax/default-values]
exercises: [compare-words, keep-it-together]
---

## What it means

`[` got a comparison with only one side. A variable that is empty and has no quotes disappears from the
line:

```run
status=
[ $status = open ] && echo "open"
```

```output
-bash: [: =: unary operator expected
```

What `[` got to see is `[ = open ]`. With two words, it expects the first to be something like `-f` or
`-z`, an operator for one value (unary), and `=` isn't one.

## Put the variable in quotes

Then an empty value stays there as an empty text, and the comparison is complete:

```run
[ "$status" = open ] || echo "not open"
```

```output
not open
```

`[[ ]]` doesn't split or drop variables, so in a Bash script it works without quotes:

```run
[[ $status = open ]] || echo "not open"
```

```output
not open
```

## Then ask why it's empty

The quotes repair the test, but the value is still missing. Look at it right before the line:

```run
declare -p status
```

```output
declare -- status=""
```

If it says `not found`, the variable was never set. The usual reasons:

- a typo in its name, here or where it's set,
- the script was started without an argument, so `$1` is empty,
- the command in `status=$(...)` printed nothing, or printed only an error message,
- it was set in a pipe (`... | while read ...`) or in another script, and is lost afterwards.

In a script, say so at once:

```run
cat > ship.sh <<'END'
#!/bin/bash
if [ -z "$1" ]; then
  echo "usage: ship.sh ORDER" >&2
  exit 2
fi
echo "shipping order $1"
END
bash ship.sh
bash ship.sh 1042
```

```output
usage: ship.sh ORDER
shipping order 1042
```

## With numbers

```run
stock=
[ $stock -gt 0 ] && echo "in stock"
```

```output
-bash: [: -gt: unary operator expected
```

Here quotes aren't enough, because an empty text isn't a number: `[ "$stock" -gt 0 ]` says
`integer expression expected`. Use a default value, if 0 is right in that case:

```run
[ "${stock:-0}" -gt 0 ] || echo "sold out"
```

```output
sold out
```

## binary operator expected

The opposite: a value with a space became two words, so there is one too many.

```run
file='my orders.csv'
[ -f $file ] && echo "found"
```

```output
-bash: [: my: binary operator expected
```

The cure is the same: `[ -f "$file" ]`. With more words, it's [too many
arguments](/errors/too-many-arguments/).

## unexpected operator

`sh` on Debian and Ubuntu isn't Bash but a smaller shell, dash. It has one message for all of this, such
as `[: =: unexpected operator`. There, it has another cause too: dash doesn't know `==`, so
`[ "$status" == open ]` fails even with quotes. Write a single `=`, which works in every shell, or start
the script with `bash`.

## Usual mistakes

- **Leaving it, because the script goes on.** The test counts as failed, so the script takes the `else`
  branch, whatever the variable should have been.
- **`[ x$status = xopen ]`** in old scripts avoids the empty value, but breaks on spaces. Quotes do
  both.
- **No quotes in `[ -n $status ]`.** It's true even when the variable is empty, without any message.
  Write `[ -n "$status" ]`.
