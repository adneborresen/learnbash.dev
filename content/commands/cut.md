---
title: cut
description: Prints selected columns of each line, chosen by a separator or by character position.
category: Working with text
keywords: [extract column, select fields, split by comma, csv column, first characters of a line, tsv, tab separated]
usage: cut OPTION... [FILE]...
options:
  - flags: ["-f", "--fields"]
    arg: LIST
    text: "Print only these fields: 2, 1,3, 2-4 or 3- (from the third on)."
  - flags: ["-d", "--delimiter"]
    arg: CHAR
    text: Use this character between fields instead of a tab.
  - flags: ["-c", "--characters"]
    arg: LIST
    text: "Print only the characters at these positions: 1-10, or 5- (from the fifth on)."
  - flags: ["-b", "--bytes"]
    arg: LIST
    text: Print only the bytes at these positions.
  - flags: ["-s", "--only-delimited"]
    text: Leave out lines that don't contain the separator.
  - flags: ["--complement"]
    text: Print everything except the chosen fields or characters.
  - flags: ["--output-delimiter"]
    arg: TEXT
    text: Print this text between the fields.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines.
related: [commands/awk, commands/paste, commands/sort, commands/tr, syntax/string-operations, guides/which-text-tool]
exercises: [pick-a-field, clean-handover, busiest-hour]
setup: |
  cat > customers.csv <<'XSETUPX'
  id;name;city;email
  17;Ada Olsen;Bergen;ada@example.com
  18;Ben Baker;Leeds;ben@example.com
  19;Chen Li;Oslo;chen@example.com
  XSETUPX
  cat > app.log <<'XSETUPX'
  2026-05-04 08:01:12 INFO  shop started
  2026-05-04 08:14:55 ERROR card refused
  XSETUPX
---

## Print one column

`-d` says which character separates the columns, `-f` which column you want:

```run
cut -d ';' -f 2 customers.csv
```

```output
name
Ada Olsen
Ben Baker
Chen Li
```

Put characters such as `;`, `|` and a space in quotes, because they mean something to the shell.
Without `-d`, columns are separated by tabs.

## Several columns

`2,4` are two columns, `2-4` is a range, `2-` is everything from the second on:

```run
cut -d ';' -f 2,4 customers.csv
```

```output
name;email
Ada Olsen;ada@example.com
Ben Baker;ben@example.com
Chen Li;chen@example.com
```

`--complement` prints all the others, and `--output-delimiter` changes what is between them:

```run
cut -d ';' -f 1 --complement --output-delimiter=', ' customers.csv
```

```output
name, city, email
Ada Olsen, Bergen, ada@example.com
Ben Baker, Leeds, ben@example.com
Chen Li, Oslo, chen@example.com
```

## By position

`-c` counts characters. The time in this log always starts at the 12th:

```run
cut -c 12-16 app.log
```

```output
08:01
08:14
```

`cut -c 1-80` shortens long lines to 80 characters. Many versions, this one too, really count bytes:
a letter like é has two of them and can be cut in half.

## A part of a value

`cut` reads what comes through a pipe. The part after the `@`:

```run
echo ada@example.com | cut -d @ -f 2
```

```output
example.com
```

In a script, Bash can do this by itself, without starting a program: `domain=${email#*@}`.

## The last column

`cut` can't count from the end. `awk` can: `$NF` is the last field.

```run
awk -F ';' '{ print $NF }' customers.csv | tail -n 1
```

```output
chen@example.com
```

## Usual mistakes

- **Columns separated by several spaces**, as in the output of `ls -l` or `ps`. For `cut` every single
  space starts a new field, so you get empty ones. Use `awk '{ print $3 }'`, or squeeze the spaces with
  `tr -s ' '` first.
- **`-f 3,1` doesn't change the order.** Fields come out in the order of the file. Use
  `awk -F ';' '{ print $3, $1 }'`.
- **`option requires an argument -- 'd'`**: the separator had no quotes, and the shell took it as its own.
  Write `-d ';'`.
- **The whole line is printed.** It doesn't contain the separator. `-s` leaves such lines out.
- **`the delimiter must be a single character`**: `-d` takes one character only. For anything longer
  use `awk -F ', '`.
- **CSV files with quotes.** In `"Desk, oak",120` there's a comma inside the value, and `cut` counts it.
  Use a program that knows CSV, such as Miller or Python.
