---
title: How do I add a line at the top of a file?
description: Put a line, a header or a whole file in front of what is already in a file, with sed or cat, without losing the rest.
category: Files and folders
keywords: [prepend line, insert at beginning of file, add header to csv, insert first line, prepend text to file, add line at start]
related: [commands/sed, commands/cat, howto/add-a-line-once, syntax/redirect-output, syntax/command-group]
exercises: [edit-the-file-itself, group-the-output]
setup: |
  printf 'desk lamp;24.90\nbookend;9.50\n' > prices.csv
  printf '# Prices of the shop\n# in euros\n' > header.txt
---

```run
sed -i '1i item;price' prices.csv
cat prices.csv
```

```output
item;price
desk lamp;24.90
bookend;9.50
```

`1i` means "insert before line 1", and `-i` changes the file itself. Without `-i` you only see the result.

At the end it's easier: `echo 'shelf;49.00' >> prices.csv`. Mind the two `>`: a single one replaces the file.

## Several lines, or another file

Join both to a new file. Then give it the old name:

```run
cat header.txt prices.csv > prices.new && mv prices.new prices.csv
head -n 4 prices.csv
```

```output
# Prices of the shop
# in euros
item;price
desk lamp;24.90
```

`&&` runs `mv` only if `cat` succeeded. This way also works on a Mac, where `sed` doesn't understand `1i` like this.

## The line is in a variable

`sed` would change a backslash in the text. `printf` leaves everything as it is. The braces send the output of both
commands to one file:

```run
line="# Changed on 2026-03-01 by $USER"
{ printf '%s\n' "$line"; cat prices.csv; } > prices.new &&
  mv prices.new prices.csv
head -n 2 prices.csv
```

```output
# Changed on 2026-03-01 by learner
# Prices of the shop
```

## Below a certain line

`a` adds a line after each line that matches the pattern:

```run
sed -i '/^item;/a shelf;49.00' prices.csv
tail -n 4 prices.csv
```

```output
item;price
shelf;49.00
desk lamp;24.90
bookend;9.50
```

## Usual mistakes

- **`cat header.txt prices.csv > prices.csv`** destroys the file: the shell empties it before `cat` reads it. Write
  to a new file first, as above.
- **Nothing happens in an empty file.** There is no line 1 that `sed` could insert something before. Use `echo … >`.
- **Spaces at the beginning are gone.** `sed` skips them. Put a backslash after the `i`: `sed '1i\  text'`.
- **Owner and permissions have changed** after `mv`, because it's a new file. `cat prices.new > prices.csv` instead of
  `mv` writes into the old one and keeps them.
- **The line is there twice** when a script runs twice. See
  [How do I add a line to a file only once?](/howto/add-a-line-once/)
