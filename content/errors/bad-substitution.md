---
title: "bad substitution"
description: "Bash can't make sense of what's inside ${ }. Often $( ) was meant, or the script is run by sh instead of Bash."
category: Syntax errors
keywords: ["${}: bad substitution", "Bad substitution sh", "dash bad substitution", "zsh: bad substitution", "curly braces", "parameter expansion", "lowercase bash mac"]
related: [syntax/parameter-expansion, syntax/command-substitution, guides/bash-sh-zsh, syntax/variables]
exercises: [use-a-result, shout-or-whisper]
---

## What it means

`${name}` is replaced by the value of the variable `name`. Between the braces there may only be a name
and one of the operators that Bash knows, such as `${name:-default}`. This is neither:

```run
echo ${date +%A}
```

```output
-bash: ${date +%A}: bad substitution
```

## Braces instead of parentheses

`date +%A` is a command, it prints the day of the week. Its output comes from `$( )`, with round
brackets:

```run
echo "this year is $(date +%Y)"
```

```output
this year is …
```

| Written | Means |
|---|---|
| `${name}` | The value of a variable |
| `$(command)` | The output of a command |
| `$((1 + 2))` | The result of a calculation |

## A name that isn't allowed

Names of variables consist of letters, digits and `_`, and don't start with a digit. A dot, a space or a
second `$` isn't possible:

```run
echo "${first name}"
echo "${report.txt}"
echo "${$HOME}"
```

```output
-bash: ${first name}: bad substitution
-bash: ${report.txt}: bad substitution
-bash: ${$HOME}: bad substitution
```

Write `${first_name}`, `${report}.txt` and `${HOME}`: the brace ends where the name ends.

To use a variable whose name is in another variable, put a `!` in front:

```run
shop_port=8080
name=shop_port
echo "${!name}"
```

```output
8080
```

A dash gives no message but a surprise. `${shop-port}` means "the value of `shop`, or the text `port` if
it isn't set".

## It works in Bash, but not here

Many operators exist only in Bash. `sh` doesn't know them:

```run
cat > shout.sh <<'END'
name=lamp
echo "${name^^}"
END
bash shout.sh
sh shout.sh
```

```output
LAMP
shout.sh: line …: syntax error: bad substitution
```

On Debian and Ubuntu, `sh` is a small shell called dash, and the message is `Bad substitution`. The
script probably has `#!/bin/sh` in its first line, or it was started with `sh shout.sh`. Commands written
directly into a crontab or a `RUN` line of a Dockerfile are run by `sh` too. Change the first line to
`#!/bin/bash`, and run the script with `./shout.sh` or `bash shout.sh`.

These work in both: `${name:-default}`, `${name%.txt}`, `${name#shop_}` and `${#name}`. These need Bash:
`${name/old/new}`, `${name:0:3}`, `${name^^}`, `${!name}`, `${list[0]}`.

## On a Mac

Its own Bash is version 3.2, from 2007. `${name^^}` and `${name,,}` (upper and lower case) came later.
The shell in the Terminal is zsh, where `${name^^}` and `${!name}` are a `bad substitution` as well. To
change the case, use `tr`, which works everywhere:

```run
echo lamp | tr '[:lower:]' '[:upper:]'
```

```output
LAMP
```

Or install a current version (`brew install bash`) and start the script with `#!/usr/bin/env bash`.
