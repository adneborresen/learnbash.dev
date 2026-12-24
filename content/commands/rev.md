---
title: rev
description: Reverses each line, so that the last character comes first.
category: Working with text
keywords: [reverse text, reverse string, backwards, last field]
usage: rev [FILE]...
options:
  - flags: ["-0", "--zero"]
    text: Read entries that end in a null byte instead of lines.
related: [commands/tac, commands/cut, commands/awk, syntax/string-operations]
exercises: [palindrome]
setup: |
  printf '%s\n' photos/2026/lamp.jpg photos/desk.jpg logs/app.log > paths.txt
  printf '%s\n' ada@shop.example ben@mail.example chen@shop.example > contacts.txt
---

## Turn lines round

```run
echo desserts | rev
```

```output
stressed
```

`rev` turns round the characters of each line. The lines stay in their order; to turn that round, last
line first, use `tac`.

## Count from the end

`cut` can only count fields from the left. Turn the line round, take the first field, and turn it back:

```run
rev paths.txt | cut -d / -f 1 | rev
```

```output
lamp.jpg
desk.jpg
app.log
```

This prints the last part of every path, however many folders there are. `-f 2-` instead of `-f 1` gives
everything **except** the last part:

```run
rev paths.txt | cut -d / -f 2- | rev
```

```output
photos/2026
photos
logs
```

`awk -F / '{ print $NF }'` also prints the last field. For a single path in a script, Bash has
`${path##*/}` and `${path%/*}`.

## Sort by the end of a line

E-mail addresses by their domain:

```run
rev contacts.txt | sort | rev
```

```output
ben@mail.example
ada@shop.example
chen@shop.example
```

Equal endings are now together. `sort` compared the lines backwards, so inside a group, too, the last
letters decide.

## Usual mistakes

- **`rev` for the order of the lines.** That's `tac`.
- **`rev file > file` leaves an empty file.** The shell empties it before `rev` reads it. Write to a new
  file.
