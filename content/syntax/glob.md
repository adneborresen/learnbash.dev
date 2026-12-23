---
title: "Wildcards: `*`, `?` and `[…]`"
description: Patterns for file names. Bash replaces them with the names of all files that match before the command starts.
category: Variables and expansion
keywords: [glob, globbing, asterisk, star, all files, match file names, question mark, nullglob, globstar, extglob, no matches found]
related: [guides/wildcards-and-regular-expressions, syntax/brace-expansion, commands/find, syntax/for-loop, syntax/shopt]
exercises: [match-one-character, every-file, every-folder-down, only-the-pictures]
setup: |
  mkdir -p photos/2025 empty
  touch lamp1.png lamp2.png lamp10.png desk.png notes.txt .settings
  touch photos/shop.png photos/2025/old.png
---

## Name many files at once

```run
ls *.png
ls lamp?.png
ls lamp[12].png
```

```output
desk.png  lamp1.png  lamp10.png  lamp2.png
lamp1.png  lamp2.png
lamp1.png  lamp2.png
```

| Pattern | Matches |
|---|---|
| `*` | anything, also nothing |
| `?` | exactly one character |
| `[abc]` | one of these characters |
| `[a-z]`, `[0-9]` | one character from this range |
| `[!0-9]` | one character that isn't a digit |

The pattern must fit the whole name. `*.png` means "ends with `.png`", `lamp*` "begins with `lamp`".
`!(*.png)` is everything except the PNG files, after [`shopt -s extglob`](/syntax/shopt/).

## Bash does it, not the command

Bash replaces the pattern with a sorted list of names. `ls` never sees the star. So wildcards work with
every command, and you can look at the result with `echo` before you delete anything:

```run
echo rm lamp*
```

```output
rm lamp1.png lamp10.png lamp2.png
```

The list is sorted as text, so `lamp10` comes before `lamp2`.

## What a star leaves out

- **Hidden files.** `*` doesn't match names that begin with a dot. `.*` does. Before Bash 5.2 it also matches
  `..`, the folder above, which is dangerous with commands such as `chmod -R`. `.[!.]*` avoids that.
- **Folders below.** `*` never matches a `/`. `photos/*.png` looks in `photos`, `*/*.png` in every folder
  here, one level down.

```run
echo .s*
echo */*.png
shopt -s globstar
echo **/*.png
```

```output
.settings
photos/shop.png
desk.png lamp1.png lamp10.png lamp2.png photos/2025/old.png photos/shop.png
```

After `shopt -s globstar`, `**` searches this folder and all folders inside it. For anything more
complicated, use [`find`](/commands/find/).

## When nothing matches

Bash leaves the pattern as it is, and the command gets the star:

```run
ls *.pdf
```

```output
ls: cannot access '*.pdf': No such file or directory
```

In a loop this means one round with a file that doesn't exist. Check for it:

```run
for f in empty/*; do
  [ -e "$f" ] || continue
  echo "working on $f"
done
echo "done"
```

```output
done
```

In a script you can also use `shopt -s nullglob`. Then a pattern without a match disappears. Don't leave it on
at the prompt: `ls *.pdf` becomes `ls`, and lists everything.

Zsh, the usual shell on a Mac, doesn't start such a command at all: `zsh: no matches found: *.pdf`.

## Quotes switch it off

```run
echo "*.png"
dir=photos
echo "$dir"/*.png
```

```output
*.png
photos/shop.png
```

Quote the variable, and leave the wildcard outside. Commands that have patterns of their own need the quotes:
`find . -name '*.png'`.

## Usual mistakes

- **`rm * .png`** with a space deletes every file here, and then looks for a file called `.png`. Use `echo` or `ls`
  first.
- **Wildcards aren't regular expressions.** In `grep`, `*` means "the character before it, any number of
  times". See [the guide](/guides/wildcards-and-regular-expressions/).
- **`{jpg,png}`** isn't a wildcard but [a list](/syntax/brace-expansion/). `*.{jpg,png}` becomes
  `*.jpg *.png`, and an ending without files gives an error.
- **A name that begins with a dash** is taken for an option. `rm ./*` avoids that, because every name then
  begins with `./`.
- **[Argument list too long](/errors/argument-list-too-long/)** appears when a pattern matches very many files.
  Use `find … -delete` or a loop.
