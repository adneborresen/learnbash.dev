---
title: How do I remove spaces at the start and end of a text?
description: Trim leading and trailing whitespace from a Bash variable, or from every line of a file.
category: Text and variables
keywords: [trim string, strip whitespace, leading spaces, trailing spaces, remove whitespace, trim variable, squeeze spaces, remove blanks]
related: [commands/read, syntax/string-operations, commands/sed, commands/tr, howto/split-text-at-a-comma]
setup: |
  printf '  desk lamp \nrug   \n\tfloor lamp\n' > items.txt
---

```sh
read -r name <<< "$name"
```

`read` takes a line of input and drops the spaces and tabs at both ends. `<<<` gives it the value of the variable
as input, and the result goes back into the same one:

```run
name="   Ada Holm  "
read -r name <<< "$name"
echo "[$name]"
```

```output
[Ada Holm]
```

The space inside stays. `-r` keeps backslashes as they are.

## A text with several lines

`read` stops after the first line. This function removes spaces, tabs and line breaks at both ends, also the
`\r` of files from Windows:

```run
trim() {
  local text=$1
  text=${text#"${text%%[![:space:]]*}"}
  text=${text%"${text##*[![:space:]]}"}
  printf '%s\n' "$text"
}
message=$'\n  Hello Ada,\nthank you. \n\n'
echo "[$(trim "$message")]"
```

```output
[Hello Ada,
thank you.]
```

`[![:space:]]` is one character that isn't a space. In the first line, the inner `${text%%…}` cuts away everything
from the first such character on, so only the spaces at the beginning are left. The outer `${text#…}` removes
exactly those. The second line does the same from the other end. If you only want one end, leave out the other line.

## Every line of a file

```run
sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' items.txt | cat -E
```

```output
desk lamp$
rug$
floor lamp$
```

`cat -E` is only there to show the end of each line as `$`. `sed -E -i.bak …` would change the file itself and keep a
copy.

## Several spaces inside

```run
tr -s ' ' <<< "Ada    Holm,   Oslo"
```

```output
Ada Holm, Oslo
```

`-s` makes one space of several in a row.

## Usual mistakes

- **`${name// /}`** removes *all* spaces, so `Ada Holm` becomes `AdaHolm`.
- **`name=$(echo $name)`** without quotes also changes the inside, and replaces a `*` with the names of files.
- **`echo "$name" | xargs`** works until somebody is called O'Neill. `xargs` gives quotes a meaning of their own, and
  stops with `unmatched single quote`.
- **`echo "$name" | read -r name`** changes nothing, because `read` runs in a copy of the shell there. Use `<<<`.
