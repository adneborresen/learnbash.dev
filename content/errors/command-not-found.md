---
title: "command not found"
description: Bash doesn't know the command. Usually a typo, a missing program or a script started without its folder.
category: Running commands
keywords: ["bash: command not found", "not recognized", "127", PATH]
related: [commands/grep]
exercises: [run-the-helper]
setup: |
  printf '#!/bin/bash\necho "backup done"\n' > backup.sh
  chmod +x backup.sh
---

## What it means

```run
gerp hello notes.txt
```

```output
-bash: gerp: command not found
```

The first word of a line is the command. Bash looked for it among its own commands and in the folders
listed in `PATH`, and found nothing with exactly that name.

## A typo

The most common cause. Check the word between the colons, letter by letter. Commands are nearly
always in lower case: `LS` and `Grep` don't exist. Press Tab after the first letters of a command to
let Bash complete it, which only works for names that exist.

## A space too many, or too few

`name = Ada` makes Bash look for a command called `name`. Assignments have no spaces:

```run
name = Ada
name=Ada
echo "$name"
```

```output
-bash: name: command not found
Ada
```

The other way round, `[` and `!` need spaces: `if [$x = 1]` looks for a command called `[1`.

## Copied from a web page

If a command that exists isn't found, there may be a sign in the line that you can't see, such as a space that isn't one
for Bash. Type the line yourself. In a script, `cat -A` shows it: [Signs that you can't
see](/guides/characters-and-bytes/#signs-that-you-cant-see).

## Your own script

A script in the current folder isn't found by its name alone, because the current folder isn't in
`PATH`. Say where it is with `./`:

```run
backup.sh
./backup.sh
```

```output
-bash: backup.sh: command not found
backup done
```

## The program isn't installed

If the name is right, the program may be missing. `type NAME` shows what Bash would run, if anything.

```run
type curl
type htop
```

```output
curl is /usr/bin/curl
-bash: type: htop: not found
```

On Debian and Ubuntu, `apt search NAME` looks for a package to install; on Fedora, `dnf search NAME`.
On those systems the message sometimes suggests the package itself.

## It works in the terminal, but not in a script or cron job

Then `PATH` is different there. Cron, for example, starts jobs with a very short `PATH`. Use the full
path of the program (`type -p curl` shows it), or set `PATH` at the top of the script.

## In scripts

The exit status is 127. It's never the program's own answer, so a script can tell "not installed" from
"it ran and failed":

```run
htop 2> /dev/null; echo $?
```

```output
127
```
