---
id: just-the-match
title: Just the match
module: regex-sed-awk
concept: "Printing only the part that fits the pattern"
introduces: ["grep -o"]
reuses: [quantifiers, "[0-9]", "grep -E", "sort -u", "|", ">", quoting]
check: state
---

## Story

Olena is building a new front page for the shop. The photos from the old one move with it, and she needs
a list of their names. The old page is in `~/page.html`. It has several photos on some lines, in the
middle of all the other text that makes up a web page.

## Goal

Save the names of all `.jpg` photos in `~/page.html` to `~/photos.txt`, for example `blue-mug.jpg`:

- **only the name**, without the folder in front of it or anything else from the line
- one name per line, each of them **once**, in any order

A photo's name has only small letters, digits and dashes before the `.jpg`. Start with
`cat ~/page.html`, to see what you are dealing with.

## Hint 1

Describe a photo's name with a pattern and let `grep` search for it. It prints complete lines, but look
at the colours: the names are marked. So `grep` knows exactly where they are. It only prints too much.

## Hint 2

`grep -o` prints nothing but the part that fits the pattern, and every match gets a line of its own.

The name has at least one character out of `[a-z0-9-]`, and `.jpg` follows. A dot in a pattern is any
character. `\.` is a real dot.

## Hint 3

This prints all the names, some of them several times:

```sh
grep -oE '[a-z0-9-]+\.jpg' ~/page.html
```

You know a command that sorts lines and keeps each one once. Put it behind a pipe, and save its output
to `~/photos.txt`.

## Explanation

**`grep -o`** (for "only matching") prints the part that fits instead of the whole line. If the pattern
fits three times on a line, you get three lines.

Without `-o`, a rough pattern will do. `grep jpg` finds every line with a photo in it. With `-o`, the
pattern decides where each result begins and where it ends:

| Pattern, with `-E` | Prints |
|---|---|
| `jpg` | `jpg` and nothing else, again and again |
| `[a-z0-9-]+\.jpg` | `blue-mug.jpg` |
| `[a-z0-9/-]+\.jpg` | `/photos/small/blue-mug.jpg`, with the folders |
| `[a-z0-9-]*\.jpg` | the names, and also the lone `.jpg` in the note at the bottom of the page |
| `[a-z0-9-]+.jpg` | the names, and also `type=jpg`, because the dot fits the `=` |

A dash between two characters makes a range. At the end of the square brackets, as here, it is just a
dash.

A match begins **as early** on the line as it can. That's why you get `blue-mug.jpg` and not `g.jpg`. From
there, it takes **as much as it can**, and with "any text" that becomes a trap:

```
$ echo 'src="mug.jpg" alt="A mug"' | grep -o '".*"'
"mug.jpg" alt="A mug"
$ echo 'src="mug.jpg" alt="A mug"' | grep -o '"[^"]*"'
"mug.jpg"
"A mug"
```

`".*"` reaches from the first quote on the line to the last. `"[^"]*"` says it better: a quote, any
number of characters that aren't quotes, a quote.

`-o` is also the way to count words instead of lines. `grep jpg page.html | wc -l` counts a line with
three photos once. `grep -o jpg page.html | wc -l` counts all three.

A pattern knows nothing about web pages. It finds a name in a note just as well as in a picture. For a
list like this one, that's good enough. A program that has to understand a web page needs a real HTML
reader.
