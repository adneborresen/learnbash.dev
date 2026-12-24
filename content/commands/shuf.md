---
title: shuf
description: Puts lines in random order, or picks some of them - or some numbers - at random.
category: Working with text
keywords: [random line, shuffle, random number, random sample, pick a winner, dice, random line from a file]
usage: shuf [OPTION]... [FILE]
options:
  - flags: ["-n", "--head-count"]
    arg: NUM
    text: Print at most this many lines.
  - flags: ["-i", "--input-range"]
    arg: LOW-HIGH
    text: Use the whole numbers from LOW to HIGH instead of lines from a file.
  - flags: ["-e", "--echo"]
    text: Use the arguments themselves as the lines.
  - flags: ["-r", "--repeat"]
    text: Allow the same line to be picked more than once.
  - flags: ["-o", "--output"]
    arg: FILE
    text: Write the result to this file. It may be the file that is read.
  - flags: ["--random-source"]
    arg: FILE
    text: Take the randomness from this file, to get the same order again.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines.
related: [commands/sort, commands/seq, syntax/random, commands/head]
exercises: []
setup: |
  printf '%s\n' Ada Ben Chen Dora Emil > names.txt
  seq 1000 > seed.txt
---

## Shuffle lines

```run
shuf names.txt
```

One possible result:

```
Dora
Ben
Ada
Chen
Emil
```

Run it again, and the order is different. The file stays as it was. `shuf -o names.txt names.txt` changes
the file itself.

## Pick some at random

`-n` says how many. One winner, for example:

```run
shuf -n 1 names.txt
```

`shuf` doesn't pick a line twice. To get a random sample of a large log, with the lines in their original
order, number them first and sort again:

```sh
cat -n access.log | shuf -n 100 | sort -n | cut -f 2-
```

## Random numbers

`-i` uses a range of numbers instead of a file. A roll of the dice, and six different numbers from 1 to
49:

```run
shuf -i 1-6 -n 1
shuf -i 1-49 -n 6 | sort -n | paste -sd ' '
```

With `-r` the same number may come again. Five rolls of the dice are `shuf -r -i 1-6 -n 5`.

In a script, Bash's own `$RANDOM` is enough for simple cases. For passwords and keys use neither, but
`/dev/urandom` or `openssl rand`.

## Pick from a few words

```run
side=$(shuf -n 1 -e heads tails)
echo "It's $side."
```

```output
It's ….
```

## The same order again

For a test it helps to get the same "random" result every time. `--random-source` takes a file; the same
file gives the same order:

```run
shuf --random-source=seed.txt names.txt
```

```output
Emil
Chen
Ada
Dora
Ben
```

With a small file and a long list, it stops with `end of file`: the source must be large enough.

## Usual mistakes

- **`shuf -n 5 -i 1-3` prints only three numbers.** Without `-r`, each comes once.
- **`shuf file > file` leaves an empty file.** Use `shuf -o file file`.
- **The command doesn't exist on a Mac.** It belongs to GNU coreutils, which Homebrew installs under the
  name `gshuf`.
