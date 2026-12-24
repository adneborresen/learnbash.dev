---
title: strings
description: Prints the readable text inside a file that isn't text, such as a program or a photo.
category: Reading files
keywords: [read binary file, text in binary, readable characters, inspect program, find text in executable]
usage: strings [OPTION]... [FILE]...
options:
  - flags: ["-n"]
    arg: NUM
    text: Print only pieces of text with at least NUM characters; the default is 4.
  - flags: ["-t"]
    arg: BASE
    text: Show where each piece starts; BASE is d for decimal, x for hexadecimal or o for octal.
  - flags: ["-f"]
    text: Print the file name in front of each piece of text.
  - flags: ["-a"]
    text: Look at the whole file, not only at some parts of a program. Most versions do that anyway.
related: [commands/xxd, commands/grep, commands/less, howto/work-with-pdfs]
exercises: []
setup: |
  mkdir -p photos
  {
    printf '\377\330\377\341\000\020Exif\000\000MM\000*\000\000'
    printf 'Canon\000EOS 250D\000\0012025:06:01 17:05:12\000'
    printf '\002\003%%~\001\377\332\000\014\003q!\000\021\377\331'
  } > photos/lamp.jpg
  {
    printf '\177ELF\001\001\001\000\000\000\002\003'
    printf 'stock-checker 2.4.1\000/etc/shop/stock.conf\000'
    printf '\001ab\002\003cannot open %%s\012\000\004usage: stock-checker FILE\000'
  } > stock-checker
---

## See the text in a file

A program or a photo consists mostly of bytes that aren't text. `cat` fills the screen with odd characters.
`strings` prints only the readable pieces:

```run
strings stock-checker
```

```output
stock-checker 2.4.1
/etc/shop/stock.conf
cannot open %s
usage: stock-checker FILE
```

That is often enough to learn what a program is, which version, and which files it uses.

A piece counts when it has at least four readable characters in a row. In a large file, chance produces many
of those. Ask for longer ones with `-n`:

```run
strings photos/lamp.jpg
strings -n 8 photos/lamp.jpg
```

```output
Exif
Canon
EOS 250D
2025:06:01 17:05:12
EOS 250D
2025:06:01 17:05:12
```

A photo often says which camera took it and when, and sometimes where. Think of that before you publish one.

## Look for something in particular

The list can be long, so combine it with `grep` or `less`:

```run
strings stock-checker | grep /etc
```

```output
/etc/shop/stock.conf
```

`-t x` also prints where the text starts, counted in bytes from the beginning. `xxd -s` shows that place:

```run
strings -t x stock-checker | grep usage
xxd -s 0x4b -l 16 stock-checker
```

```output
     4b usage: stock-checker FILE
0000004b: 7573 6167 653a 2073 746f 636b 2d63 6865  usage: stock-che
```

## Usual mistakes

- **Text you know is in there doesn't appear.** It may be compressed, or stored with two bytes per letter,
  as Windows programs do. For the second case, GNU `strings` has `-e l`; the version on this machine, from
  BusyBox, doesn't.
- **`command not found`.** On Debian and Ubuntu, `strings` is in the package `binutils`.
- **Running an unknown program to find out what it does.** Look at it with `strings` first: that only reads
  the file.
