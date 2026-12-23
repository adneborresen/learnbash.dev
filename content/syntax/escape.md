---
title: "Backslash: `\\`"
description: Takes the special meaning from the next character, so that a space, a dollar or a star is just that.
category: Basics
keywords: [escape character, escape space, literal dollar sign, special characters, backslash]
related: [guides/symbols, syntax/quoting, syntax/line-continuation, syntax/ansi-c-quoting, guides/filenames-with-spaces]
exercises: [names-with-spaces]
setup: |
  printf 'order 1042: 3 lamps\n' > 'order 1042.txt'
  printf 'v1.5\nv1x5\n' > versions.txt
---

## One character, taken literally

A backslash makes the character after it an ordinary one. Here it keeps the space from separating two
names:

```run
cat order\ 1042.txt
```

```output
order 1042: 3 lamps
```

This is what Tab writes when it completes a name with spaces. When you type yourself, quotes are easier to
read: `cat "order 1042.txt"`.

It works for every special character: `$ * ? & ; | < > ( ) # ~ " '` and the backslash itself.

```run
echo 5 \* 3 \& more
echo Costs \$5
echo \\
```

```output
5 * 3 & more
Costs $5
\
```

## Inside quotes

In double quotes, the backslash only works before `$`, `"`, `` ` ``, `\` and the end of a line. Before
anything else it stays where it is:

```run
echo "Costs \$5, says \"Ada\""
echo "one\ntwo"
```

```output
Costs $5, says "Ada"
one\ntwo
```

In single quotes it has no meaning at all:

```run
echo 'Costs \$5'
```

```output
Costs \$5
```

## `\n` and `\t`

A backslash and an `n` aren't a line break for Bash. Some commands understand them, `printf` for example.
In `$'…'` Bash itself does: see [`$'\n'`](/syntax/ansi-c-quoting/).

```run
printf 'one\ntwo\n'
```

```output
one
two
```

## A backslash for another program

`grep`, `sed` and `awk` use backslashes in their patterns too. Bash removes the ones that aren't in quotes,
so the program never sees them. Put patterns in single quotes:

```run
grep v1\.5 versions.txt
grep 'v1\.5' versions.txt
```

```output
v1.5
v1x5
v1.5
```

In the first line, `grep` got `v1.5`, where the dot stands for any character.

## A command without its alias

`\ls` runs `ls` without the alias of that name, for example when your alias adds colours or asks questions
that you don't want now.

## Usual mistakes

- **Windows paths.** `cd C:\Users\Ada` becomes `C:UsersAda`. Use quotes, or `/`. In WSL the folder is
  `/mnt/c/Users/Ada`.
- **A backslash at the end of the line** joins the next line to it: that's
  [line continuation](/syntax/line-continuation/). If the prompt changes to `>`, Bash is waiting for that
  line.
- **A backslash in single quotes to get a quote.** `'It\'s'` doesn't work. Write `"It's"`.
- **`\!` in double quotes.** At the prompt it keeps Bash from looking for an earlier command, but the backslash
  stays in the text: `echo "wow\!wow"` prints `wow\!wow`. Use single quotes.
- **More and more backslashes until it works.** Usually single quotes around the text do it, without any.
