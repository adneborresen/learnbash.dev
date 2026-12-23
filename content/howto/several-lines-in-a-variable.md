---
title: How do I put several lines into a variable?
description: Store a text with line breaks in a Bash variable, print it without losing them, and go through its lines.
category: Text and variables
keywords: [multiline string, multi-line variable, newline in variable, line break in string, heredoc into variable, "\\n not working", add a line to a variable, lost newlines]
related: [syntax/here-document, syntax/ansi-c-quoting, syntax/quoting, syntax/read-lines, syntax/command-substitution]
exercises: [several-lines-at-once]
---

```run
name=Ada
message="Hello $name,

your order is on its way."
echo "$message"
```

```output
Hello Ada,

your order is on its way.
```

A text in quotes may go over as many lines as you like. While the closing quote is missing, the prompt shows `>`.

Print it with quotes too. Without them, the line breaks become spaces:

```run
echo $message
```

```output
Hello Ada, your order is on its way.
```

## A text with quotes and dollar signs in it

A [here-document](/syntax/here-document/) takes everything as it is, up to the line `END`:

```run
template=$(cat <<'END'
Dear customer,
"it's on its way" costs $0.
END
)
echo "$template"
```

```output
Dear customer,
"it's on its way" costs $0.
```

With `<<END`, without the quotes, variables are filled in.

## On one line of the script

`$'…'` understands `\n` as a line break. Ordinary quotes don't:

```run
servers=$'web01\nweb02'
echo "$servers"
echo "web01\nweb02"
```

```output
web01
web02
web01\nweb02
```

## Add a line

```run
servers+=$'\ndb01'
echo "$servers"
```

```output
web01
web02
db01
```

## Go through the lines

```run
while IFS= read -r server; do
  echo "checking $server"
done <<< "$servers"
```

```output
checking web01
checking web02
checking db01
```

If the lines are separate things, as here, a list suits them better. `mapfile -t list <<< "$servers"` makes an
[array](/syntax/arrays/) of them, with one element for each line.

## Usual mistakes

- **`echo $message`**, as above. When all lines end up in one, look for missing quotes first.
- **`"$first\n$second"`** contains a backslash and an `n`. Write `"$first"$'\n'"$second"`.
- **Empty lines at the end are gone.** `$( )` removes them all, for example in `text=$(cat notes.txt)`.
- **`$'…'` in `sh`** isn't understood everywhere. There, use quotes over several lines.
