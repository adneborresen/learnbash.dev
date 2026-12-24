---
title: bind
description: Shows and changes what the keys do while you type a command, such as searching the history with the arrow keys.
category: Shell built-ins
keywords: [key bindings, keyboard shortcuts, inputrc, readline, arrow keys history search, case insensitive completion, ignore case tab, custom shortcut, "Ctrl+R", history-search-backward]
usage: "bind [OPTION]... ['KEYS: ACTION' | 'set NAME VALUE']"
options:
  - flags: ["-p"]
    text: List all actions with their keys, in the form that ~/.inputrc uses.
  - flags: ["-P"]
    text: List all actions with their keys, in a form that is easier to read.
  - flags: ["-q"]
    arg: ACTION
    text: Show which keys start this action.
  - flags: ["-l"]
    text: List the names of all actions.
  - flags: ["-v"]
    text: List the settings and their values, in the form that ~/.inputrc uses.
  - flags: ["-s"]
    text: List the keys that insert a text.
  - flags: ["-X"]
    text: List the keys that run a command.
  - flags: ["-x"]
    arg: "KEYS: COMMAND"
    text: Run a command when these keys are pressed, and keep the line you are typing.
  - flags: ["-f"]
    arg: FILE
    text: Read key settings from this file, such as ~/.inputrc after a change.
  - flags: ["-r"]
    arg: KEYS
    text: Remove what these keys do.
  - flags: ["-u"]
    arg: ACTION
    text: Take this action off all its keys.
  - flags: ["-m"]
    arg: KEYMAP
    text: Use another set of keys, such as vi-insert or vi-command.
related: [guides/keyboard-shortcuts, commands/history, commands/complete, guides/startup-files, commands/set]
exercises: [that-command-again]
---

## The settings most people want

Bash reads the line you type with a library called readline. Its settings are in the file `~/.inputrc`. These four are worth having:

```run
cat >> ~/.inputrc <<'END'
$include /etc/inputrc
"\e[A": history-search-backward
"\e[B": history-search-forward
set completion-ignore-case on
set show-all-if-ambiguous on
END
bind -f ~/.inputrc
```

| Line | Effect |
|---|---|
| `$include …` | keeps the settings of the system, which your own file would otherwise replace |
| `"\e[A"`, `"\e[B"` | ↑ and ↓ go only through commands that start with what you've typed |
| `completion-ignore-case` | Tab completes `ord` to `Orders.csv` |
| `show-all-if-ambiguous` | Tab shows all possibilities at the first press, not at the second |

Type `cat` and press ↑: only earlier `cat` commands appear. On an empty line, ↑ works as before.

`>>` creates the file, or adds the lines to the one you have. New terminals read it by themselves. `bind -f` loads it into the
one that is open, and so does Ctrl+X, then Ctrl+R.

## What does this key do?

`bind -q` shows the keys of an action. For the other way round, search for the key in the list of `bind -p`:

```run
bind -q history-search-backward
bind -p | grep '"\\C-w"'
```

```output
history-search-backward can be invoked via "\e[5~", "\e[A".
"\C-w": unix-word-rubout
```

| Written | Key |
|---|---|
| `\C-w` | Ctrl+W |
| `\ew` | Alt+W, or Esc and then W |
| `\C-x\C-e` | Ctrl+X, then Ctrl+E |
| `\e[A`, `\e[B` | ↑, ↓ |
| `\e[5~`, `\e[6~` | Page Up, Page Down |

`man bash` explains every action under "Readline Command Names". For the keys themselves, see
[Keyboard shortcuts in Bash](/guides/keyboard-shortcuts/).

## Try something in this terminal

Everything that can be in `~/.inputrc` can also be given to `bind`, in single quotes. It lasts until you close the shell:

```run
bind 'set completion-ignore-case off'
bind -v | grep ignore-case
```

```output
set completion-ignore-case off
```

## A key of your own

A key can type a text for you. After the first line here, Ctrl+X and then F writes `grep -rn` and a space:

```run
bind '"\C-xf": "grep -rn "'
bind -x '"\C-xl": ls -lt | head'
bind -s
```

```output
"\C-xf": "grep -rn "
```

With `-x`, the key runs a command, and what you've typed so far stays on the line. `-x` only works with `bind`, so put such a line into
`~/.bashrc`, not into `~/.inputrc`.

Ctrl+X followed by a small letter is a good choice, because only a few of these are taken:

```run
bind -p | grep '"\\C-x[a-z]"'
```

```output
"\C-xe": call-last-kbd-macro
"\C-xg": glob-list-expansions
"\C-xs": spell-correct-word
```

`bind -r '\C-xf'` removes yours again.

## Which code does my key send?

Press Ctrl+V and then the key. The terminal writes its code instead of using it:

```
^[[1;5C
```

`^[` is Esc, in `~/.inputrc` written as `\e`. So this key, Ctrl+→, is `"\e[1;5C"`. Where Ctrl+V pastes, as in some terminals
on Windows, run `cat -v`, press the key, and leave with Ctrl+C.

## Usual mistakes

- **The quotes.** Two pairs are needed: single quotes around everything for Bash, double quotes around the keys for readline.
  `bind "\e[A": history-search-backward` says `no key sequence terminator`, and the backslash key stops working. Open a new terminal
  to get it back.
- **The key does nothing at all.** The action may be misspelt: `bind` and `~/.inputrc` accept any name without a message. `bind -q NAME`
  says `unknown function name` if it doesn't exist.
- **`bind` lines in `~/.inputrc`.** That file contains only what comes after `bind`, without the outer quotes.
- **Some keys stopped working after you created `~/.inputrc`**, such as Home and End in PuTTY. Your system's file defines them. The
  line `$include /etc/inputrc` is missing.
- **It works in Bash, but `psql` and `python3` changed as well.** They use the same library and read the same file. Lines between
  `$if Bash` and `$endif` only apply to Bash.
- **`bind: warning: line editing not enabled`**: a script has no keyboard. Put `bind` lines in `~/.bashrc`, below the line that returns
  if the shell isn't interactive.
- **zsh**, the usual shell on a Mac, doesn't read `~/.inputrc`. The command there is `bindkey`.
