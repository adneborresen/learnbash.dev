---
title: nl
description: Prints a file with a number in front of each line, in the format you choose.
category: Reading files
keywords: [line numbers, number lines, add line numbers, numbered list]
usage: nl [OPTION]... [FILE]...
options:
  - flags: ["-b", "--body-numbering"]
    arg: STYLE
    text: "Choose which lines get a number: a for all, t for all that are not empty, n for none."
  - flags: ["-w", "--number-width"]
    arg: NUM
    text: Make the column with the numbers this wide; the default is 6.
  - flags: ["-s", "--number-separator"]
    arg: TEXT
    text: Put this text between the number and the line instead of a tab.
  - flags: ["-n", "--number-format"]
    arg: FORMAT
    text: "Align the numbers: ln to the left, rn to the right, rz to the right with leading zeros."
  - flags: ["-v", "--starting-line-number"]
    arg: NUM
    text: Start counting at this number.
  - flags: ["-i", "--line-increment"]
    arg: NUM
    text: Add this much from one line to the next, such as 10 for 10, 20, 30.
related: [commands/cat, commands/less, commands/grep]
exercises: []
setup: |
  printf 'Unpack the parcel\nCheck the delivery note\n\nPut the goods on the shelf\n' > steps.txt
---

## Number the lines

```run
nl steps.txt
```

```output
     1	Unpack the parcel
     2	Check the delivery note

     3	Put the goods on the shelf
```

Empty lines get no number. If the numbers have to match the line numbers in an error message or an editor,
number them all with `-ba`. `cat -n` does the same:

```run
nl -ba steps.txt
```

```output
     1	Unpack the parcel
     2	Check the delivery note
     3
     4	Put the goods on the shelf
```

## Choose the format

`-w` sets the width of the number, `-s` what comes after it:

```run
nl -w 1 -s '. ' steps.txt
```

```output
1. Unpack the parcel
2. Check the delivery note

3. Put the goods on the shelf
```

With `-n rz` the numbers have leading zeros, so that they also sort correctly as text:

```run
grep . steps.txt | nl -n rz -w 3 -s ' ' -v 10 -i 10
```

```output
010 Unpack the parcel
020 Check the delivery note
030 Put the goods on the shelf
```

`grep .` removed the empty line first. `-v` is the first number and `-i` the step.

## Usual mistakes

- **The numbers don't match those of the editor.** `nl` skipped the empty lines. Use `nl -ba` or `cat -n`.
- **`nl` starts at 1 again, or stops numbering, in the middle.** A line that contains only `\:\:\:`, `\:\:`
  or `\:` starts a new section for `nl`. That is rare; `cat -n` doesn't know sections.
- **You only want to know where something is.** `grep -n shelf steps.txt` prints the matching lines with
  their numbers.
