---
title: help
description: Explains the commands that are part of Bash itself, such as cd, read and export.
category: Shell built-ins
keywords: [manual for built-ins, documentation, list of built-ins, how does cd work, man page missing]
usage: help [-d] [-s] [NAME]...
options:
  - flags: ["-d"]
    text: Show only one line that says what the command does.
  - flags: ["-s"]
    text: Show only how the command is written, with its options.
  - flags: ["-m"]
    text: Arrange the text like a manual page.
related: [commands/man, commands/type, guides/get-help]
exercises: [ask-for-help]
---

## Read about a built-in command

`cd`, `read` and `export` aren't programs but part of Bash, so many systems have no manual page for them.
`help` does:

```run
help popd
```

```output
popd: popd [-n] [+N | -N]
    Remove directories from stack.
...
    Exit Status:
    Returns success unless an invalid argument is supplied or the directory
    change fails.
```

The first line shows how the command is written. What's in `[ ]` can be left out, `|` means "one or the
other", and `...` means "as many as you like".

For a long text, add a pager: `help set | less`. Press <kbd>q</kbd> to leave it.

## In one line

```run
help -d cd read export
help -s umask
```

```output
cd - Change the shell working directory.
read - Read a line from the standard input and split it into fields.
export - Set export attribute for shell variables.
umask: umask [-p] [-S] [mode]
```

## Words of the language

`if`, `for`, `case`, `[[` and `((` have a page too:

```run
help -s if '[['
```

```output
if: if COMMANDS; then COMMANDS; [ elif COMMANDS; then COMMANDS; ]... [ else COMMANDS; ] fi
[[ ... ]]: [[ expression ]]
```

Quote names with special characters. `help` alone lists everything there is, with a shortened description of
each.

## Find a name

A pattern in quotes shows everything that matches:

```run
help -d 'un*'
```

```output
Shell commands matching keyword `un*'

unalias - Remove each NAME from the list of defined aliases.
unset - Unset values and attributes of shell variables and functions.
until - Execute commands as long as a test does not succeed.
```

## Which kind of help?

| The command is … | Read |
|---|---|
| a built-in (`type cd` says so) | `help cd` |
| a program | `man grep`, or `grep --help` for a summary |
| an alias or a function | `type NAME` shows what's behind it |

Asking `help` for a program tells you where to look instead:

```run
help grep
```

```output
-bash: help: no help topics match `grep'.  Try `help help' or `man -k grep' or `info grep'.
```

## Usual mistakes

- **`man cd` shows nothing, or a page about something else.** Use `help cd`. All built-ins together are in
  `man bash`, under SHELL BUILTIN COMMANDS.
- **`help echo` and `man echo` don't agree.** There are two: the built-in, which runs, and a program of the
  same name.
- **`help: not found`, or `command not found: help`**: this shell isn't Bash, but for example the zsh of a Mac.
  Type `bash` first, then ask again.
