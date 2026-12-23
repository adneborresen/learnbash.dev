---
title: export
description: Passes a variable on to the programs you start from this shell.
category: Shell built-ins
keywords: [environment variable, set environment variable, PATH, make variable available, global variable]
usage: export [-n] [-f] NAME[=VALUE]...
options:
  - flags: ["-p"]
    text: List all exported variables, in a form the shell can read again.
  - flags: ["-n"]
    text: Stop passing this variable on, but keep its value in this shell.
  - flags: ["-f"]
    text: Export a function instead of a variable, for other Bash processes to use.
related: [syntax/environment-variables, commands/env, commands/unset, guides/startup-files, syntax/variables]
exercises: [pass-it-on, find-your-own-commands]
setup: |
  printf '#!/bin/bash\necho "Connecting to ${DB_HOST:-nothing}"\n' > connect.sh
  chmod +x connect.sh
---

## Make a variable visible to programs

A normal variable belongs to the shell you typed it in. Programs and scripts you start don't see it:

```run
DB_HOST=db01
./connect.sh
export DB_HOST
./connect.sh
```

```output
Connecting to nothing
Connecting to db01
```

You can set and export in one go: `export DB_HOST=db01`. Exported variables are called **environment
variables**. By custom, their names are in capitals.

Later changes are passed on too. You don't need to export again:

```run
DB_HOST=db02
./connect.sh
```

```output
Connecting to db02
```

## For one command only

Write the assignment in front of the command. Your shell's own value stays the same:

```run
DB_HOST=test-db ./connect.sh
echo "$DB_HOST"
```

```output
Connecting to test-db
db02
```

## See what is exported

`env` prints the environment. `export -p` shows the same variables as commands:

```run
env | grep DB_
export -p | grep DB_
```

```output
DB_HOST=db02
declare -x DB_HOST="db02"
```

`declare -x` is another way to write `export`.

## Take it back

`export -n` stops passing the variable on. `unset` removes it altogether.

```run
export -n DB_HOST
./connect.sh
unset DB_HOST
```

```output
Connecting to nothing
```

## Keep it for the next time

An export lasts until you close the shell. For every new terminal, add the line to `~/.bashrc`. To add
a folder to `PATH`, keep the old value:

```sh
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## Usual mistakes

- **Exporting in a script changes nothing in your terminal.** The script is a program of its own; values
  are only passed down, never back up. Run it with `source script.sh` to set variables in your shell.
- **`export NAME = value`** gives `` `=': not a valid identifier ``. No spaces around `=`.
- **`export $NAME`** exports the variable whose name is *in* `NAME`. Leave out the `$`.
- **`export day=$(date +%A)` hides failures.** The status is that of `export`, not of the command inside.
  In scripts, assign first and export on a second line.
- **Passwords in exported variables** reach every program you start from this shell. Set them for the one
  command that needs them.
