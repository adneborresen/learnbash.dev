---
title: nano
description: A small text editor for the terminal that shows its most important keys at the bottom.
category: Reading files
keywords: [edit file, text editor, exit nano, save in nano, quit nano, write file, editor, notepad, edit a text file]
usage: nano [OPTION]... [[+LINE] FILE]...
options:
  - flags: ["-l", "--linenumbers"]
    text: Show line numbers.
  - flags: ["-v", "--view"]
    text: Open the file for reading only.
  - flags: ["-B", "--backup"]
    text: Keep the previous version when saving, under the file's name with a ~ at the end.
  - flags: ["-i", "--autoindent"]
    text: Start a new line with the same spaces as the line above.
  - flags: ["-E", "--tabstospaces"]
    text: Turn a typed tab into spaces.
  - flags: ["-T", "--tabsize"]
    arg: NUM
    text: Show a tab as wide as this many characters.
  - flags: ["-S", "--softwrap"]
    text: Show long lines on several rows instead of cutting them off at the edge.
  - flags: ["-w", "--nowrap"]
    text: Don't break long lines while you type. Current versions don't do that anyway.
  - flags: ["-m", "--mouse"]
    text: Let the mouse place the cursor.
  - flags: ["-c", "--constantshow"]
    text: Always show the line and column of the cursor.
related: [commands/vi, commands/cat, commands/less, commands/cp, errors/permission-denied, howto/change-the-default-editor]
exercises: [leave-a-note]
setup: |
  cat > shop.conf <<'EOF'
  # web shop
  port=80
  mode=test
  greeting=Welcome to the shop
  EOF
---

## Edit, save and leave

```sh
nano shop.conf
```

If the file doesn't exist, `nano` creates it when you save. Type as in any editor and move with the arrow
keys. To try the keys below, press **Open a terminal** above and type this command.

| Keys | Does |
|---|---|
| Ctrl+O, then Enter | saves: `nano` shows the file name, and Enter confirms it |
| Ctrl+S | saves without asking for the name |
| Ctrl+X | leaves; if something isn't saved, it asks |

After Ctrl+X, `nano` may ask `Save modified buffer?`. Press `Y` and then Enter to save, `N` to throw your
changes away, or Ctrl+C to go on editing.

In the two lines at the bottom, `^` stands for the Ctrl key: `^X` means Ctrl+X. `M-` stands for the Alt key:
`M-U` means Alt+U. If Alt doesn't work in your terminal, press Esc and then the letter.

## Find and replace

**Don't press Ctrl+W in a browser: it closes the tab.** Use Ctrl+F here, which searches too since version 8, the one
on this machine. In an older version, start the search with Ctrl+W.

| Keys | Does |
|---|---|
| Ctrl+F or Ctrl+W, then a word and Enter | searches |
| Alt+W | goes to the next match |
| Alt+R or Ctrl+\\ | replaces: asks what, with what, and then for each match (`A` for all) |
| Alt+G or Ctrl+/ | goes to a line number |
| Alt+\\ and Alt+/ | go to the first line, the last line |

## Cut, copy, undo

| Keys | Does |
|---|---|
| Ctrl+K | cuts the whole line; several times in a row cuts several lines |
| Ctrl+U | puts them back where the cursor is |
| Alt+6 | copies the line |
| Alt+A | starts a selection; move the cursor, then cut or copy it |
| Alt+U, Alt+E | undo, redo |

To move a line, cut it, go to the new place and press Ctrl+U.

## Open at a line

An error message often names a line. `+3` puts the cursor there, `-l` shows the numbers:

```sh
nano -l +3 shop.conf
```

## Make nano the editor of other programs

`crontab -e`, `git commit` and others open the editor named in the variable [`EDITOR`](/howto/change-the-default-editor/). Add this line to
`~/.bashrc`:

```sh
export EDITOR=nano
```

## Change a file without an editor

Scripts can't press keys. `sed` changes a line directly, and `-i.bak` keeps the old version:

```run
sed -i.bak 's/^mode=test$/mode=live/' shop.conf
grep mode shop.conf shop.conf.bak
```

```output
shop.conf:mode=live
shop.conf.bak:mode=test
```

## Usual mistakes

- **`File '/etc/hosts' is unwritable`** at the start, and `Permission denied` when you save. You may read the file
  but not change it. Leave without saving (Ctrl+X, then `N`), and open system files with `sudo nano /etc/hosts`.
- **An empty file opens, with `[ New File ]` at the bottom.** The name is misspelled, or you are in another folder.
  Leave with Ctrl+X and check with `ls`.
- **`Directory 'reports' does not exist`.** `nano` creates files, not folders. Create it with `mkdir`.
