---
title: echo
description: Prints its arguments on one line, separated by single spaces.
category: Shell built-ins
keywords: [print text, show a message, print a variable, write to a file, output text, echo without newline, hello world]
usage: echo [-n] [-e] [TEXT]...
options:
  - flags: ["-n"]
    text: Print no line break at the end, so the next output continues on the same line.
  - flags: ["-e"]
    text: Turn backslash codes in the text into characters, such as \t (tab) and \n (new line).
  - flags: ["-E"]
    text: Print backslash codes as they are, which is what Bash does anyway.
related: [commands/printf, guides/quoting, syntax/variables, syntax/redirect-output]
exercises: [say-it-clearly, write-the-report, greet-by-name]
setup: |
  printf 'desk lamp\noffice chair\n' > stock.txt
---

## Print a message or a variable

```run
echo "Backup finished"
echo "You are $USER, in $PWD"
```

```output
Backup finished
You are learner, in /home/learner
```

`echo` prints its arguments and a line break. In double quotes, `$NAME` is replaced by the variable's value.
In single quotes, everything stays as it is:

```run
echo 'You are $USER'
```

```output
You are $USER
```

## Quote the text

Without quotes, the shell splits the text into words before `echo` sees it. `echo` puts one space between the
words, so your own spacing is gone, and a `*` turns into file names:

```run
echo Total:      5 *
echo "Total:      5 *"
```

```output
Total: 5 stock.txt
Total:      5 *
```

## Write to a file

`echo` prints on the screen unless you redirect it. `>>` adds the line at the end of a file; a single `>`
replaces everything that was in it.

```run
echo "bookshelf" >> stock.txt
cat stock.txt
```

```output
desk lamp
office chair
bookshelf
```

## Send a message to the error output

In a script, messages for the person belong on the error output. They then stay visible when somebody saves
the script's results in a file:

```run
echo "Can't read the price list" >&2
```

```output
Can't read the price list
```

## Stay on the same line

`-n` leaves out the line break, so what comes next continues there:

```run
echo -n "Copying... "; sleep 1; echo "done"
```

```output
Copying... done
```

## Several lines and tabs

`echo` leaves `\n` alone, unless you add `-e`:

```run
echo "desk\t140\nlamp\t25"
echo -e "desk\t140\nlamp\t25"
```

```output
desk\t140\nlamp\t25
desk	140
lamp	25
```

Other shells do this differently: in `sh` on Ubuntu, `echo` always turns `\n` into a line break and prints
`-e` as text. `printf` behaves the same everywhere, so scripts use that for anything but plain text:

```run
printf '%s\t%s\n' desk 140 lamp 25
```

```output
desk	140
lamp	25
```

## Usual mistakes

- **`echo notes.txt` prints the name, not the file.** `cat notes.txt` prints what's in the file.
- **`echo it's done` shows a `>` and waits.** The apostrophe opened a quote. Press Ctrl+C and write
  `echo "it's done"`.
- **`echo "$answer"` prints nothing when the answer is `-n`.** `echo` takes it for its option. Print values
  that come from somewhere else with `printf '%s\n' "$answer"`.
- **`echo "Hi!$name"` in the terminal prints something else**, or `event not found`: `!` recalls earlier
  commands there. Put a space after the `!`, or that part in single quotes. Scripts don't have this problem.
