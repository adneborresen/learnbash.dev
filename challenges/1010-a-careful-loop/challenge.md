---
id: a-careful-loop
title: A careful loop
module: many-files
concept: "Reading file names in a loop, one at a time"
introduces: ["read -d"]
reuses: ["while read", "xargs -0", find, "$1", quoted variables, mv, "${ %}"]
check: state
edit: [fix-endings.sh]
---

## Story

Customers still write letters, and the shop types them in. Until last week this was done on an old
computer that saved every file with the ending `.TXT`, in capitals. To Linux, that isn't the same as
`.txt`, and the program that searches the letters only knows `.txt`.

Thulani has written `~/fix-endings.sh` to rename them all. It worked for his three test files. With the
real letters it prints one error after the other.

## Goal

Repair `~/fix-endings.sh`. `./fix-endings.sh FOLDER` must rename every file that ends in `.TXT`, in the
folder and all the folders below it, so that it ends in `.txt`. For example, `broken mugs.TXT` becomes
`broken mugs.txt`.

It has to cope with **any name**, of a letter or of a folder: with spaces, even at the beginning, with a
backslash, and with a line break in the middle. (There is one in `~/letters`. Somebody had copied a
subject of two lines and pasted it as the name.) All other files stay as they are. What the script prints
is up to you.

Run `./fix-endings.sh ~/letters` first to see the errors. It doesn't matter how many of these letters
you rename while you try things out. The check brings its own.

## Hint 1

`for letter in $(find …)` splits the list at every space, so one name becomes several. You know a loop
that takes in one line at a time and leaves spaces alone. But a name with a line break in it would still
fall into two pieces. What did you put between the names when you handed them to `xargs`?

## Hint 2

`find … -print0` ends each name with a null byte, and `read` can use that as well: with `-d ''`, it reads
up to the next null byte and not up to the end of the line. Send the names through a pipe into a
`while` loop, and keep the `IFS=` and the `-r` that you know from reading lines.

## Hint 3

Only the first line of the loop has to change. It becomes two:

```sh
find "$1" -type f -name '*.TXT' -print0 |
  while IFS= read -r -d '' letter; do
```

There has to be a space between `-d` and `''`.

## Explanation

In a terminal, a list of names is one per line, and that looks clear enough. A script can't rely on it,
because a file name may contain spaces, quotes, backslashes and even line breaks. This loop gets every
name in one piece:

```sh
find "$1" -type f -name '*.TXT' -print0 |
  while IFS= read -r -d '' letter; do
    mv "$letter" "${letter%.TXT}.txt"
    echo "Renamed: $letter"
  done
```

Each part prevents one kind of accident:

| Part | Without it |
|---|---|
| `-print0` and `-d ''` | a line break splits a name in two |
| `IFS=` | spaces at the beginning or the end are lost, here those of a folder called `"  spring"` |
| `-r` | backslashes disappear |
| `"$letter"` in quotes | the name is split at its spaces after all |

`-d` names the character where `read` stops, normally the end of the line. An empty text stands for the
null byte. Don't write `-d''` without the space. The quotes vanish, `read` takes the next word for its
option, and the loop does something quite different.

You now have three ways to do something with what `find` finds:

- **`-exec … {} +`** for a single command.
- **`-print0 | xargs -0`** if the names come through a pipe.
- **this loop** if there is more to do for each file: several commands, an `if`, or a new name made from
  the old one, as here.

One trap remains. The loop is part of a pipeline, so it runs in a separate copy of the shell. If you count
the files in a variable there, the variable is back to its old value after `done`. When you need it
afterwards, turn the line around: `while IFS= read -r -d '' letter; do …; done < <(find … -print0)`.
