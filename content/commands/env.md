---
title: env
description: Lists the environment variables, or runs a command with some of them changed.
category: Disk and system
keywords: [environment variables, list variables, printenv, set variable for one command, "/usr/bin/env bash", clean environment]
usage: env [OPTION]... [NAME=VALUE]... [COMMAND [ARGUMENT]...]
options:
  - flags: ["-i", "--ignore-environment"]
    text: Start with an empty environment, so that only the variables you name exist.
  - flags: ["-u", "--unset"]
    arg: NAME
    text: Remove this variable for the command.
  - flags: ["-C", "--chdir"]
    arg: FOLDER
    text: Run the command in this folder.
  - flags: ["-S", "--split-string"]
    arg: TEXT
    text: Split this text into several arguments; for the first line of a script.
related: [commands/export, syntax/environment-variables, syntax/shebang, commands/sudo]
exercises: [pass-it-on, works-here-not-there]
setup: |
  printf '#!/bin/bash\necho "stage: ${STAGE:-not set}"\n' > deploy.sh
  chmod +x deploy.sh
---

## See what programs receive

Each program gets a copy of the shell's exported variables. `env` prints them. The list is long, so
search in it:

```run
env | grep -E '^(HOME|LANG|SHELL)='
```

```output
SHELL=/bin/bash
HOME=/home/learner
LANG=C.UTF-8
```

For a single variable, `printenv` is shorter:

```run
printenv HOME
```

```output
/home/learner
```

`env` only knows **exported** variables. That makes it a good test: if your variable isn't in the
list, the programs you start can't see it either.

```run
STAGE=test
env | grep STAGE
export STAGE
env | grep STAGE
```

```output
STAGE=test
```

## Change a variable for one command

```run
env STAGE=live ./deploy.sh
./deploy.sh
```

```output
stage: live
stage: test
```

In Bash you can leave `env` out: `STAGE=live ./deploy.sh`. It's needed where no shell reads the line,
or together with its options, such as `-u` to remove a variable:

```run
env -u STAGE ./deploy.sh
```

```output
stage: not set
```

## A clean environment

A script that works for you but not in cron often relies on a variable from your session. `env -i`
starts it without any of them:

```run
env -i /bin/bash -c 'echo "HOME is: $HOME"'
```

```output
HOME is:
```

## In the first line of a script

`#!/usr/bin/env bash` looks for `bash` in `PATH` instead of naming one fixed place. That helps on
macOS and other systems where a newer Bash is installed elsewhere. `env` with an option there needs
`-S`: `#!/usr/bin/env -S python3 -u`.

## Usual mistakes

- **Passwords.** Everything in the environment is handed to every program you start, and often ends up
  in logs and error reports. Think twice before you paste the output of `env` anywhere.
- **`env NAME = value`** with spaces tries to run a command called `NAME`.
- **`env` in one terminal doesn't show another's variables.** Each shell has its own. To see those of a
  running process: `sudo cat /proc/PID/environ | tr '\0' '\n'`.
- **`env` and `set`.** `set` also lists the shell's own variables and functions, exported or not.
