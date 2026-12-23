---
title: alias
description: Gives a command, with its options, a short name of your own.
category: Shell built-ins
keywords: [shortcut, abbreviation, custom command, rename a command, bashrc, unalias, create alias, make an alias]
usage: alias [NAME[='COMMAND']]...
options:
  - flags: ["-p"]
    text: List all aliases, which alias without arguments does as well.
related: [syntax/functions, commands/type, guides/startup-files, commands/unset]
exercises: [a-shorter-name, which-one-runs]
setup: |
  mkdir -p orders
  printf 'desk 2\n' > orders/monday.txt
  printf 'lamp 5\n' > orders/tuesday.txt
---

## Make a short name

Write the name, `=` without spaces, and the command in single quotes:

```run
alias orders='ls orders'
orders
```

```output
monday.txt  tuesday.txt
```

Bash replaces the first word of a command by the text of the alias, then runs it. What you type after it
stays, so options and names can follow:

```run
orders -r
```

```output
tuesday.txt  monday.txt
```

## Keep it

An alias lasts until you close the shell. Add it to `~/.bashrc`, which Bash reads each time you open a
terminal:

```run
echo "alias orders='ls orders'" >> ~/.bashrc
source ~/.bashrc
```

Use `>>`. A single `>` would replace everything that is in the file.

## See and remove aliases

```run
alias
unalias orders
alias orders
```

```output
alias grep='grep --color=auto'
alias ls='ls --color=auto'
alias orders='ls orders'
-bash: alias: orders: not found
```

`unalias` removes one from this shell. To get rid of it for good, delete the line in `~/.bashrc` too.

## Run the original command

Many systems have aliases for `ls` and `grep`, for colours. To run the command without them, put a backslash
or `command` in front:

```run
type ls
\ls orders
command ls orders
```

```output
ls is aliased to `ls --color=auto'
monday.txt  tuesday.txt
monday.txt  tuesday.txt
```

## When you need a function instead

An alias can only put text at the start of a command. If your own arguments must go somewhere in the middle,
write a function. It goes into `~/.bashrc` as well:

```run
order_of() { cat "orders/$1.txt"; }
order_of monday
```

```output
desk 2
```

## Usual mistakes

- **`alias ll = 'ls -l'`** gives `not found` errors: no spaces around `=`.
- **It doesn't work in a script.** Scripts don't use aliases. Write the full command there, or a function.
- **`alias today="echo $(date)"` always shows the same time.** In double quotes, `$(…)` is filled in once,
  when you define the alias. Use single quotes.
- **`alias rm='rm -i'` as a safety net** fails you on the first machine that doesn't have it. Get used to
  typing `rm -i` or looking first with `ls`.
- **`sudo` doesn't know the alias.** Bash only replaces the first word. With `alias sudo='sudo '` (a space at
  the end), the next word is looked up too.
