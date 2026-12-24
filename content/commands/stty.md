---
title: stty
description: Shows and changes how the terminal treats what you type, and repairs one that shows nothing or reacts oddly.
category: Processes
keywords: [terminal broken, typing is invisible, reset terminal, stty sane, "stty -echo", terminal size, "Ctrl+S freezes", hide input, "^H", Backspace doesn't work, "not a tty"]
usage: stty [OPTION]... [SETTING]...
options:
  - flags: ["-a", "--all"]
    text: Show all settings of the terminal in readable form.
  - flags: ["-g", "--save"]
    text: Print all settings in a short form that stty can read back later.
  - flags: ["-F", "--file"]
    arg: DEVICE
    text: Work on this terminal or serial port instead of the current one.
  - flags: ["-echo"]
    text: Don't show what is typed. The setting echo shows it again.
  - flags: ["-ixon"]
    text: Don't let Ctrl+S stop the output any more. The setting ixon allows it again.
  - flags: ["-icanon"]
    text: Give programs each key at once instead of a whole line after Enter.
related: [howto/terminal-shows-garbage, commands/tput, howto/ask-for-a-password, commands/read, guides/keyboard-shortcuts]
exercises: []
---

## The terminal is broken

You type and nothing appears, or Enter doesn't start a new line. A program has changed the terminal and ended before it could
put things back. Type this, even if you can't see it:

```run
stty sane
```

It sets everything to normal values. If Enter doesn't work either, press Ctrl+J, type `stty sane`, and press Ctrl+J again.

`reset` does more: it also clears the screen and removes wrong colours and strange characters.
[How do I fix a terminal that shows garbage?](/howto/terminal-shows-garbage/) helps you find out which one you need.

## The screen stops after Ctrl+S

Nothing is broken. **Ctrl+Q** continues. Ctrl+S stops the output so that you can read it, and many people press it by
accident because it saves a file elsewhere.

To switch it off, add this line to `~/.bashrc`:

```sh
[[ $- == *i* ]] && stty -ixon
```

The first part makes sure that it only happens in a shell you type in, not in one that `scp` starts. As a bonus, Ctrl+S then
searches forwards in the history, the opposite of Ctrl+R.

A minus in front of a setting switches it off, and the same word without it switches it on:

```run
stty -ixon
stty -a | grep -o -- '-*ixon'
stty ixon
stty -a | grep -o -- '-*ixon'
```

```output
-ixon
ixon
```

## How big is the terminal?

First the lines, then the columns:

```run
stty size
```

```output
24 80
```

Yours can differ, because the numbers follow the window. In a script, split them with `read`:

```run
read -r lines columns < <(stty size)
echo "$columns characters fit on a line"
```

```output
80 characters fit on a line
```

[`tput cols`](/commands/tput/) gives the width too, and has an answer even where there's no terminal.

If long lines break at the wrong place, for example over a serial console, the system doesn't know the real size. Tell it:
`stty rows 40 cols 120`.

## Hide what's typed, in a script

In Bash, `read -s` is the short way to [ask for a password](/howto/ask-for-a-password/). Plain `sh` doesn't have it, and there
`stty` does the work:

```sh
#!/bin/sh
saved=$(stty -g)
trap 'stty "$saved"' EXIT
trap 'exit 130' INT TERM
stty -echo
printf 'Password: '
read -r password
stty "$saved"
echo
```

`stty -g` prints all settings as one word, and `stty "$saved"` puts them back. The `trap` lines do that even when somebody
presses Ctrl+C at the question. Without them, the terminal stays silent after the script.

## Which key does what?

```run
stty -a | grep -o 'intr = [^;]*\|susp = [^;]*\|eof = [^;]*'
```

```output
intr = ^C
eof = ^D
susp = ^Z
```

`^C` means Ctrl+C. The keys can be changed. If Backspace prints `^H` or `^?` instead of deleting, tell the terminal which one
your key sends. Type it as two characters:

```sh
stty erase '^H'      # or '^?', if that's what you see
```

## Usual mistakes

- **`stty: 'standard input': Not a tty`** (elsewhere `Inappropriate ioctl for device`): there's no terminal, for example in
  cron, in a pipe, or with `ssh server command`. Test first with `[[ -t 0 ]]`.
- **`stty` in `~/.bashrc` without the test.** Then `scp` and `rsync` can show that message at each connection.
- **`stty sane` changes nothing.** The program that uses the terminal is still running. End it with Ctrl+C or, from another
  terminal, with `kill`.
- **The settings are back after a new login.** They belong to the terminal, not to you. What should stay goes into
  `~/.bashrc`.
