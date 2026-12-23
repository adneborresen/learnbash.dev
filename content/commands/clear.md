---
title: clear
description: Empties the terminal, so that the prompt stands at the top again. Ctrl+L does nearly the same with two keys.
category: Disk and system
keywords: [clear terminal, clear screen, clean the terminal, empty the terminal, "Ctrl+L", cls, delete terminal output, clear scrollback, clear in a script]
usage: clear [OPTION]
options:
  - flags: ["-x"]
    text: Keep the lines that you can scroll back to.
  - flags: ["-T"]
    arg: TERM
    text: Act as if the terminal were of this kind.
related: [howto/terminal-shows-garbage, guides/keyboard-shortcuts, commands/history, commands/tput, commands/watch, errors/term-not-set]
exercises: []
---

## An empty screen

```sh
clear
```

Only the picture is gone. Your files, your variables and [the history](/commands/history/) stay, and programs in the background go on running.

| Type | What it does |
|---|---|
| `clear` | Empties the screen, and in most terminals also what you could scroll back to |
| `clear -x` | Empties the screen. You can still scroll back |
| Ctrl+L | The same as `clear -x`, also while you're typing a command, which stays |
| Ctrl+Alt+L | Empties both, like `clear` (Bash 5.1 and newer) |
| `reset` | For a terminal that [shows strange signs](/howto/terminal-shows-garbage/) or doesn't show what you type |

In the Terminal app of a Mac, Cmd+K empties both. In the Windows command prompt, the command is `cls`. If you miss it: `alias cls=clear`
[in your `~/.bashrc`](/commands/alias/).

## What it really does

It prints a few invisible characters, which the terminal understands as an order. `cat -v` makes them visible:

```run
clear | cat -v; echo
clear -x | cat -v; echo
```

```output
^[[H^[[2J^[[3J
^[[H^[[2J
```

`[H` moves the cursor to the top left corner, `[2J` empties the screen, and `[3J` what is above it. That's why the output of `clear` doesn't
belong into a file or a log.

## In a script

A menu or a display that draws itself again and again may begin with `clear`. Other scripts shouldn't: what was on the screen belongs to the
person who starts it, perhaps an error message that they still need. And if nobody is watching, there's nothing to empty:

```run
cat > stock.sh <<'END'
#!/bin/bash
if [[ -t 1 ]]; then clear; fi
echo "Lamps: 12"
END
bash stock.sh > stock.txt
cat -v stock.txt
```

```output
Lamps: 12
```

`-t 1` asks whether [the output goes to a terminal](/syntax/file-tests/). For a display that renews itself, [`watch`](/commands/watch/) needs no script.

## Usual mistakes

- **It doesn't hide anything.** With `clear`, a password is gone from the screen, but it's still [in the history](/commands/history/).
- **`TERM environment variable not set`**: the script runs [without a terminal](/errors/term-not-set/), for example in cron.
- **The old output is still there** when you scroll up. You pressed Ctrl+L, or the terminal keeps it in any case. Look in its menu for something
  like "Clear scrollback".
- **Too much output?** Don't empty the screen, but send it [through `less`](/commands/less/).
