---
title: How do I add a line to a file only once?
description: Append a line to a settings file only if it isn't there yet, so that a script can run again without adding it twice.
category: Files and folders
keywords: [append if not exists, add line if missing, idempotent, avoid duplicate lines in bashrc, grep or echo, line already in file]
related: [howto/change-a-setting-in-a-file, commands/grep, syntax/and-or, syntax/redirect-output, howto/write-a-file-with-sudo]
exercises: [safe-to-repeat, and-or]
setup: |
  allow_sudo
  printf '# my settings\n# export EDITOR=nano\n' > settings.sh
  printf 'red\nblue' > colours.txt
---

```sh
line='export EDITOR=nano'
grep -qxF -- "$line" ~/.bashrc || echo "$line" >> ~/.bashrc
```

`grep` looks for the line. `||` means "if that failed": only when the line isn't there, `echo` adds it at the end. So
you can run it as often as you like:

```run
line='export EDITOR=nano'
grep -qxF -- "$line" settings.sh || echo "$line" >> settings.sh
grep -qxF -- "$line" settings.sh || echo "$line" >> settings.sh
cat settings.sh
```

```output
# my settings
# export EDITOR=nano
export EDITOR=nano
```

Every option is needed:

| Option | Without it |
|---|---|
| `-q` | `grep` prints the line it found |
| `-x` | A longer line with the text in it counts too, here the one with `#` in front |
| `-F` | `.` and `*` in the text also match other characters |
| `--` | A line that begins with a dash is taken for an option |

If the file doesn't exist yet, `grep` prints a message, and `>>` creates it. `-s` hides the message.

## In a file of the system

Your shell may not write there, so let `tee` do it with `sudo`. `-a` adds to the end:

```run
line='10.0.0.7 db01'
grep -qxF -- "$line" /etc/hosts ||
  echo "$line" | sudo tee -a /etc/hosts > /dev/null
tail -n 1 /etc/hosts
```

```output
10.0.0.7 db01
```

## The last line has no end

Some editors leave out the line break after the last line. Then the new text would be joined to it. `tail -c 1` prints
the last character, and `$( )` removes a line break, so something is left only if it's missing:

```run
file=colours.txt
[ -z "$(tail -c 1 "$file")" ] || echo >> "$file"
grep -qxF -- green "$file" || echo green >> "$file"
cat "$file"
```

```output
red
blue
green
```

## Usual mistakes

- **`>` instead of `>>`** replaces the whole file by the one line.
- **The value changes.** With `EDITOR=vim`, the line is a different one, and both end up in the file. Then you want to
  [change a setting](/howto/change-a-setting-in-a-file/).
- **A space more or less** makes it another line for `grep -x`.
