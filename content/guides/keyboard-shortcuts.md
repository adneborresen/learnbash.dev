---
title: Keyboard shortcuts in Bash
description: "The keys that save the most typing in Bash: complete a name, find an earlier command, jump and delete within the line, stop a program."
category: Start here
keywords: [hotkeys, terminal shortcuts, copy and paste, copy paste, ctrl+r, tab completion, history search, readline, delete word, clear screen, edit long command, undo in terminal]
related: [commands/history, guides/first-ten-commands, guides/cheat-sheet, commands/jobs]
exercises: [that-command-again, get-your-prompt-back, pause-and-resume]
---

You type every command, but you don't have to type every letter. Learn the first table by using it
for a week. Take one more key from the others when you notice you're doing something by hand.

## The five to start with

| Key | Does |
|---|---|
| Tab | Completes a command or file name. Press twice to see all possibilities |
| ↑ and ↓ | Walk through earlier commands |
| Ctrl+R | Search earlier commands |
| Ctrl+C | Stop the running command, or drop the line you're typing |
| Ctrl+L | [Clear the screen](/commands/clear/); the command you're typing stays |

**Tab** does more than save keys. If nothing happens, even when you press it twice, no name starts
that way: you've found a typo before running the command. A name with a space is written the way Bash
needs it: `desk\ lamp.jpg`.

**Ctrl+R** asks for a part of the command: type `rsync` and the last line with `rsync` in it
appears. Press Ctrl+R again for an older one, Enter to run it, → to edit it first, Ctrl+G to give
up.

## Move within the line

| Key | Goes to |
|---|---|
| Ctrl+A, Ctrl+E | The beginning, the end of the line |
| Alt+B, Alt+F | One word back, one word forward |
| Ctrl+← and Ctrl+→ | The same, in most terminals |

## Delete and put back

| Key | Deletes |
|---|---|
| Ctrl+W | The word before the cursor, up to a space |
| Alt+Backspace | The word before the cursor, up to a `/`, `-` or other sign |
| Alt+D | The word after the cursor |
| Ctrl+U | Everything before the cursor |
| Ctrl+K | Everything after the cursor |

What these keys delete isn't lost: Ctrl+Y puts it back, also on a later line. So if you notice
halfway through a command that something else has to be done first, press Ctrl+U, do the other
thing, and press Ctrl+Y. Ctrl+_ undoes the last change.

## Reuse an earlier command

Alt+. (Alt and a dot) inserts the last word of the previous command. Press it again for the one
before that. It's the fastest way to do something else with the same file.

The same can be written with `!`. Bash replaces it before it runs the line, and shows you the
result:

```run
mkdir photos-2026
cd !$
```

```output
cd photos-2026
```

| Written | Becomes |
|---|---|
| `!!` | The whole previous command |
| `!$` | Its last word |
| `!grep` | The last command that started with `grep` |

The best use is `sudo !!`, when a command needed more rights. Here `echo` keeps it harmless:

```run
echo cp site.conf /etc/shop/
echo sudo !!
```

```output
cp site.conf /etc/shop/
echo sudo echo cp site.conf /etc/shop/
sudo echo cp site.conf /etc/shop/
```

`!` followed by a word runs without asking. With `!rm` you'd better know what the last `rm` was:
Ctrl+R shows the command before it runs.

## Control the running program

| Key | Does |
|---|---|
| Ctrl+C | Asks it to stop |
| Ctrl+Z | Pauses it; `fg` continues it, `bg` continues it in the background |
| Ctrl+D | Ends the input. On an empty line, it closes the shell |
| Ctrl+S | Stops the output on the screen, so the terminal seems frozen |
| Ctrl+Q | Lets it go on after Ctrl+S |
| Ctrl+\ | Stops it hard when Ctrl+C doesn't work |

If a terminal suddenly shows nothing you type, press Ctrl+Q first. If it shows strange signs after
you printed a binary file, type `reset` and press Enter.

## Write a long command in an editor

Ctrl+X then Ctrl+E opens the current line in an editor. Save and close it, and Bash runs what you
wrote. It uses the program in the variable `EDITOR`, so you may want this in `~/.bashrc`:

```sh
export EDITOR=nano
```

## Copy and paste

In most terminals, Ctrl+Shift+C copies the selected text and Ctrl+Shift+V pastes. On a Mac it's
Cmd+C and Cmd+V. Plain Ctrl+C can't mean "copy" here: it already means "stop".

Bash doesn't run pasted text at once. It shows it highlighted and waits for Enter, so you can still
read it. Older versions run every pasted line immediately; read those before you paste.

## On a Mac, and in a browser

- **On a Mac** the Alt key is called Option, and types special characters. In Terminal, tick "Use
  Option as Meta key" in the settings under Profiles, Keyboard. Or press Esc and then the letter:
  Esc, B is Alt+B. If your keyboard needs Option for [`|`, `\` or `{`](/howto/type-special-characters/#mac), leave the box empty.
- **In a browser**, as on this page, some keys belong to the browser. Ctrl+W closes the tab, so use
  Alt+Backspace here.

## Which keys does my shell have?

Bash can tell you. `bind -q` shows which keys do something, `bind -p` lists everything:

```run
bind -q reverse-search-history
bind -p | grep ': kill-line'
```

```output
reverse-search-history can be invoked via "\C-r".
"\C-k": kill-line
```

`\C-r` is Ctrl+R, and `\e` stands for Alt: `\eb` is Alt+B. You can add your own in the file
`~/.inputrc`. The first line below keeps the system's settings, which Bash otherwise doesn't read
any more. The other two make ↑ and ↓ search for commands that start with what you've already typed:

```sh
$include /etc/inputrc
"\e[A": history-search-backward
"\e[B": history-search-forward
```

The keys come from a library called readline, so they also work in `psql`, `python3` and many other
programs that read lines. If you know `vi`, `set -o vi` in `~/.bashrc` gives you its keys instead.
