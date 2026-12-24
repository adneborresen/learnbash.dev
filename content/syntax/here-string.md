---
title: "Here-string: `<<<`"
description: Give a command a short text or a variable as its input, without echo and without a pipe.
category: Input and output
keywords: ["<<<", string as input, variable as stdin, pass variable to command, three less than signs, echo into command, herestring]
related: [syntax/here-document, syntax/redirect-input, commands/read, syntax/pipe, syntax/process-substitution]
exercises: [one-line-of-input, split-the-record]
---

## A text as input

Many commands read from a file or the keyboard, but the text you have is in a variable. `<<<` hands it over:

```run
order="lamp desk lamp sofa"
wc -w <<< "$order"
tr ' ' '\n' <<< "$order" | sort | uniq -c
```

```output
4
      1 desk
      2 lamp
      1 sofa
```

Without the `<<<`, `wc -w "$order"` would look for a *file* with that name.

It does the same as `echo "$order" | wc -w`. The here-string needs no second command, and prints a text such as
`-n`, which `echo` would take for an option.

## Split a text into variables

This is where `<<<` is more than a shorter spelling. `read` fills variables, and they must be filled in *this*
shell:

```run
IFS=';' read -r product price <<< "lamp;25"
echo "$product costs $price"
```

```output
lamp costs 25
```

With `echo "lamp;25" | read …`, both would be empty afterwards: each part of a pipe runs in its own copy of the
shell.

## Calculate, or try something out

```run
bc <<< "19.95 * 3"
grep -E '^[0-9]{5}$' <<< "10115"
```

```output
59.85
10115
```

It also answers the question of a script you want to test: `./order.sh <<< "yes"`. If you have many questions for the same `bc`, a
[`coproc`](/syntax/coproc/) keeps it running.

## Several lines

A variable with several lines works as well, if it's in double quotes:

```run
servers=$'web01\nweb02\ndb01'
grep web <<< "$servers"
```

```output
web01
web02
```

To write several lines yourself, a [here-document](/syntax/here-document/) is easier to read.

## A line break is added

Bash puts a line break at the end, as `echo` does. When you count characters, there's one more:

```run
wc -c <<< "lamp"
printf '%s' "lamp" | wc -c
```

```output
5
4
```

It also matters for checksums and passwords: `sha256sum <<< "secret"` isn't the sum of `secret` alone. Use
`printf '%s' "$text" | …` there. For the length of a variable, `${#text}` is enough.

## Usual mistakes

- **A file name after `<<<`.** `wc -l <<< notes.txt` counts the lines of the *text* `notes.txt`, which is 1. For a
  file, use a single `<`.
- **Only two `<`.** That starts a here-document, and Bash waits for its end marker. Press Ctrl+C.
- **`Syntax error: redirection unexpected`**: the script was started with `sh`, which often doesn't know `<<<`. Run
  it with `bash`.
