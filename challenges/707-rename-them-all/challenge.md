---
id: rename-them-all
title: Rename them all
module: loops-functions
concept: "Cutting the end off a value to make a new name"
introduces: ["${ %}"]
reuses: [for over files, mv, quoted variables, cd, ls]
check: state
---

## Story

The till saves one file with sales figures per month, and it calls all of them something with
`.txt`. The tax adviser's program only opens files that end in `.csv`, although the contents are
just right. There are three years of them in `~/sales`, 36 files. Katarzyna tried
`mv *.txt *.csv`, but `mv` can't rename many files at once.

## Goal

In `~/sales`, rename every file whose name ends in `.txt`, so that it ends in `.csv` instead. The rest
of the name stays the same:

| Now | Then |
|---|---|
| `till 2024-01.txt` | `till 2024-01.csv` |
| `till 2025-06.txt.new.txt` | `till 2025-06.txt.new.csv` |

Don't change the contents. The other files in the folder keep their names.

You don't need a script for a job you only do once. Type the loop at the prompt. If the names get
into a mess, press **Reset** and start again.

## Hint 1

`mv` renames one file at a time, so it has to run once for each. A loop gives you the old name in a
variable. The new name is the same without `.txt` at its end, and with `.csv` there instead. How do
you get a value without its last few characters?

## Hint 2

`${name%END}` is the value of `name` without END, if the value ends with it. Try it:

```sh
photo="blue mug.jpeg"
echo "${photo%.jpeg}.jpg"
```

At the prompt you can write a loop on one line, with `;` in place of the line ends:
`for photo in *.jpeg; do …; done`.

## Hint 3

Go to the folder and look first at what would happen. With `echo`, `mv` isn't run yet:

```sh
cd ~/sales
for file in *.txt; do echo mv "$file" "${file%.txt}.csv"; done
```

If the list looks right, press the up arrow key, remove the `echo` and press Enter.

## Explanation

**`${file%.txt}`** is the value of `file` with `.txt` taken off its end. The `%` stands for "without
this at the end":

| `file` | `${file%.txt}` | `${file%.txt}.csv` |
|---|---|---|
| `till 2024-01.txt` | `till 2024-01` | `till 2024-01.csv` |
| `till 2025-06.txt.new.txt` | `till 2025-06.txt.new` | `till 2025-06.txt.new.csv` |
| `photo.jpg` | `photo.jpg` | `photo.jpg.csv` |

It only looks at the end of the value. If that doesn't fit, as in the last row, nothing is taken
off. The variable itself doesn't change: `${file%.txt}` only gives you a shorter copy.

The braces are needed. In `"$file%.txt"`, Bash fills in `$file`, and `%.txt` is ordinary text behind
it.

Why doesn't `mv *.txt *.csv` work? Bash replaces both patterns before `mv` starts. `*.txt` becomes 36
names. `*.csv` fits nothing, so it stays as it is. `mv` only sees a long list of names. It believes
that the last one is a folder to move the others into, and complains:
`target '*.csv': No such file or directory`.

Typical accidents with loops like this one:

- `mv "$file" "$file.csv"` gives `till 2024-01.txt.csv`: the old ending is still there.
- `for file in *` also gets the files that have nothing to do with it.
- If a file with the new name already exists, `mv` replaces it without asking. `mv -n` doesn't, and
  leaves the old file where it is.

That's why a first run with `echo` is worth the few seconds. After `mv` there is no way back.

After `%` there can also be a pattern: `${file%.*}` takes off the last dot and everything behind it,
whatever the ending is.
