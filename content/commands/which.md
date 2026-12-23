---
title: which
description: Shows which program file a command name stands for, by looking through the folders in PATH.
category: Searching
keywords: [where is a program, path of a command, find installed program, whereis, command -v]
usage: which [-a] COMMAND...
options:
  - flags: ["-a"]
    text: Show every match in PATH, not only the first one.
related: [commands/type, commands/find, errors/command-not-found, guides/where-commands-come-from]
exercises: [which-one-runs, find-your-own-commands]
setup: |
  mkdir -p bin
  printf '#!/bin/bash\necho "report of the learner"\n' > bin/stock-report
  printf '#!/bin/bash\necho "report for everybody"\n' > /usr/local/bin/stock-report
  chmod +x bin/stock-report /usr/local/bin/stock-report
---

## Where is this program?

```run
which curl
```

```output
/usr/bin/curl
```

`which` looks through the folders listed in the variable `PATH`, one after the other, and prints the
first program with that name. If there is none, it prints nothing here and fails with exit status 1.

```run
which python3 || echo "python3 isn't installed"
```

```output
python3 isn't installed
```

## Several programs with the same name

The first folder in `PATH` wins. `-a` shows all of them, with the one that runs at the top:

```run
PATH=~/bin:$PATH
which -a stock-report
```

```output
/home/learner/bin/stock-report
/usr/local/bin/stock-report
```

If a program behaves differently from what its manual says, you may be running another copy of it.

## In Bash, `type` knows more

`which` is a separate program. It can't know the aliases, functions and built-in commands of your
shell, so its answer may be wrong or missing:

```run
which cd
type cd
which ls
type ls
```

```output
cd is a shell builtin
/bin/ls
ls is aliased to `ls --color=auto'
```

Use `type NAME` to see what Bash would really run, and `type -a NAME` to see everything with that name.

## In scripts

Use `command -v`. It's part of the shell, works everywhere, and doesn't need another program:

```run
if command -v rsync > /dev/null; then echo "rsync is installed"; fi
```

```output
rsync is installed
```

`which` differs between systems: some versions print a message such as `no python3 in (/usr/bin:…)`
when they find nothing, others stay silent, and small systems may not have it at all. In zsh, the shell
of a Mac, `which` is built in and does know aliases and functions.

## Usual mistakes

- **Looking for a file with `which`.** It only finds programs in the folders of `PATH`. For any other
  file use `find`.
- **`which` finds the new version, but the old one still runs.** Bash remembers where it found a
  program. `hash -r` makes it look again.
