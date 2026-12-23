---
title: How do I read a file into a variable?
description: Put the whole content of a file, or only its first line, into a Bash variable, and what gets lost on the way.
category: Text and variables
keywords: [file content to variable, store file in variable, "cat file into variable", "$(< file)", slurp, read whole file, first line of a file into variable, file to string, load a file]
related: [syntax/command-substitution, commands/mapfile, syntax/read-lines, howto/several-lines-in-a-variable, howto/read-a-settings-file]
exercises: [use-a-result, lines-into-a-list, line-by-line]
setup: |
  printf 'Dear customer,\n\n  your lamp is on its way.\n\n\n' > letter.txt
  printf '1.4.2\n' > version.txt
  printf 'web01\nweb02\ndb01\n' > servers.txt
---

```run
letter=$(< letter.txt)
echo "$letter"
```

```output
Dear customer,

  your lamp is on its way.
```

`$(< file)` means "the content of this file". Bash reads it itself, without starting a program. `$(cat file)` gives the
same result, also in `sh`.

Use quotes when you print the variable. Without them, all lines end up in one.

## Only the first line

Many files hold a single value: a version, a process number, a name. `read` takes one line:

```run
read -r version < version.txt
echo "This is version $version."
```

```output
This is version 1.4.2.
```

## If the file may be missing

The assignment fails when the file can't be read, so `if` can check it:

```run
if note=$(< note.txt); then echo "$note"; else echo "There is no note."; fi
```

```output
-bash: note.txt: No such file or directory
There is no note.
```

To do without the message, ask first: `if [[ -r note.txt ]]; then …`

## What gets lost

`$( )` removes all line breaks at the end. The file above ends with two empty lines, and the variable doesn't:

```run
wc -c < letter.txt
echo "${#letter}"
```

```output
46
43
```

That's nearly always what you want. If the copy must be exact, print one more character, and take it off again:

```run
letter=$(cat letter.txt; printf x)
letter=${letter%x}
echo "${#letter}"
```

```output
46
```

Null bytes can't be kept at all. Bash leaves them out, with the warning
[ignored null byte in input](/errors/null-byte/). So don't put pictures or archives into a variable: work with the file.

## If you need the lines

For a list with one element for each line, use [`mapfile`](/commands/mapfile/):

```run
mapfile -t servers < servers.txt
echo "${#servers[@]} servers, the first is ${servers[0]}"
```

```output
3 servers, the first is web01
```

To do something with one line after the other, you need no variable for the file. A
[`while read` loop](/syntax/read-lines/) works on it directly, and a large file doesn't fill the memory. To look for
something, `grep` and `awk` read the file themselves.

## Usual mistakes

- **`letter=letter.txt`** stores the name, not the content.
- **`letter=< letter.txt`**, without `$( )`, leaves the variable empty.
- **`$(letter.txt)`** without the `<` tries to run the file: `command not found`.
- **A command gets the content as an argument**, such as `curl -d "$text"`. Above 128 KiB that ends with
  [Argument list too long](/errors/argument-list-too-long/). Give it the file instead: `curl --data-binary @FILE`.
- **The text looks right, but a comparison fails.** The file may come from Windows, with a hidden `\r` at the end of
  each line. See [windows line endings](/howto/windows-line-endings/).
