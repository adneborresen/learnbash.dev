---
title: file
description: Says what a file really contains, such as an image, text or a program, by looking inside instead of at its name.
category: Reading files
keywords: [file type, detect file type, check encoding, mime type, what kind of file, binary or text, wrong extension, architecture of binary]
usage: file [OPTION]... FILE...
options:
  - flags: ["-b", "--brief"]
    text: Leave out the file name in front of the answer.
  - flags: ["-i", "--mime"]
    text: Print the type and the encoding in the form programs use, such as text/plain; charset=utf-8.
  - flags: ["--mime-type"]
    text: Print only the type in the form programs use, such as image/png.
  - flags: ["--mime-encoding"]
    text: Print only the encoding, such as utf-8 or binary.
  - flags: ["-L", "--dereference"]
    text: Look at the file that a symbolic link points to instead of at the link.
  - flags: ["-z", "--uncompress"]
    text: Look inside compressed files as well.
  - flags: ["-f", "--files-from"]
    arg: LIST
    text: Read the names of the files from this list, one per line.
  - flags: ["-s", "--special-files"]
    text: Read a device such as /dev/sda1 as well, to see which file system is on it.
  - flags: ["-k", "--keep-going"]
    text: Show everything that fits, not only the first answer.
related: [commands/xxd, commands/strings, commands/iconv, commands/stat, howto/windows-line-endings]
exercises: []
setup: |
  printf '\211PNG\r\n\032\n\000\000\000\rIHDR\000\000\003\040\000\000\002\130\010\002\000\000\000' > logo.jpg
  printf 'order,total\n1007,89.50\n' > orders.csv
---

## What is this?

```sh
file *
```

```
deploy.sh: Bourne-Again shell script, ASCII text executable
empty.txt: empty
logo.jpg:  PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
site:      directory
terms.txt: Unicode text, UTF-8 text, with CRLF line terminators
```

The name doesn't matter to Linux, and it can be wrong: `logo.jpg` is a PNG image here. `file` reads the beginning of each file
and compares it with a long list of known formats.

It isn't installed on this practice machine, so you can't run these examples here. On nearly every other system it's there. In
small containers, install the package `file`.

## Text: which encoding, which line endings?

If accents look wrong, this shows the reason:

```sh
file old-names.txt new-names.txt
```

```
old-names.txt: ISO-8859 text
new-names.txt: Unicode text, UTF-8 text
```

`ISO-8859 text` is an older encoding. [`iconv`](/commands/iconv/) converts it. `with CRLF line terminators` means that the file
comes from Windows, which breaks scripts: [remove the extra signs](/howto/windows-line-endings/). `ASCII text` is plain English
text without accents, and valid UTF-8 too. For a table with commas, newer versions say `CSV ASCII text` and nothing about the
line endings.

## Programs: do they fit this machine?

```sh
file -b /usr/local/bin/shopctl
uname -m
```

```
ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), statically linked, stripped
x86_64
```

This program was made for ARM processors, so an ordinary PC answers
[cannot execute binary file](/errors/cannot-execute-binary-file/).

## In scripts

`--mime-type` gives short, fixed names. With `-b`, nothing else is printed:

```sh
if [[ $(file -b --mime-type "$upload") == image/* ]]; then
  echo "It's a picture."
fi
```

## Without `file`

Many formats begin with bytes of their own, and `xxd` shows them:

```run
xxd -l 8 logo.jpg
xxd -l 8 orders.csv
```

```output
00000000: 8950 4e47 0d0a 1a0a                      .PNG....
00000000: 6f72 6465 722c 746f                      order,to
```

| At the start | Is |
|---|---|
| `.PNG` | a PNG image |
| `ffd8 ff` | a JPEG image |
| `%PDF` | a PDF document |
| `PK` | a zip archive, also `.docx`, `.xlsx` and `.jar` |
| `1f8b` | compressed with `gzip` |
| `.ELF` | a Linux program |
| `#!` | a script |

## Usual mistakes

- **Trusting it too much.** `file` makes a good guess. Very short texts and unusual formats are sometimes taken for something else.
- **Checking with `if file "$name"`.** The exit status is 0 even if the file doesn't exist. Test that with `[[ -e $name ]]`.
- **`symbolic link to …`** instead of the type: add `-L`.
- **On a Mac**, `-i` means something else. Write `-I`, or `--mime`, which works everywhere.
