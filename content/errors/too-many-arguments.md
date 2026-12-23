---
title: "[: too many arguments"
description: "A variable with spaces, or a *, became several words inside [ ]. Put it in double quotes."
category: Scripts
keywords: ["bash: [: too many arguments", "cd: too many arguments", "if statement spaces in variable", "test wildcard", "binary operator expected"]
related: [syntax/quoting, syntax/word-splitting, syntax/test, errors/unary-operator-expected, guides/filenames-with-spaces]
exercises: [keep-it-together, names-with-spaces]
setup: |
  mkdir -p 'my photos'
  printf 'x\n' > march.csv
  printf 'x\n' > april.csv
  printf 'x\n' > may.csv
---

## What it means

Without quotes, Bash splits the value of a variable at its spaces. The command gets more words than it
can handle:

```run
product='brass desk lamp'
[ $product = lamp ] && echo "a lamp"
```

```output
-bash: [: too many arguments
```

`[` got five words, `brass desk lamp = lamp`, and no comparison looks like that.

## Put the variable in quotes

```run
[ "$product" = lamp ] || echo "something else"
```

```output
something else
```

`[[ ]]` doesn't split variables, so in a Bash script it works without quotes on the left side:

```run
[[ $product == *lamp ]] && echo "some kind of lamp"
```

```output
some kind of lamp
```

(On the right side, quotes make a difference: `*lamp` is a pattern, `"*lamp"` is text.)

To see the words a command gets, print each on its own line:

```run
printf '<%s>\n' $product
printf '<%s>\n' "$product"
```

```output
<brass>
<desk>
<lamp>
<brass desk lamp>
```

## A * that matches several files

```run
[ -f *.csv ] && echo "there are CSV files"
```

```output
-bash: [: too many arguments
```

The shell replaces `*.csv` by all matching names first, and `-f` can only check one. That's why it works
while there is exactly one file, and fails later. Quotes don't help here: then `-f` looks for a file
called `*.csv`. Ask for the names with a loop or an array instead:

```run
files=(*.csv)
[ -e "${files[0]}" ] && echo "${#files[@]} CSV files"
```

```output
3 CSV files
```

If nothing matches, the pattern stays as it is, and `-e` notices that no such file exists.

## The output of a command

`$(...)` is split as well:

```run
[ $(ls) = march.csv ] && echo "only March"
```

```output
-bash: [: too many arguments
```

Write `[ "$(ls)" = march.csv ]`.

## Other commands

`cd`, `exit` and others give the same message:

```run
cd my photos
```

```output
-bash: cd: too many arguments
```

```run
cd 'my photos'
cd ..
```

Most programs don't complain. `rm $file` with `file='my photos'` would try to delete `my` and `photos`,
so quote variables everywhere, not only where there was a message.

`sh` on Debian and Ubuntu says `[: brass: unexpected operator` instead.

## Usual mistakes

- **Quotes when setting the variable, not when using it.** `file="my photos"` is correct, but it's
  `"$file"` that keeps the name in one piece.
- **Several conditions in one `[ ]`.** `[ "$a" = 1 -a "$b" = 2 -o "$c" = 3 ]` can fail with this message
  too. Use `[ ... ] && [ ... ]`, or `[[ ... && ... ]]`.
- **The script goes on.** The test only counts as failed. If this is the condition of an `if`, the
  `else` branch is run.
