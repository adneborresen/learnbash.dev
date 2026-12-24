---
title: source
description: Runs the commands of a file in the current shell, so its variables, functions and cd stay.
category: Shell built-ins
keywords: [dot command, reload bashrc, include file, load variables, import functions, ". file", run a script in the current shell, source vs execute, include another script, "source: not found"]
usage: source FILE [ARGUMENT]...
options: []
related: [guides/startup-files, commands/export, syntax/subshell, guides/test-your-scripts]
exercises: [prove-it, a-shorter-name]
setup: |
  mkdir -p shop
  printf 'SHOP_NAME="Lamps & Co"\nSHOP_PORT=8080\n' > shop.conf
  printf '#!/bin/bash\ncd ~/shop\necho "now in $PWD"\n' > goto-shop.sh
  printf 'vat() { echo $(($1 * 20 / 100)); }\n' > lib.sh
  chmod +x goto-shop.sh
---

## Load a file into your shell

After changing `~/.bashrc`, load it again without opening a new terminal:

```run
source ~/.bashrc
```

`. ~/.bashrc` is the same command: a single dot, then a space. It also works in shells other than Bash.

## What is different from running a script

A script you *run* gets a shell of its own. What it changes is gone when it ends. A script you *source* runs
in your shell, as if you had typed its lines:

```run
./goto-shop.sh
pwd
source goto-shop.sh
pwd
```

```output
now in /home/learner/shop
/home/learner
now in /home/learner/shop
/home/learner/shop
```

The file needs no permission to run (`chmod +x`), and its `#!` line is ignored.

## Read settings

A file with `NAME=value` lines works as a settings file. The variables are there afterwards:

```run
cd
source shop.conf
echo "$SHOP_NAME on port $SHOP_PORT"
```

```output
Lamps & Co on port 8080
```

Everything in the file is run, not only read. Source only files you trust: a line with `rm` in it would delete
files.

To pass the settings on to programs as well, switch on automatic exporting for a moment:

```run
set -a; source shop.conf; set +a
env | grep SHOP
```

```output
SHOP_NAME=Lamps & Co
SHOP_PORT=8080
```

## Share functions between scripts

```run
source lib.sh
vat 140
```

```output
28
```

In a script, name the file relative to the script itself. Otherwise it's only found when the script is started
from the right folder:

```sh
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$here/lib.sh"
```

## Usual mistakes

- **The terminal closes.** An `exit` in a sourced file ends *your* shell. Files meant for sourcing use
  `return` instead.
- **`source lib.sh` finds another file.** Without a slash, Bash looks through the folders in `PATH` first,
  then in the current folder. Write `source ./lib.sh`.
- **`source: not found`** comes from a script started with `sh`. Use `.` there, or run it with `bash`.
- **`sudo source file`** doesn't work: `source` is part of the shell, not a program.
