---
title: vi
description: The text editor found on nearly every Unix system. How to leave it, write, move, search and replace.
category: Reading files
keywords: [vim, exit vim, quit vi, save and quit, text editor, edit file, vi commands, "readonly option is set", "already exists! swap file", "E325: ATTENTION"]
usage: vi [OPTION]... [FILE]...
options:
  - flags: ["-R"]
    text: Open the file for reading only.
  - flags: ["-c"]
    arg: COMMAND
    text: Run this command after opening the file, such as 12 to go to line 12.
related: [commands/nano, commands/less, commands/sed, commands/crontab, howto/change-the-default-editor]
exercises: [get-me-out, write-something, move-and-delete, find-and-replace, fix-the-config]
setup: |
  cat > shop.conf <<'EOF'
  # web shop
  port=80
  mode=test
  greeting=Welcome to the shop
  EOF
---

## Get out

Press Esc first, then type one of these and Enter:

| Type | Does |
|---|---|
| `:q!` | leaves and throws your changes away |
| `:wq` | saves and leaves |
| `:w` | saves and stays |
| `:q` | leaves, if nothing has changed |

What you type after `:` appears at the bottom of the screen.

## The two modes

The same keys do different things, depending on the mode:

- In **normal mode**, where you start, keys are commands: `x` deletes a character, `j` goes down.
- In **insert mode**, keys write text.

`i` switches to insert mode, Esc switches back. If you don't know where you are, press Esc: after it you are
always in normal mode.

## Write something

```sh
vi shop.conf
```

To try it, press **Open a terminal** above; the file is there. Move with the arrow keys, press `i`, type,
press Esc, then `:wq` and Enter.

| Key | Starts writing |
|---|---|
| `i`, `a` | before the cursor, after it |
| `I`, `A` | at the start, at the end of the line |
| `o`, `O` | on a new line below, above |

## Move around

| Key | Goes |
|---|---|
| `h`, `j`, `k`, `l` | left, down, up, right, like the arrow keys |
| `w`, `b` | to the next word, back a word |
| `0`, `$` | to the start, to the end of the line |
| `gg`, `G` | to the first, to the last line |
| `:12` and Enter | to line 12 |
| Ctrl+F, Ctrl+B | one screen forward, back |

## Delete, copy, undo

| Key | Does |
|---|---|
| `x` | deletes the character under the cursor |
| `dw` | deletes to the start of the next word |
| `dd` | deletes the line; `3dd` deletes three |
| `D` | deletes to the end of the line |
| `yy` | copies the line |
| `p`, `P` | puts back what was deleted or copied: after, before the cursor; whole lines below, above |
| `u` | undoes the last change |
| `.` | repeats the last change |

To move a line, press `dd`, go to the new place and press `p`.

## Search and replace

| Type | Does |
|---|---|
| `/port` and Enter | searches forward; `n` goes to the next match, `N` back |
| `:s/test/live/` | replaces the first match in this line |
| `:%s/test/live/g` | replaces all matches in the whole file |

`%` stands for all lines, `g` for every match in a line. It is the same way of writing as in `sed`, also with
another character between the parts if the text contains a slash: `:%s#and/or#or#`. In Vim the old text is a
pattern, as in `sed`, where `.` and `*` have a special meaning. The `vi` on this machine takes it literally.

## Which vi is it?

On most systems `vi` starts Vim or a small version of it. On this machine and on many small systems (Alpine,
routers, containers) it is the one from BusyBox. Everything above works in both. Only Vim has these:

| In Vim | Does |
|---|---|
| Ctrl+R | redoes what `u` took back |
| `V`, `v` | selects lines, characters |
| `:set number` | shows line numbers |
| `vim +12 FILE` | opens the file at line 12 |

If Vim is installed, `vimtutor` starts a lesson of half an hour.

## Usual mistakes

- **Your text does strange things.** You were typing in normal mode, where letters are commands. Press Esc
  and leave with `:q!`.
- **`:wq` ends up in the text.** You were in insert mode. Press Esc first, delete those letters, then type
  it again.
- **`No write since last change`.** There are changes. Save them with `:wq` or drop them with `:q!`.
- **`'shop.conf' is read only`**, or in Vim `'readonly' option is set`. You have no permission to change the file.
  Leave with `:q!` and open it with `sudo vi FILE`.
- **A swap file already exists** (Vim, `E325: ATTENTION`). The file is open in another window, or Vim was
  interrupted. Close the other window, or press `R` to recover the text.
- **You'd rather use another editor** in `crontab -e` or `git commit`: `export EDITOR=nano`.
