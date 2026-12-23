---
id: every-file
title: For every file
module: loops-functions
concept: "A loop over the files that match a pattern"
introduces: [for over files]
reuses: [for, "*", ">>", quoted variables, "[ ]", if, echo]
check: state
edit: [add-returns.sh]
---

## Story

From this week on, every product text must end with the line `Free returns within 30 days.` The new
texts arrive in `~/new-products`. Jonas tried what seemed obvious in `~/add-returns.sh`: `>>` and
the pattern `*.txt`. Bash answers `ambiguous redirect`, because `>>` can only write to one file.

On days without new products it's even stranger. There is no error message, but afterwards the folder
contains a file that is really called `*.txt`.

## Goal

Change `~/add-returns.sh` so that `./add-returns.sh`

- adds the line `Free returns within 30 days.` at the end of every file in `~/new-products` whose
  name ends in `.txt`
- leaves all other files alone
- does nothing if there is no `.txt` file in that folder: no new file, no error message

The names can contain spaces. You can press **Check** without running the script: the check brings
its own files. (If you do run it twice, the texts have the line twice. That's fine here.)

## Hint 1

One `echo … >>` can write to one file, so it has to run once for each file. You know how to run a
command once for each word in a list. And you know how to get a list of file names without typing
them.

## Hint 2

The list of a `for` loop can be a pattern: `for photo in ~/photos/*.jpg; do`. In every round,
`$photo` is the path of one file.

If nothing matches, Bash leaves the pattern as it is. The loop then runs once, with a file that
doesn't exist. Which test tells you whether a file is there?

## Hint 3

```sh
for file in ~/new-products/*.txt; do
  if [ -f "$file" ]; then
    …
  fi
done
```

In the middle goes the `echo`, which now adds its line to `"$file"`. The quotes are needed there,
because of names such as `blue mug.txt`.

## Explanation

The list of a **`for`** loop can be a **pattern**. Bash first replaces `~/new-products/*.txt` with
the names that match. Then the loop runs once for each of them:

```sh
for file in ~/new-products/*.txt; do
  echo "Free returns within 30 days." >> "$file"
done
```

A name with spaces is no problem for the list. Each file is one word, whatever its name looks like.
Later, when you *use* the variable, it needs its double quotes as always. Without them, the line
fails for `blue mug.txt`: `$file: ambiguous redirect`.

These look similar, but go wrong:

| The list | What the loop gets |
|---|---|
| `~/new-products/*.txt` | `…/blue mug.txt`, `…/kettle.txt` |
| `$(ls ~/new-products/*.txt)` | `…/blue`, `mug.txt`, `…/kettle.txt`: the output of `ls` is split at spaces |
| `"~/new-products/*.txt"` | exactly this text, once: quotes switch the pattern off |
| `~/new-products/*` | all files, also the photos |

**When nothing matches**, Bash doesn't give you an empty list. The pattern stays as it is, and the loop
runs once with `*.txt` as if it were a name. `>>` then creates that file. Other commands complain:
`cannot stat '…/*.txt'`. So begin the loop with a test: `[ -f "$file" ]`. A later part shows a
setting that makes the list empty instead.

Before a loop changes many files, look at what it will do: put `echo` in front of a command such as
`mv` or `rm`, run it, read the list, and take the `echo` out again.
