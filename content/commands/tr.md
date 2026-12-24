---
title: tr
description: Replaces, deletes or squeezes single characters in the text that passes through it.
category: Working with text
keywords: [uppercase, lowercase, replace characters, remove spaces, delete newlines, convert line endings, change case, replace newline with comma, replace spaces with underscores, replace tabs with spaces, expand tabs]
usage: tr [OPTION]... SET1 [SET2]
options:
  - flags: ["-d", "--delete"]
    text: Delete these characters instead of replacing them.
  - flags: ["-s", "--squeeze-repeats"]
    text: Where one of the given characters is repeated, keep only the first. With two sets, this happens after replacing.
  - flags: ["-c", "-C", "--complement"]
    text: Use all characters except the given ones.
  - flags: ["-t", "--truncate-set1"]
    text: Ignore the characters of the first set that have no partner in the second.
related: [commands/sed, commands/cut, syntax/string-operations, syntax/redirect-input, guides/characters-and-bytes]
exercises: [normalise-case, feed-a-file, caesar, most-common-word]
setup: |
  printf 'Lamp OAK\ndesk Oak\n' > stock.txt
  printf 'name:   Ada    Olsen\n' > spaces.txt
  printf 'id;name\r\n17;Ada\r\n' > from-windows.csv
  printf '%s\n' lamp desk chair > list.txt
---

## Change upper and lower case

`tr` takes two sets of characters. Each character of the first becomes the one at the same place in
the second. `a-z` stands for all letters from a to z.

```run
tr a-z A-Z < stock.txt
```

```output
LAMP OAK
DESK OAK
```

`tr` can't open files: it only reads what comes through `<` or a pipe. The result goes to the screen,
and the file stays as it was. To change the text in a variable, Bash itself is enough: `${name^^}`
gives upper case, `${name,,}` lower case.

## Replace a character

```run
echo '2026/05/04' | tr / -
echo 'Desk, oak (large)' | tr ' ' _
```

```output
2026-05-04
Desk,_oak_(large)
```

Quote spaces and everything else that means something to the shell.

## Delete characters

`-d` takes one set and removes it:

```run
echo '1,250,000' | tr -d ,
```

```output
1250000
```

`-c` turns the set round: all characters **except** these. Together they keep only what you name:

```run
echo 'Tel. +44 20 7946 0958' | tr -cd '0-9+\n'
```

```output
+442079460958
```

The `\n` keeps the end of the line, which would otherwise be deleted as well.

## Squeeze repeated characters

`-s` makes one out of several in a row. After that, `cut` can count the columns:

```run
tr -s ' ' < spaces.txt
tr -s ' ' < spaces.txt | cut -d ' ' -f 3
```

```output
name: Ada Olsen
Olsen
```

## Lines into words, and back

`\n` is the end of a line, `\t` a tab. One long line instead of a list:

```run
tr '\n' ' ' < list.txt; echo
```

```output
lamp desk chair
```

And one word per line, for example to count words:

```run
tr -s ' ' '\n' < stock.txt | sort | uniq -c
```

```output
      1 Lamp
      1 OAK
      1 Oak
      1 desk
```

To join lines with commas and none at the end, use `paste -sd , list.txt`.

## Tabs into spaces

`tr '\t' ' '` makes one space of each tab, and columns no longer stand below each other. `expand` puts in as many spaces as it takes to reach the next column,
here every 10 characters:

```run
printf 'name\tprice\nlamp\t24.95\n' | expand -t 10
```

```output
name      price
lamp      24.95
```

`unexpand -t 10` does the opposite. Without `-t`, both count in columns of 8, and `unexpand` then needs `-a` to change more than the spaces at the
beginning of a line.

## Files from Windows

Lines from Windows end in two characters, `\r\n`. The extra `\r` confuses programs and scripts.
`cat -A` shows it as `^M`:

```run
cat -A from-windows.csv
tr -d '\r' < from-windows.csv > clean.csv
cat -A clean.csv
```

```output
id;name^M$
17;Ada^M$
id;name$
17;Ada$
```

## Sets by name

`[:upper:]`, `[:lower:]`, `[:digit:]`, `[:alnum:]` (letters and digits), `[:space:]` and `[:punct:]` stand for
whole groups. Write them in quotes: `tr '[:upper:]' '[:lower:]'`, `tr -d '[:punct:]'`.

A random password of 16 letters and digits:

```sh
tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 16; echo
```

On a Mac this stops with `Illegal byte sequence`. Put `LC_ALL=C` in front of `tr` there.

## Usual mistakes

- **`tr cat dog` doesn't replace a word.** It changes every `c` to `d`, `a` to `o` and `t` to `g`. For
  words use `sed 's/cat/dog/g'`.
- **`tr a-z A-Z stock.txt`** ends with `tr: extra operand`. Write `tr a-z A-Z < stock.txt`.
- **`tr … < f > f` leaves an empty file.** The shell empties `f` before `tr` reads it. Write to a new file,
  then rename it.
- **Letters such as é and ü** stay as they are or come out broken: this `tr` works on bytes, and these
  letters have two. Use `sed 's/.*/\U&/'` for upper case instead.
