---
id: read-the-manual
title: Read the manual
module: your-shell
concept: "Finding an answer in a manual page"
introduces: [man]
reuses: [less, "--help", grep]
show_solution: false
check: answer
answer_label: Option
expected_answer: "-B"
---

## Story

Last night's backup stopped. `grep ERROR ~/night.log` finds the line, but it only says *that* it
stopped. The reason is usually in the lines just before the error. Sanjay remembers that `grep` can
show those as well. He doesn't remember how.

## Goal

Find the option in the **manual** of `grep` that also prints a number of lines **before** each
match. Enter the option, for example `-x`.

The manual opens page by page, like a long file in `less`: `/` searches, and `q` gets you out. If
you like, try the option on `~/night.log` before you answer, and find out why the backup stopped.

## Hint 1

You know `--help` for a short list of options. The complete description of a command is in its
manual page. It is long, so don't read it from top to bottom: search it.

## Hint 2

`man grep` opens the page. Type `/before` and press Enter to jump to that word. `n` takes you to the
next place where it occurs. There are a few; look at what each option says.

## Hint 3

Go on with `n` until you are under the heading "Context Line Control". Three options there are
neighbours: one for lines after a match, one for lines before it, one for both. Capital and small
letters are different options.

## Explanation

**`man`** shows the manual page of a command. It opens in `less`, so you already know how to move
around:

| Key | What it does |
|---|---|
| Space, `b` | one screen forward, one screen back |
| `/word` and Enter | search for *word* |
| `n`, `N` | next match, previous match |
| `q` | quit |

For this case the manual says `-B NUM`, "Print NUM lines of leading context before matching lines":

```
$ grep -B 2 ERROR ~/night.log
02:14:08 INFO  free space on the backup disk: 212 MB
02:14:09 INFO  tonight's backup needs 380 MB
02:14:09 ERROR backup stopped
```

`-A NUM` prints lines *after* a match, `-C NUM` on both sides. `-b`, with a small letter, is
something else altogether.

Most pages are built the same way. **NAME** says in one line what the command is for. **SYNOPSIS**
shows how to write it: what is in `[ ]` can be left out, and `...` means that you can give several.
Then come the description and all options, and near the end often **EXAMPLES** and **SEE ALSO**.

The `(1)` in `GREP(1)` is the *section*. Section 1 is for commands, 5 for file formats, 8 for system
administration. You need the number when a name exists twice: `man passwd` is about the command that
changes a password, `man 5 passwd` about the file `/etc/passwd`.

- You don't know the command's name? `man -k password` searches the one-line descriptions of all
  pages.
- Commands that are part of Bash, such as `cd`, often have no page of their own. Use `help cd`, or
  look into the very long `man bash`.
- Small servers and containers often come without manual pages. There `--help` has to do.
