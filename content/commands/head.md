---
title: head
description: Prints the first lines of a file or of a command's output.
category: Reading files
keywords: [first lines, top of file, beginning of file, first 10 lines, limit output]
usage: head [OPTION]... [FILE]...
options:
  - flags: ["-n", "--lines"]
    arg: NUM
    text: Print the first NUM lines instead of 10. With a minus, such as -5, print all but the last 5 lines.
  - flags: ["-c", "--bytes"]
    arg: NUM
    text: Print the first NUM bytes instead of lines.
  - flags: ["-q", "--quiet"]
    text: Don't print the file names when several files are given.
  - flags: ["-v", "--verbose"]
    text: Always print the file name above the lines.
related: [commands/tail, commands/less, commands/sed, syntax/pipe]
exercises: [first-and-last-lines, top-visitor, middle-of-the-file]
setup: |
  mkdir -p exports
  cat > products.csv <<'EOF'
  sku,name,price
  L-01,desk lamp,49
  L-02,floor lamp,129
  C-01,office chair,240
  C-02,stool,55
  T-01,desk,380
  total,5 products,853
  EOF
  printf 'sku,stock\nL-01,4\n' > exports/may.csv
  printf 'sku,stock\nL-01,7\n' > exports/june.csv
---

## The first lines of a file

Without options you get ten lines. `-n` sets another number:

```run
head -n 3 products.csv
```

```output
sku,name,price
L-01,desk lamp,49
L-02,floor lamp,129
```

`head -3 products.csv` means the same.

## The first lines of a command's output

After a pipe, `head` keeps the top of a list. Here `grep` picks the lines with products, `sort` puts the highest
price first, and `head` leaves the two dearest:

```run
grep '^[LCT]-' products.csv | sort -t , -k 3 -nr | head -n 2
```

```output
T-01,desk,380
C-01,office chair,240
```

## Everything but the last lines

With a minus in front of the number, `head` leaves out lines at the end, here the line with the total:

```run
head -n -1 products.csv
```

```output
sku,name,price
L-01,desk lamp,49
L-02,floor lamp,129
C-01,office chair,240
C-02,stool,55
T-01,desk,380
```

To leave out lines at the *start*, such as a header, use `tail -n +2`.

## The first line of several files

With more than one file, `head` prints each name first. `-q` leaves the names out:

```run
head -n 1 exports/*.csv
```

```output
==> exports/june.csv <==
sku,stock

==> exports/may.csv <==
sku,stock
```

## Lines from the middle

Take the first five lines, then the last two of those. `sed` does it in one step:

```run
head -n 5 products.csv | tail -n 2
sed -n '4,5p' products.csv
```

```output
C-01,office chair,240
C-02,stool,55
C-01,office chair,240
C-02,stool,55
```

## Usual mistakes

- **`cannot open '5' for reading`.** In `head 5 products.csv`, the `5` is taken for a file name. The number needs
  its option: `head -n 5 products.csv`.
- **`head file > file` empties the file.** The shell opens it for writing before `head` reads it. Write to a
  new file, then rename that one with `mv`.
- **`illegal line count -- -1` on a Mac.** The `head` of macOS doesn't accept negative numbers. `sed '$d' file`
  leaves out the last line everywhere.
