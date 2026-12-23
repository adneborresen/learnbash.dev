---
title: cat
description: Prints the contents of files, one after the other.
category: Reading files
keywords: [show file, print file, read file, display file contents, join files, concatenate, merge files, view file contents, see file contents, show content of a file]
usage: cat [OPTION]... [FILE]...
options:
  - flags: ["-n", "--number"]
    text: Number all lines.
  - flags: ["-b", "--number-nonblank"]
    text: Number only the lines that are not empty.
  - flags: ["-s", "--squeeze-blank"]
    text: Print only one empty line where several follow each other.
  - flags: ["-A", "--show-all"]
    text: Show characters you normally can't see, such as tabs (^I), line ends ($) and carriage returns (^M).
  - flags: ["-E", "--show-ends"]
    text: Show a $ at the end of each line, which makes spaces at the end visible.
  - flags: ["-T", "--show-tabs"]
    text: Show tabs as ^I.
  - flags: ["-v", "--show-nonprinting"]
    text: Show control characters in a readable form, such as ^M; tabs and line ends stay as they are.
  - flags: ["-e"]
    text: Show line ends as $ and control characters in a readable form, like -vE.
  - flags: ["-t"]
    text: Show tabs as ^I and control characters in a readable form, like -vT.
related: [commands/less, commands/head, commands/tail, commands/tac, syntax/here-document]
exercises: [read-the-welcome-note, get-your-prompt-back, ask-for-help]
setup: |
  printf 'Open Monday to Friday\n9:00 to 17:00\n' > hours.txt
  printf 'id,total\n1001,49\n1002,120\n' > orders-may.csv
  printf '1003,35\n' > orders-june.csv
  printf 'port=80\r\nmode=live \r\n\tdebug=no\r\n' > shop.conf
---

## Show a file

```run
cat hours.txt
```

```output
Open Monday to Friday
9:00 to 17:00
```

`cat` prints everything at once. For a long file use `less`, which shows one page at a time, or `head` for only
the first lines.

## Join files

With several names, `cat` prints them in that order without a gap. Save the result with `>`:

```run
cat orders-may.csv orders-june.csv > orders.csv
cat orders.csv
```

```output
id,total
1001,49
1002,120
1003,35
```

`>` empties the file on its right before `cat` starts. Never write to a file that you are also reading:
`cat a.csv b.csv > a.csv` loses the contents of `a.csv`. To add to the end of a file, use
`cat b.csv >> a.csv`.

## Number the lines

```run
cat -n orders.csv
```

```output
     1	id,total
     2	1001,49
     3	1002,120
     4	1003,35
```

## See what is invisible

When a file looks right but a program refuses it, `-A` shows tabs, spaces at the end of a line and Windows line
ends:

```run
cat shop.conf
cat -A shop.conf
```

```output
port=80
mode=live
	debug=no
port=80^M$
mode=live ^M$
^Idebug=no^M$
```

`$` is the end of a line. `^M` in front of it means that the file was saved on Windows (`tr -d '\r'` removes
it), and `^I` is a tab. Letters with accents appear as codes such as `M-CM-)`.

## Write a few lines into a file

A here-document sends the lines up to `EOF` to `cat`, and `>` saves them:

```run
cat > notice.txt <<'EOF'
Closed on 1 May.
Orders are sent on 2 May.
EOF
cat notice.txt
```

```output
Closed on 1 May.
Orders are sent on 2 May.
```

## Usual mistakes

- **Nothing happens and there's no prompt.** Without a file name, `cat` repeats what you type. Press
  Ctrl+C.
- **`Is a directory`.** `cat` reads files. `ls` shows what is in a folder.
- **Strange characters on the screen.** The file isn't text, but a picture or a program. If the terminal
  stays garbled, type `reset` and press Enter. `xxd NAME | head` shows the first bytes instead.
- **`cat app.log | grep ERROR`** works, but `grep ERROR app.log` does the same with one program less.
