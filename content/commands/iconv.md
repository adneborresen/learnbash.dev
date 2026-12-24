---
title: iconv
description: Converts text between character encodings, such as from Latin-1 or Windows-1252 to UTF-8.
category: Working with text
keywords: [convert encoding, utf-8, latin1, iso-8859-1, windows-1252, strange characters, broken umlauts, accents, file encoding, unicode]
usage: iconv -f FROM -t TO [FILE]...
options:
  - flags: ["-f"]
    arg: ENCODING
    text: "Say which encoding the text has now, such as ISO-8859-1 or WINDOWS-1252."
  - flags: ["-t"]
    arg: ENCODING
    text: "Say which encoding you want, usually UTF-8."
  - flags: ["-c"]
    text: Leave out characters that are invalid.
  - flags: ["-l"]
    text: List the names of encodings. On small systems, the list shows only some of them.
related: [commands/xxd, commands/tr, commands/sed, commands/cat, guides/characters-and-bytes]
exercises: []
setup: |
  printf 'Kr\374ger\nM\374ller\nOlsen\n' > customers-old.txt
  printf 'Kr\303\274ger\nOlsen\n' > customers.txt
---

## Convert a file to UTF-8

An older file shows strange signs instead of accents and umlauts. Say what it is (`-f`, from) and what
you want (`-t`, to), and save the result under a new name:

```run
iconv -f ISO-8859-1 -t UTF-8 customers-old.txt > customers-new.txt
cat customers-new.txt
```

```output
Krüger
Müller
Olsen
```

`iconv` can't write into the file it reads. Check the new one, then replace the old one with `mv`.

## Which encoding is it?

A text file doesn't say. These are the usual candidates:

| Encoding | Where it comes from |
|---|---|
| `UTF-8` | nearly everything today |
| `ISO-8859-1` (Latin-1) | old Linux and Unix files |
| `WINDOWS-1252` | Windows programs; Latin-1 with a few more signs, such as € |
| `UTF-16` | some Windows programs, "Unicode" in Notepad |

`file NAME` makes a guess, if it is installed. Or look at the bytes: in UTF-8, ü consists of two
(`c3 bc`), in Latin-1 of one (`fc`):

```run
head -n 1 customers.txt | xxd
head -n 1 customers-old.txt | xxd
```

```output
00000000: 4b72 c3bc 6765 720a                      Kr..ger.
00000000: 4b72 fc67 6572 0a                        Kr.ger.
```

Then try one, and look at a line where you know what it should say. A wrong choice rarely gives an
error, only wrong letters.

## Find lines that aren't UTF-8

`grep` can tell: `-a` treats the file as text, `-x` compares whole lines, and `-v` prints those that aren't
made of valid characters.

```run
grep -naxv '.*' customers-old.txt | cut -d : -f 1
grep -caxv '.*' customers.txt
```

```output
1
2
0
```

Lines 1 and 2 of the old file aren't valid. In the other file, `-c` counts 0 such lines.

## Many files

```sh
for f in *.txt; do
  iconv -f WINDOWS-1252 -t UTF-8 "$f" > "$f.new" && mv "$f.new" "$f"
done
```

Work on a copy of the folder, and only run it once: files that are converted a second time are
broken.

## On other systems

This small machine has a simple `iconv`. If the text isn't in the encoding you named, it drops the bytes
without a word, and it prints `*` for characters that the new encoding doesn't have. The one on Debian,
Ubuntu and Fedora stops with `illegal input sequence` in both cases. It also has `-o FILE` for the result,
and `-t ASCII//TRANSLIT`, which turns é into e where it can.

## Usual mistakes

- **`Ã¼` instead of `ü`.** The text was UTF-8 already, and something read it as Latin-1. If only one program
  shows it like that, tell it to use UTF-8. If the file itself was converted twice, go back one step:
  `iconv -f UTF-8 -t WINDOWS-1252 FILE`.
- **`iconv … file > file` leaves an empty file.** The shell empties it before `iconv` reads it.
- **Strange signs only at the ends of lines** (`^M`) aren't an encoding problem, but Windows line endings.
  `tr -d '\r'` removes them.
