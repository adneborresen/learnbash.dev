---
title: type
description: Shows what runs when you type a name - an alias, a function, a built-in or a program.
category: Shell built-ins
keywords: [which command, where is a program, is it installed, command location, path of a program]
usage: type [OPTION]... NAME...
options:
  - flags: ["-a"]
    text: Show everything with this name, in the order Bash would choose, not only the first.
  - flags: ["-t"]
    text: Print one word - alias, keyword, function, builtin or file.
  - flags: ["-P"]
    text: Print the path of the program, even if an alias, function or built-in has the same name.
  - flags: ["-p"]
    text: Print the path if a program would run, and nothing for an alias, function or built-in.
  - flags: ["-f"]
    text: Leave functions out of the search.
related: [commands/which, commands/command, guides/where-commands-come-from, errors/command-not-found]
exercises: [which-one-runs, find-your-own-commands]
setup: |
  mkdir -p bin
  printf '#!/bin/bash\necho "report done"\n' > bin/report
  chmod +x bin/report
---

## What would run?

```run
type cd
type ls
type sort
type if
```

```output
cd is a shell builtin
ls is aliased to `ls --color=auto'
sort is /usr/bin/sort
if is a shell keyword
```

| Answer | Meaning |
|---|---|
| `is /usr/bin/sort` | a program, and the file it's in |
| `is a shell builtin` | part of Bash; read about it with `help NAME` |
| `is aliased to` | a short name for something longer |
| `is a function` | somebody defined it; the code is shown too |
| `is a shell keyword` | part of the language, such as `if` or `[[` |
| `is hashed` | a program Bash has run before and remembers the place of |

## See all of them

Bash takes the first it finds. `-a` shows the others too:

```run
type -a pwd
```

```output
pwd is a shell builtin
pwd is /bin/pwd
```

This tells you why a manual page and what you see don't agree: `man pwd` describes the program, `help pwd` the
built-in that really runs.

## The path of a program

```run
type -P sort
```

```output
/usr/bin/sort
```

`-P` ignores aliases and built-ins. To look at the file, combine it with another command:
`ls -l "$(type -P sort)"`.

## Is it installed?

`type` fails when nothing has that name, so a script can check first:

```run
type git
if ! type -P git > /dev/null; then echo "git is missing"; fi
```

```output
-bash: type: git: not found
git is missing
```

`command -v git` does the same job and also works in shells other than Bash.

## Compared with `which`

`which` is a separate program that only looks through `PATH`. It doesn't know about built-ins and functions,
and often not about aliases, so it can name a file that isn't what runs. `type` asks the shell itself.

## Usual mistakes

- **`type notes.txt` doesn't show a file.** It does on Windows. Use `cat notes.txt`.
- **A program was moved, and Bash still looks in the old place** (`No such file or directory`). Bash remembers
  where it found programs. `hash -r` makes it forget.
- **It isn't found, although the file exists.** The folder isn't in `PATH`, or the file isn't executable:

```run
type report
PATH="$HOME/bin:$PATH"
type report
```

```output
-bash: type: report: not found
report is /home/learner/bin/report
```
