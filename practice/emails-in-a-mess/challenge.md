---
id: emails-in-a-mess
title: Addresses in a mess
kind: drill
level: Medium
topics: [regex, search]
check: state
other_ways:
  order-of-the-notes: "With `-i`, `grep` ignores case and the pattern gets shorter. `awk` does the last two steps in one: it prints an address in lower case, but only the first time it comes up. The addresses stay in the order of the notes."
---

## Task

`~/notes` holds years of notes about suppliers and customers, some of them in folders of their own.
Email addresses are scattered all over the text.

Make `~/addresses.txt`: every address that occurs in the notes **once**, one per line, in lower
case. The order doesn't matter. It should look like this:

```
info@example.com
new.orders+uk@mail.example.org
```

- An address is made of letters, digits and the characters `.`, `_`, `+` and `-`, with an `@` in the
  middle. The part after the `@` has at least one dot and ends with a letter. Anything around it,
  such as a bracket or the full stop at the end of a sentence, isn't part of it.
- `Info@Example.com` and `info@example.com` are the same address.
- Leave the notes as they are.

## Hint 1

Three steps: print only the matches, not whole lines or file names; make them comparable; keep each
one once. Start with the pattern, and look at what it finds before you save anything.

## Hint 2

`grep` searches a folder with `-r`, prints only the matching text with `-o`, leaves out the file
names with `-h` and understands `+` with `-E`. In the pattern, describe three pieces: the characters
before the `@`, the characters after it, and at the end a dot followed only by letters. Then use
`tr` for the capitals and `sort` for the repeats.

## Explanation

```sh
grep -rhoE '[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+\.[A-Za-z]+' ~/notes | tr 'A-Z' 'a-z' | sort -u > ~/addresses.txt
```

`grep -o` prints each match on a line of its own, also when a line has two of them. `-r` goes
through all folders, and `-h` leaves out the file names that `grep` otherwise puts in front when it
reads several files.

The end of the pattern does the delicate work. `[A-Za-z0-9.-]+` alone would also take the full stop
in `write to sam@example.com.`, because a full stop is one of the characters in the list. The last
piece, `\.[A-Za-z]+`, says that the match ends with a dot *and at least one letter*, so `grep` has
to leave the final full stop out.

The usual mistakes:

- `\w+@\w+\.\w+`: `\w` is a letter, a digit or `_`. It cuts `new.orders+uk@mail.example.org` down to
  `uk@mail.example`, and the result looks like a real address.
- `sort -u` before `tr`: `Info@…` and `info@…` are still different then, and both stay.

Another way is to put all notes into one stream first: `find … -exec cat {} + | tr … | grep -oE …`.
It has a trap of its own. When the last line of a file has no newline at its end, `cat` puts the
first line of the next file directly behind it, and two words become one: an address that ends in
`examplePlease`. `grep -r` reads every file by itself, so this can't happen there.
