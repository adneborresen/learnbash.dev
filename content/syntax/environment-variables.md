---
title: "Environment variable: `export NAME=value`"
description: A variable that is passed on to every program you start. export turns an ordinary variable into one.
category: Variables and expansion
keywords: [export, env, set environment variable, PATH, "permanent variable", ".bashrc", printenv, "variable not visible in script"]
related: [commands/export, commands/env, syntax/variables, guides/startup-files, guides/where-commands-come-from]
exercises: [pass-it-on, find-your-own-commands]
setup: |
  cat > deploy.sh <<'END'
  #!/bin/bash
  echo "deploying to: ${TARGET:-nowhere}"
  END
  chmod +x deploy.sh
---

## Pass a variable on

A variable belongs to your shell. Programs and scripts that you start don't see it until you export it:

```run
TARGET=staging
./deploy.sh
export TARGET
./deploy.sh
```

```output
deploying to: nowhere
deploying to: staging
```

`export TARGET=staging` does both in one line. From then on, every change to `TARGET` is passed on as
well. `unset TARGET` removes the variable.

## For one command only

Write the assignment in front of the command. Your shell's own value doesn't change:

```run
TARGET=production ./deploy.sh
echo "still $TARGET"
```

```output
deploying to: production
still staging
```

You see this often with settings that a program reads: `LC_ALL=C sort names.txt` sorts by the plain
character codes.

## Look at them

`env` lists all of them, `echo "$NAME"` shows one:

```run
env | grep TARGET
echo "$HOME"
```

```output
TARGET=staging
/home/learner
```

Some that you'll meet everywhere:

| Name | What is in it |
|---|---|
| `PATH` | The folders where commands are looked for |
| `HOME` | Your home folder, the same as `~` |
| `USER` | Your user name |
| `PWD` | The current folder |
| `LANG`, `LC_ALL` | Language, sorting and number format |
| `EDITOR` | The editor that other programs open |
| `TZ` | The time zone, if it isn't the system's |

## Keep it for good

An export lasts until you close the terminal. To have it in every new one, add the line to `~/.bashrc`:

```run
echo 'export EDITOR=nano' >> ~/.bashrc
. ~/.bashrc
echo "$EDITOR"
```

```output
nano
```

`. FILE` runs the file in this shell. Terminals that you open from now on do it by themselves. On a Mac,
where Zsh is the usual shell, the file is `~/.zshrc`.

## Add a folder to `PATH`

Put the new folder in front of the old value or after it, never in its place:

```run
mkdir -p ~/bin
mv deploy.sh ~/bin/
export PATH="$HOME/bin:$PATH"
deploy.sh
```

```output
deploying to: staging
```

## It only goes one way

A program gets a copy. What it changes never comes back to the shell that started it:

```run
bash -c 'TARGET=nowhere'
echo "$TARGET"
```

```output
staging
```

So a script can't set variables for your terminal, or change its folder. If that's what you want, run it
with [`source`](/commands/source/), which doesn't start a new program.

## Usual mistakes

- **`export $TARGET`** exports a variable whose name is the *value* of `TARGET`. Write `export TARGET`.
- **`TARGET=test echo "$TARGET"`** prints the old value. Bash replaces `$TARGET` before the command
  starts.
- **It's gone with `sudo`.** `sudo` starts with a clean environment. Write `sudo TARGET=test ./deploy.sh`,
  if the rules on that machine allow it.
- **It's missing in cron.** Cron doesn't read `~/.bashrc`. Set the variable in the script.
- **Passwords.** Every program you start can read them, and an `export` line typed at the prompt stays in the
  history. Keep them in a file that only you can read.
