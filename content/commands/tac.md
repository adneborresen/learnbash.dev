---
title: tac
description: Prints a file from the last line to the first.
category: Reading files
keywords: [reverse lines, reverse file, last line first, newest first, cat backwards, upside down]
usage: tac [OPTION]... [FILE]...
options:
  - flags: ["-s", "--separator"]
    arg: TEXT
    text: Split the text at this separator instead of at line ends.
  - flags: ["-b", "--before"]
    text: Treat the separator as the beginning of a piece instead of its end.
  - flags: ["-r", "--regex"]
    text: Take the separator given with -s as a regular expression.
related: [commands/cat, commands/tail, commands/rev, commands/sort]
exercises: []
setup: |
  cat > deliveries.log <<'EOF'
  02 Jun lamp arrived
  03 Jun chair delayed
  05 Jun lamp delayed
  06 Jun chair arrived
  EOF
  printf 'one\ntwo\nthree' > unfinished.txt
---

## Newest first

A log grows at the end. `tac` (`cat` backwards) prints the last line first:

```run
tac deliveries.log
```

```output
06 Jun chair arrived
05 Jun lamp delayed
03 Jun chair delayed
02 Jun lamp arrived
```

The order of the lines changes, not the lines themselves. To turn around the characters of each line, use `rev`.

## The last match

Read from the end and stop at the first match:

```run
tac deliveries.log | grep -m 1 lamp
```

```output
05 Jun lamp delayed
```

In a very long file this is quicker than `grep lamp deliveries.log | tail -n 1`, because the older lines aren't
searched.

## Read lines backwards in a script

```run
tac deliveries.log | while read -r day month item; do
  echo "$item ($day $month)"
done
```

```output
chair arrived (06 Jun)
lamp delayed (05 Jun)
chair delayed (03 Jun)
lamp arrived (02 Jun)
```

## A file without a final line end

If the last line isn't finished with a line end, `tac` glues the next one to it. GNU `sed '$a\'` adds the
missing line end, and changes nothing if there is one:

```run
tac unfinished.txt
sed '$a\' unfinished.txt | tac
```

```output
threetwo
one
three
two
one
```

## Usual mistakes

- **Expecting sorted lines.** `tac` only reverses the order in the file. To sort
  backwards, use `sort -r`.
- **`command not found` on a Mac.** `tail -r file` does the same there.
- **`tac app.log > app.log` empties the file.** The shell opens it for writing before `tac` reads it. Write
  to a new file.
