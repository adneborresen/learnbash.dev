---
id: replace-in-place
title: Replace in a value
module: data-in-bash
concept: "Replacing text inside a variable"
introduces: ["${ //}"]
reuses: ["${ :-}", "$1", tr, "sed s", echo, quoted variables]
check: state
edit: [link.sh]
---

## Story

In Thursday's newsletter, a picture of a garden table led to an error page. The photo is called
`garden table oak.jpg`, and mail programs take the first space for the end of a link. So 3,000
customers were sent to `https://shop.example/photos/garden`.

In a web address, a space has to be written as `%20`. Beatriz makes the links with `~/link.sh`, and the
script doesn't know that.

## Goal

Change `~/link.sh` so that every space in the link becomes `%20`:

```sh
./link.sh "garden table oak.jpg"
```

must print exactly

```
Photo: garden table oak.jpg
Link: https://shop.example/photos/garden%20table%20oak.jpg
```

- The first line shows the name as it is. It is right already.
- Two spaces in a row become `%20%20`.
- A name without spaces, such as `vase.jpg`, stays unchanged in both lines.

## Hint 1

`tr " " "%20"` looks like the answer, but `tr` only swaps one character for one other character. Try it:
you get `garden%table%oak.jpg`. You need something that puts three characters in the place of one.
`sed` could do it. Bash can, too, while it fills in a variable.

## Hint 2

`${name/old/new}` is the value of `name` with the first `old` replaced by `new`. With a second slash
after the name, `${name//old/new}`, all of them are replaced. As with `##`, the doubled sign is the
thorough one.

## Hint 3

Between the slashes, the old text is a single space:

```sh
echo "Link: https://shop.example/photos/${1// /%20}"
```

The line above it stays as it is. Try the script with the garden table and with `vase.jpg`.

## Explanation

**`${name//old/new}`** gives you the value with every `old` replaced by `new`. The variable itself
doesn't change. That's why the script can still print the real name.

| With `name="garden table oak.jpg"` | Result |
|---|---|
| `${name/ /%20}` | `garden%20table oak.jpg` |
| `${name// /%20}` | `garden%20table%20oak.jpg` |
| `${name// /}` | `gardentableoak.jpg` |

With nothing after the last slash, the text is removed.

A single slash is the usual mistake. It works for `oak table.jpg` and fails for the first name with two
spaces. `sed 's/ /%20/'` without the `g` has the same trap.

The old text is a **pattern**, as in file names. `${phone//[!0-9]/}` removes everything that isn't a
digit. If you mean a real `*`, `?` or `[`, put a backslash in front of it. The same goes for a slash:
`${date//\//-}` turns `24/03/2027` into `24-03-2027`.

One character is special in the new text: in Bash 5.2 and later, `&` stands for what was found, as it
does in `sed`. For a real `&`, write `\&`.

Three tools can replace text. Which one fits?

| Tool | Good for |
|---|---|
| `${name//old/new}` | a value that is already in a variable |
| `tr` | single characters, in files and pipes |
| `sed` | whole files, and patterns that are more complicated |

Bash does the first one itself, without starting a program. In a loop over many names, you notice the
difference.
