---
title: xxd
description: Shows a file byte by byte as hexadecimal numbers, and turns such numbers back into a file.
category: Reading files
keywords: [hex dump, hexdump, view bytes, binary file, hexadecimal, hex to text, text to hex, invisible characters]
usage: xxd [OPTION]... [FILE]
options:
  - flags: ["-l"]
    arg: NUM
    text: Stop after NUM bytes.
  - flags: ["-s"]
    arg: NUM
    text: Skip the first NUM bytes.
  - flags: ["-c"]
    arg: NUM
    text: Show NUM bytes per line; the default is 16.
  - flags: ["-g"]
    arg: NUM
    text: Put a space after every NUM bytes; the default is 2.
  - flags: ["-p"]
    text: Print only the hexadecimal digits, without positions and text.
  - flags: ["-r"]
    text: Turn a hex dump back into bytes. With -p, read plain digits.
  - flags: ["-i"]
    text: Print the bytes as a list for a C program.
related: [commands/strings, commands/cat, commands/cmp, commands/base64, errors/null-byte, guides/characters-and-bytes]
exercises: []
setup: |
  printf 'port=80\r\nmode=live\r\n' > shop.conf
  printf '\211PNG\r\n\032\n\000\000\000\rIHDR\000\000\002\200' > logo.jpg
  printf '\357\273\277sku,price\n' > prices.csv
---

## Look at the bytes

```run
xxd shop.conf
```

```output
00000000: 706f 7274 3d38 300d 0a6d 6f64 653d 6c69  port=80..mode=li
00000010: 7665 0d0a                                ve..
```

Each line has three parts: the position (also hexadecimal), 16 bytes with two digits each, and the same
bytes as text. Bytes that aren't printable appear as a dot. `-g 1` puts a space between all bytes, which is
easier to count.

Here you can see `0d0a` at the end of each line. That is how Windows ends lines; Linux uses only `0a`. The
extra `0d` is a common reason why a script or a setting fails although it looks right.

Bytes worth knowing:

| Hex | Is |
|---|---|
| `0a` | the end of a line (`\n`) |
| `0d` | a carriage return (`\r`), from Windows files |
| `09`, `20` | a tab, a space |
| `00` | a null byte, which text files don't contain |
| `c2a0` | a no-break space, often copied from a web page |
| `efbbbf` | a byte order mark, sometimes put at the start of a file by Windows programs |

## What kind of file is it?

Many formats start with fixed bytes. `-l` limits the output:

```run
xxd -l 16 logo.jpg
xxd -l 16 prices.csv
```

```output
00000000: 8950 4e47 0d0a 1a0a 0000 000d 4948 4452  .PNG........IHDR
00000000: efbb bf73 6b75 2c70 7269 6365 0a         ...sku,price.
```

The first is a PNG picture, although its name says JPEG. A JPEG starts with `ffd8`, a ZIP file with `504b`
(`PK`). The second file begins with a byte order mark, so a program that looks for a column called `sku` may
not find it.

The command `file` knows hundreds of such beginnings: `file logo.jpg` prints the kind in words. It isn't on this
machine, but on many others.

## Text to hex and back

`-p` prints only the digits, `-r -p` turns digits into bytes:

```run
printf 'Hello' | xxd -p
echo 48656c6c6f0a | xxd -r -p
```

```output
48656c6c6f
Hello
```

Use `printf` here: `echo Hello | xxd -p` also shows the `0a` that `echo` adds.

## Change a byte

Make a dump, change its hexadecimal part and convert it back. In a PNG file, the width of the picture starts at
byte 16. This changes it from 640 (`0280`) to 320 (`0140`), in a file with only the beginning of a picture (a
complete one also contains checksums, which would have to match):

```run
xxd logo.jpg | sed 's/0280/0140/' | xxd -r > narrow.jpg
xxd -s 16 logo.jpg
xxd -s 16 narrow.jpg
```

```output
00000010: 0000 0280                                ....
00000010: 0000 0140                                ...@
```

You can also save the dump, change it in an editor and convert that file. Changes in the text column on the
right have no effect. Always write the result to a new file.

## Usual mistakes

- **`command not found`.** `xxd` comes with Vim. `od -A x -t x1z FILE` shows nearly the same and is part of
  practically every Linux system; `hexdump -C FILE` is another one that is often installed.
- **An option doesn't exist.** The version on this machine is the short one from BusyBox. The usual one also
  has `-b`, which shows the bits, and `-u` for capital letters.
- **`xxd file.txt | grep word` finds nothing.** The word may be split over two lines. Search the file itself
  with `grep`, or use `strings`.
