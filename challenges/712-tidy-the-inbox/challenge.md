---
id: tidy-the-inbox
title: "Review: tidy the inbox"
module: loops-functions
concept: "Review: a loop that sorts files and loses none"
introduces: []
reuses: [for over files, while, case, continue, functions, local, "done >", "${ %}", "$(( ))", "[ ]", mv, quoted variables, "#!", chmod]
check: state
edit: [tidy.sh]
---

## Story

Everything that is scanned or photographed in the shop lands in `~/inbox`. On Fridays Henrik moves
the documents and the pictures to where they belong. Last week two suppliers had each sent an
`invoice.pdf`. The second replaced the first, and nobody noticed until the reminder came.

## Goal

Write `~/tidy.sh`, so that `./tidy.sh` tidies up `~/inbox`:

| The name ends in | The file |
|---|---|
| `.pdf` | moves to `~/documents` |
| `.jpg` or `.png` | moves to `~/pictures` |
| anything else | stays in `~/inbox` |

- **No file is ever replaced.** If the name is taken in the new folder, the file gets a number in
  front of its ending: `invoice.pdf` becomes `invoice-2.pdf`. If that is taken as well, it becomes
  `invoice-3.pdf`, and so on.
- **`~/moved.txt`** says what was moved in this run, one line per file, in any order:
  `invoice.pdf -> documents/invoice-3.pdf`. Lines from earlier runs are gone.
- **On the screen** there is only one line, with the number of files: `Moved: 4`
- With nothing to move, the script prints `Moved: 0`, without any error message.

The names can contain spaces. To try your script more than once, run `./fill-inbox.sh`: it puts all
three folders back to how they are now.

## Hint 1

Begin small: a loop that only prints which file would go where. When that is right for all files,
also those with spaces and those that stay, let it move them. Leave the clashes for later.

## Hint 2

Finding a free name is a task of its own, with its own loop: as long as the name is taken, try the
next number. Every new name is made from the original one, not from the last attempt. If the task has
a name and gets what it needs, you only write it once for all kinds of files.

## Hint 3

Test what usually goes wrong: a name that is taken twice, a name with spaces, a second run right
after the first, and an empty inbox. Compare the number on the screen with the lines in
`~/moved.txt`. If the number is always 0, ask yourself in which shell your loop is counting.

## Explanation

This script has the shape of many useful ones: go through everything, decide for each thing, do it,
write down what happened, and sum up. Every step is something you have practised in this part.

The heart of it is the search for a free name:

```sh
new=$file
number=2
while [ -e ~/"$folder/$new" ]; do
  new=${file%"$ending"}-$number$ending
  number=$((number + 1))
done
```

A single `if` isn't enough. It would call every second invoice `invoice-2.pdf`, and the third would
replace it. The loop asks again for every new name, until one is free. `[ -e … ]` is true for
anything that exists, so a folder in the way counts, too.

Three places where such scripts lose files or facts:

- **`mv` doesn't ask.** It replaces a file of the same name without a word. `mv -n` avoids that, but
  then the file stays where it is, and your list says it was moved.
- **The number after the ending**, as in `invoice.pdf-2`. Nothing is lost, but no program recognises
  the file as a PDF any more.
- **A pipe behind the loop.** With `done | sort > ~/moved.txt`, the loop counts in a shell of its own,
  and `Moved:` always says 0. With `done > ~/moved.txt`, the count is still there.

An empty inbox needs no special case here. The pattern `*` stays as it is, no ending fits it, and the
last branch of `case` skips it. It's good to know why that works, because in another script it
might not.

Two people who tidy up at the same moment could still find the same free name. That's rare, but for a
script that runs on a server it matters. Part 9 shows how to make sure that only one runs at a time.
