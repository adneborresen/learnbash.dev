---
title: command
description: Runs a program without your aliases and functions, or tells whether a command exists.
category: Shell built-ins
keywords: [is a program installed, check if command exists, ignore alias, original command, command -v]
usage: command [-v] [-V] [-p] NAME [ARGUMENT]...
options:
  - flags: ["-v"]
    text: Run nothing; print where the command is, and fail if there is none with this name.
  - flags: ["-V"]
    text: Run nothing; describe in a sentence what the name stands for.
  - flags: ["-p"]
    text: Look for the program in the system's standard folders instead of in PATH.
related: [commands/type, commands/which, commands/alias, errors/command-not-found, syntax/functions]
exercises: [which-one-runs]
setup: |
  printf 'desk lamp\n' > stock.txt
---

## Is it installed?

`command -v` prints where a command is, and fails when there's none. That makes it the usual test at the top
of a script:

```run
command -v curl
command -v git || echo "git isn't installed"
```

```output
/usr/bin/curl
git isn't installed
```

In an `if`, throw the path away and use only the exit status:

```run
if ! command -v git > /dev/null; then
  echo "Please install git first"
fi
```

```output
Please install git first
```

For several programs:

```run
for tool in curl jq git; do
  command -v "$tool" > /dev/null || echo "no $tool"
done
```

```output
no git
```

What it prints depends on the kind of command:

```run
command -v cd ls
command -V cd
```

```output
cd
alias ls='ls --color=auto'
cd is a shell builtin
```

`command -v` works the same in every shell. [`type`](/commands/type/) explains more, but its options, such as
`-a`, are Bash's own. `which` is an extra program that some systems don't have.

## Run the original, not the alias or function

With `command` in front, Bash ignores aliases and functions of that name:

```run
cat() { echo "this is a function"; }
cat stock.txt
command cat stock.txt
unset -f cat
```

```output
this is a function
desk lamp
```

A function that improves a command needs this. Otherwise it would call itself, over and over:

```sh
cd() { command cd "$@" && ls; }
```

A backslash (`\ls`) skips aliases only.

## Usual mistakes

- **`command -v` finds your alias**, not only programs. When you need the program's file, use `type -P NAME`.
- **`if [ command -v git ]`** gives `binary operator expected`: the brackets are a command of their own. Leave
  them out.
- **It's there, but too old.** `command -v` says nothing about versions; most programs show theirs with
  `--version`.
