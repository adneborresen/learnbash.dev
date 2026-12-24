---
id: write-something
title: Write something
module: vi
concept: "Writing in insert mode, and saving"
introduces: [":wq"]
reuses: [":q!", cat]
check: state
show_solution: false
---

## Story

The cold room in the warehouse has a small computer of its own, and on it a log, `~/cold-room.txt`. Whoever
notices something writes it down there, always at the top, so that the latest entry is the first one you see.

This morning the door didn't close. You are at that computer now. `nano` isn't installed on it, but `vi` is.

## Goal

Write this entry as the new **first line** of `~/cold-room.txt`:

```
2027-01-14 Door does not close, Omar has been told
```

The five older entries stay as they are, each on its own line below. Save the file and leave `vi`.

## Hint 1

When `vi` starts, the cursor is on the very first letter of the file. That's the right place already. But letters
are still commands. Last time an `o` happened to change that, and this time you want to do it on purpose, and
without opening a new line below.

## Hint 2

`i` changes to insert mode: from then on, everything you type is put in **before** the cursor. With
<kbd>Enter</kbd>, what follows moves down to the next line. If a line gets longer than your screen, the whole text
moves to the left while you type, and comes back with the next line.

When the text is right, go back with <kbd>Esc</kbd>. Instead of leaving with `:q!`, which throws everything
away, you now want to save first. That is `w` for "write", and it can be combined with `q`.

## Hint 3

`vi ~/cold-room.txt`, then press `i`. Type the entry and press <kbd>Enter</kbd> at its end. Then press
<kbd>Esc</kbd>, type `:wq` and press <kbd>Enter</kbd> once more.

If something has gone wrong, press <kbd>Esc</kbd>, leave with `:q!`, and start again: nothing has been saved.
At the prompt, `cat ~/cold-room.txt` shows what is really in the file.

## Explanation

Editing with `vi` always has the same three steps:

| | You press | What happens |
|---|---|---|
| 1 | `i` | insert mode: what you type is text |
| 2 | <kbd>Esc</kbd> | normal mode: what you type is a command |
| 3 | `:wq` and <kbd>Enter</kbd> | saves ("write") and leaves ("quit") |

`:w` alone saves and stays in `vi`.

In insert mode, the arrow keys, <kbd>Enter</kbd> and <kbd>Backspace</kbd> work as in other editors, here and in
most versions of Vim. If the arrow keys ever write letters such as `A` and `B` into your text, press
<kbd>Esc</kbd> before you move around. That works everywhere.

Until you save, your changes exist only in the memory of `vi`, like in `nano`. The file on the disk is still the
old one.

**How do you know which mode you are in?** Look at the bottom of the screen. On this machine, the last line begins
with `I` in insert mode and with `-` in normal mode. Vim shows `-- INSERT --` there, and nothing in normal mode. If
you aren't sure, press <kbd>Esc</kbd>. After that, it's always normal mode.

There are two classic mistakes, one for each mode:

- **Typing without `i`.** The letters are commands, and the text changes in strange ways. With the entry from this
  challenge, `D` deletes the rest of the first line and the `o` after it opens a new one. Only the end of
  your sentence, `or does not close, …`, is written down. Don't try to repair it: <kbd>Esc</kbd>, `:q!`, and
  start again.
- **Typing `:wq` without <kbd>Esc</kbd>.** Then `:wq` is a part of the text, and `vi` is still open. Remove the
  letters with <kbd>Backspace</kbd>, press <kbd>Esc</kbd>, and type it again.

`i` isn't the only way into insert mode. These save you a few steps with the arrow keys:

| Key | You write |
|---|---|
| `i` | before the cursor |
| `a` | after the cursor ("append") |
| `A` | at the end of the line |
| `o` | on a new line below |
| `O` | on a new line above |

At the end of a line you will miss the `a` or the `A`. In normal mode the cursor stands **on** the last letter, not
behind it, so `i` would write before that letter.
