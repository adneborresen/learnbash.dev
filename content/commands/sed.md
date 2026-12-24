---
title: sed
description: Changes text as it passes through - replaces words, deletes lines, or edits a file in place.
category: Working with text
keywords: [find and replace, replace text in file, search and replace, delete line, edit file from a script, insert line, stream editor, replace in place, edit in place]
usage: sed [OPTION]... SCRIPT [FILE]...
options:
  - flags: ["-i", "--in-place"]
    text: Change the file itself instead of printing the result. Without a suffix such as .bak, no copy of the original is kept.
  - flags: ["-i.bak"]
    text: Change the file itself, and keep the original with .bak at the end of its name. Any other ending works as well.
  - flags: ["-n", "--quiet", "--silent"]
    text: Print only the lines the script asks for, with p.
  - flags: ["-E", "-r", "--regexp-extended"]
    text: Use extended regular expressions, where + ? | ( ) { } have a special meaning.
  - flags: ["-e", "--expression"]
    arg: SCRIPT
    text: Add this to what is done with each line. Can be given several times.
  - flags: ["-f", "--file"]
    arg: FILE
    text: Read the sed commands from this file.
  - flags: ["-s", "--separate"]
    text: Count the lines of each file separately, so that 1 and $ mean the first and last line of every file.
  - flags: ["-u", "--unbuffered"]
    text: Print each line at once, for input that arrives slowly.
  - flags: ["-z", "--null-data"]
    text: Read up to a null byte instead of the end of the line. For ordinary text, that is the whole file at once.
related: [commands/awk, guides/sed-step-by-step, commands/grep, commands/tr, syntax/string-operations, guides/wildcards-and-regular-expressions, guides/which-text-tool]
exercises: [correct-the-label, edit-the-file-itself, only-some-lines, rearrange, between-two-marks, change-it-everywhere, dates-turned-round, mask-the-cards, middle-of-the-file, swap-the-columns]
setup: |
  cat > shop.conf <<'XSETUPX'
  # shop settings
  host = localhost
  port = 8080

  # where the photos are
  photos = /srv/photos/localhost
  debug = on
  XSETUPX
  printf 'red lamp, red desk\nred chair\n' > stock.txt
  printf '04/05/2026 Olsen\n17/05/2026 Baker\n' > visits.txt
---

## Replace text

`s/old/new/` replaces the first match on each line. Add `g` for all of them:

```run
sed 's/red/blue/' stock.txt
sed 's/red/blue/g' stock.txt
```

```output
blue lamp, red desk
blue chair
blue lamp, blue desk
blue chair
```

`sed` prints the result and leaves the file as it was. Put the script in single quotes, so that the
shell doesn't touch it. An `I` at the end ignores upper and lower case: `s/red/blue/gI`.

## Change the file itself

First look at the result without `-i`. Then add it. With a suffix, `sed` keeps the original under
that name:

```run
sed -i.bak 's/debug = on/debug = off/' shop.conf
diff shop.conf.bak shop.conf
```

```output
7c7
< debug = on
---
> debug = off
```

`-i` alone keeps no copy, and there is no undo. On a Mac, `-i` always needs a suffix, which may be
empty: `sed -i '' 's/…/…/' FILE`. `sed -i.bak` works on both.

## Paths and other slashes

Almost any character can take the place of the `/`. With `|`, paths need no backslashes:

```run
sed 's|/srv/photos|/mnt/photos|' shop.conf | grep photos
```

```output
# where the photos are
photos = /mnt/photos/localhost
```

## Delete lines

`d` deletes. In front of it goes a line number, or a pattern between slashes:

```run
sed '/^#/d; /^$/d' shop.conf
```

```output
host = localhost
port = 8080
photos = /srv/photos/localhost
debug = off
```

That removes the comments and the empty lines; `;` separates two commands. More to delete:

| Script | Deletes |
|---|---|
| `1d` | the first line, such as a header |
| `$d` | the last line |
| `2,5d` | lines 2 to 5 |
| `/debug/d` | every line that contains `debug` |
| `/debug/!d` | every line that doesn't |
| `/^# where/,$d` | everything from this line to the end |

## Print only some lines

`-n` prints nothing by itself, and `p` prints the chosen lines:

```run
sed -n '2,3p' shop.conf
```

```output
host = localhost
port = 8080
```

This works with patterns as well: `sed -n '/START/,/END/p'` prints from one marker to the other, both
included. In a large file, `sed -n '100{p;q}'` prints line 100 and stops reading there.

## Change only certain lines

What works in front of `d` and `p` also works in front of `s`. Here only on the line that starts with
`host`, so the path stays as it is:

```run
sed '/^host/s/localhost/shop.example.com/' shop.conf | grep example
```

```output
host = shop.example.com
```

## Reuse what was found

`&` in the replacement stands for the whole match:

```run
echo 'order 1007 and order 1011' | sed 's/[0-9][0-9]*/#&/g'
```

```output
order #1007 and order #1011
```

With `-E`, parentheses remember a part. `\1` is the first part, `\2` the second. This turns dates
round:

```run
sed -E 's|([0-9]+)/([0-9]+)/([0-9]+)|\3-\2-\1|' visits.txt
```

```output
2026-05-04 Olsen
2026-05-17 Baker
```

## Add lines

`a` adds a line after, `i` before, and `c` puts another in its place:

```run
sed '/^port/a timeout = 30' shop.conf | head -n 4
```

```output
# shop settings
host = localhost
port = 8080
timeout = 30
```

`sed '1i # do not edit'` puts a line at the very top, `sed '$a # the end'` at the very end. On a Mac, these
three can't be written on one line.

## Use a variable

Single quotes keep `$` as it is, so use double quotes:

```run
host=web01
sed "s/^host = .*/host = $host/" shop.conf | head -n 2
```

```output
# shop settings
host = web01
```

Characters that mean something to `sed` still do so when they come from a variable: a `/` ends the
pattern, and `&` stands for the match. For paths use `|` as the separator. Don't put text from
strangers into a `sed` script.

## Recipes

These print the result. Add `-i.bak` once it's right.

```sh
# Set a value, whatever it was before
sed 's/^port = .*/port = 9090/' shop.conf
# Turn a line into a comment, and back
sed '/^debug/s/^/# /' shop.conf
sed 's/^# \(debug\)/\1/' shop.conf
# Remove spaces at the end of every line
sed 's/[[:space:]]*$//' notes.txt
# Remove the Windows line endings (\r)
sed 's/\r$//' notes.txt
# Put four spaces in front of every line
sed 's/^/    /' notes.txt
# Remove everything up to the first colon
sed 's/^[^:]*://' notes.txt
# Remove HTML tags
sed 's/<[^>]*>//g' index.html
# The first letter of each word in upper case (also the s in it's)
sed 's/\<./\U&/g' names.txt
```

`\U` is GNU, a Mac doesn't know it.

To change all files of a folder, first look at the lines with `grep -r 'old-shop.example' site`. Then let
`grep -l` find the files that contain the text, and hand their names to `sed`:

```sh
grep -rlZ 'old-shop.example' site | xargs -0 -r sed -i 's/old-shop\.example/shop.example/g'
```

## Usual mistakes

- **`sed 's/a/b/' file > file` leaves an empty file.** The shell empties it before `sed` reads it. Use
  `-i`.
- **`-n` together with `-i`** keeps only the printed lines in the file. The rest is gone.
- **`-iE` isn't `-i -E`.** Everything directly after `-i` is the suffix, so this keeps a copy called `FILEE`,
  and extended patterns stay off. Write `-E -i`.
- **``unterminated `s' command``**: the last separator is missing. It's `s/old/new/`, with three.
- **``unknown option to `s'``**: there's a `/` in the text. Use another separator: `s|old|new|`.
- **`s/\n/ /` changes nothing.** `sed` gets one line at a time, without the end of the line. To join lines,
  use `tr '\n' ' ' < FILE`, or `sed -z 's/\n/ /g'`, which reads the whole file at once (GNU only).
- **A dot matches any character.** `s/1.5/2/` also changes `105`. Write `1\.5`. The same goes for `*`, `[`,
  `^`, `$` and the backslash.
- **`.*` takes as much as it can.** In `"a" and "b"`, the pattern `".*"` matches everything from the first
  quote to the last. Write `"[^"]*"`.
- **`+` and `( )` don't work.** Without `-E`, they are ordinary characters.
- **`sed` never says that nothing matched**: the exit status is 0 all the same. In a script, check with
  `grep -q` first.
