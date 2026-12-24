---
title: tput
description: Prints the control characters for colours, bold text and the cursor, and tells you how wide the terminal is.
category: Processes
keywords: [colored text, colours in terminal, bold text, terminal width, columns, move cursor, clear line, hide cursor, setaf, terminfo, "No value for $TERM"]
usage: tput [-T TYPE] NAME [NUMBER]...
options:
  - flags: ["-T"]
    arg: TYPE
    text: Take this type of terminal instead of the one in the variable TERM.
  - flags: ["-S"]
    text: Read several names from the input, one per line.
related: [howto/print-in-colour, commands/stty, errors/term-not-set, howto/show-progress, howto/change-the-prompt, guides/fun-in-the-terminal, commands/clear]
exercises: []
---

## Colours and bold

A terminal changes its colour when it receives certain invisible characters. `tput` prints them:

```run
tput setaf 2; echo "all right"; tput sgr0
```

```output
all right
```

`setaf 2` is green text, and `sgr0` switches everything off again. In a script, keep them in variables, so that `tput` runs
only once for each:

```run
green=$(tput setaf 2) bold=$(tput bold) off=$(tput sgr0)
echo "backup: ${green}all right${off}, ${bold}214 photos${off}"
```

```output
backup: all right, 214 photos
```

| Name | Effect |
|---|---|
| `setaf N` | text colour: 0 black, 1 red, 2 green, 3 yellow, 4 blue, 5 magenta, 6 cyan, 7 white |
| `setab N` | background colour, with the same numbers |
| `bold` | bold |
| `dim` | darker, on many terminals |
| `smul`, `rmul` | underline on, underline off |
| `rev` | swap text and background |
| `sgr0` | everything off |

`tput colors` says how many colours there are:

```run
tput colors
```

```output
256
```

## How wide is the terminal?

```run
tput cols
tput lines
```

```output
80
24
```

Yours can differ, because the numbers follow the window. This draws a line across all of it:

```run
printf '%*s\n' "$(tput cols)" '' | tr ' ' '-'
```

```output
--------------------------------------------------------------------------------
```

Where there's no terminal to measure, `tput cols` prints a standard value, normally 80. In cron it often fails altogether, for
the reason further down. This works in both cases:

```sh
width=$(tput cols 2> /dev/null || echo 80)
```

## Move and delete

| Name | Effect |
|---|---|
| `clear` | empty the screen |
| `el` | delete from the cursor to the end of the line |
| `cuu 1` | move the cursor up one line |
| `cup 0 10` | move the cursor to the first line, 11th column: both count from 0 |
| `sc`, `rc` | remember the position, return to it |
| `civis`, `cnorm` | hide the cursor, show it again |
| `smcup`, `rmcup` | open a second screen as `less` does, return to the old one |

With them, a script can replace a line that it has printed before:

```run
cat > countdown.sh <<'END'
#!/bin/bash
echo "checking the stock"
for n in 3 2 1; do
  echo "$n shelves left"
  sleep 1
  tput cuu 1; tput el
done
echo "done"
END
bash countdown.sh
```

```output
...
done
```

In the end, only `checking the stock` and `done` are left on the screen.

If a script hides the cursor or opens the second screen, let it clean up even after Ctrl+C:
`trap 'tput cnorm; tput rmcup' EXIT`.

## When there's no terminal

In cron, in many containers and in some CI systems, the variable `TERM` isn't set, and `tput` doesn't know what to print:

```run
env -u TERM tput bold; echo "exit status: $?"
```

```output
tput: No value for $TERM and no -T specified
exit status: 2
```

With `set -e`, a line such as `bold=$(tput bold)` then ends the script. And in a file, colours are only strange characters:

```run
echo "$(tput setaf 1)out of stock$(tput sgr0)" > report.txt
cat -v report.txt
```

```output
^[[31mout of stock^[(B^[[m
```

So ask first whether the output goes to a terminal, and leave the variables empty otherwise:

```sh
if [[ -t 1 ]] && tput setaf 1 > /dev/null 2>&1; then
  red=$(tput setaf 1) off=$(tput sgr0)
else
  red='' off=''
fi
```

[How do I print text in colour?](/howto/print-in-colour/) builds a complete script from this.

## Usual mistakes

- **Everything stays red or bold.** The `sgr0` at the end is missing. Type `tput sgr0`, or `reset` if more is wrong.
- **`tput: unknown terminal "xterm-kitty"`** or another name, often after `ssh` to an older server: it doesn't
  know your terminal's type. Try `export TERM=xterm-256color` there.
- **`tput` in a loop is slow.** Each call starts a program. Call it once before the loop and use the variables.
- **In the prompt**, put the characters between `\[` and `\]`, or long lines write over themselves. See
  [How do I change the prompt?](/howto/change-the-prompt/)
- **`tput: command not found`**: it's in the package `ncurses-bin` on Debian and Ubuntu, `ncurses` on Fedora and Alpine.
