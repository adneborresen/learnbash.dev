---
title: wc
description: Counts the lines, words and characters of a file or of a command's output.
category: Reading files
keywords: [count lines, count words, number of lines, word count, count characters, count files, count lines of code, count lines in all files, line count without filename]
usage: wc [OPTION]... [FILE]...
options:
  - flags: ["-l", "--lines"]
    text: Count lines.
  - flags: ["-w", "--words"]
    text: Count words, that is, pieces of text separated by spaces or line ends.
  - flags: ["-c", "--bytes"]
    text: Count bytes, which is the size of the file.
  - flags: ["-m", "--chars"]
    text: Count characters. A letter with an accent is one character but two or more bytes.
  - flags: ["-L", "--max-line-length"]
    text: Show the length of the longest line.
  - flags: ["--total"]
    arg: WHEN
    text: "Choose when the line with the total appears: auto, always, only or never."
related: [commands/grep, commands/uniq, commands/ls, syntax/pipe, guides/characters-and-bytes]
exercises: [count-the-lines, how-many-errors, lines-in-total]
setup: |
  mkdir -p orders
  printf '1001 lamp\n1002 chair\n1003 lamp\n' > orders/may.txt
  printf '1004 desk\n' > orders/june.txt
  printf 'caf\303\251\n' > name.txt
  printf 'first\nsecond\nthird' > unfinished.txt
---

## Count lines

```run
wc -l orders/may.txt
```

```output
3 orders/may.txt
```

With several files you also get the total:

```run
wc -l orders/*.txt
```

```output
 1 orders/june.txt
 3 orders/may.txt
 4 total
```

## Count what a command prints

After a pipe there is no file name, only the number:

```run
grep lamp orders/may.txt | wc -l
ls orders | wc -l
```

```output
2
2
```

`ls | wc -l` is a quick way to count the files in a folder. Folders are
counted too, hidden files aren't.

All files of a kind, also in the folders below, for example the lines of a program:

```run
find . -name '*.txt' -exec cat {} + | wc -l
```

```output
7
```

`cat` puts them one after the other, so you get one number for all.

## Lines, words and bytes

Without options, `wc` prints all three, in this order:

```run
wc orders/may.txt
```

```output
 3  6 31 orders/may.txt
```

Bytes and characters are not always the same. The word in this file is `café`, and the `é` takes two bytes.
The end of the line counts as well:

```run
wc -c name.txt
wc -m name.txt
```

```output
6 name.txt
5 name.txt
```

## Only the number, in a script

Let the shell open the file with `<`. Then `wc` doesn't know its name and can't print it:

```run
count=$(wc -l < orders/may.txt)
echo "$count orders in May"
```

```output
3 orders in May
```

## One line too few

`wc -l` counts line ends. If the last line isn't finished with one, it isn't counted. `grep -c ''` counts it:

```run
wc -l < unfinished.txt
grep -c '' unfinished.txt
```

```output
2
3
```

## Usual mistakes

- **`-c` doesn't mean "characters".** It counts bytes. Use `-m` for characters.
- **Spaces in front of the number.** On macOS, `wc -l < file` prints some. In calculations they do no harm; to
  compare as text, remove them with `tr -d ' '`.
- **`wc: lamp: No such file or directory`.** `wc` can't count one particular word: in `wc -w lamp may.txt`, `lamp` is
  taken for a file. Print each match on its own line and count those: `grep -o lamp may.txt | wc -l`.
