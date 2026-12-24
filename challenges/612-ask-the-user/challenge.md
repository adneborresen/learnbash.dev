---
id: ask-the-user
title: Ask the user
module: first-scripts
concept: "Reading an answer from the keyboard"
introduces: [read]
reuses: ["$1", quoted variables, ">>", "<<<", quoting]
check: state
edit: [add-share.sh]
---

## Story

The warehouse scanner stores its pictures in shared folders on Windows computers. Their names look
like `\\office\Scans`. Emil adds a new one to the list with `~/add-share.sh`, but the names arrive
damaged: after `./add-share.sh \\office\Scans`, the list says `\officeScans`. At the prompt a
backslash is a special character, and Emil doesn't want to think about quotes.

## Goal

Change `~/add-share.sh` so that it asks for the name instead of taking it as an argument:

```
$ ./add-share.sh
Shared folder: \\office\Scans  2026
Saved: \\office\Scans  2026
```

- It asks `Shared folder: ` and waits for the answer. Here, `\\office\Scans  2026` is what Emil
  types.
- It adds the answer to `~/shares.txt` as a new line, below the lines that are already there.
- It prints `Saved: ` and the answer.

The answer has to be saved exactly as it was typed, with all backslashes, and with two spaces where
there were two.

## Hint 1

Only the line `folder=$1` has to go. The value should come from the keyboard, where the shell doesn't
get to see the backslashes first. `cat` once waited for you to type. Which command waits for just
one line and puts it into a variable?

## Hint 2

`read` waits for one line and stores it in the variable you name. `-p "text"` shows a question
first. `-r` leaves backslashes alone; without it, `read` removes them too.

## Hint 3

Replace `folder=$1` with:

```sh
read -r -p "Shared folder: " folder
```

The name after `read` has no `$`. Then run `./add-share.sh`, type `\\office\Scans  2026`, press
Enter and look at the list with `cat ~/shares.txt`.

## Explanation

**`read`** reads one line of input and puts it into a variable. The parts of

```sh
read -r -p "Shared folder: " folder
```

- **`-r`** (raw) keeps backslashes. Without it, a backslash is a special character again, and
  `\\office\Scans` becomes `\officeScans`. You nearly always want `-r`.
- **`-p "Shared folder: "`** shows a question, without a new line after it. The text must come
  directly after `-p`. In `read -p -r …`, the question is `-r`.
- **`folder`** is the name of the variable. It has no `$`, because you are not asking for its value.

After that, `folder` is an ordinary variable. It still needs its double quotes: `echo $folder` would
turn two spaces into one. Spaces at the very beginning and end of the answer are removed by `read`
itself. A later part shows how to keep those as well.

With more than one name, `read` divides the line: after `read -r first rest`, the first word is in
`first` and everything else in `rest`.

`read` doesn't care where the line comes from. To try a script without typing, you can hand it the
answer: `./add-share.sh <<< '\\office\Scans'`. The question isn't shown then, because `-p` only
shows it when the input comes from a keyboard.

Asking is friendly for people, but it makes a script hard to use from other scripts, which can't
type. If a value can be an argument, that is usually the better way.
