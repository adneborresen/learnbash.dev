---
title: Where commands come from
description: "How Bash finds the command you type: aliases, functions, built-ins and the folders in PATH, and how to add commands of your own."
category: Understand the shell
keywords: [PATH variable, add to path, which command runs, type command, own commands, ~/bin, local bin, wrong version runs, add directory to path]
related: [commands/type, errors/command-not-found, commands/alias, syntax/environment-variables, guides/startup-files]
exercises: [which-one-runs, find-your-own-commands, a-shorter-name, command-vanished]
setup: |
  printf '#!/bin/bash\necho "Shop is open until 17:00"\n' > hours
  chmod +x hours
---

You type `sort`, and something runs. Bash looks in five places, in this order, and takes the first
match:

1. **Aliases**: short names for a line you'd rather not type in full.
2. **Keywords**: parts of the language, such as `if` and `for`.
3. **Functions**: defined in your settings or your script.
4. **Built-ins**: commands that are part of Bash, such as `cd` and `echo`.
5. **Programs**: files in the folders that are listed in `PATH`.

Most commands are the last kind: ordinary files.

## Ask Bash: `type`

```run
type sort
type cd
type ls
type if
```

```output
sort is /usr/bin/sort
cd is a shell builtin
ls is aliased to `ls --color=auto'
if is a shell keyword
```

`type -a` shows all of them, the one that wins first. `echo` exists twice, and you normally use the
built-in one:

```run
type -a echo
```

```output
echo is a shell builtin
echo is /bin/echo
```

[`which`](/commands/which/) only looks for programs. On most systems it doesn't see built-ins,
functions and aliases, so its answer can be wrong. Prefer `type`.

## The list of folders: `PATH`

```run
echo "$PATH"
```

```output
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
```

The folders are separated by colons. Bash looks in them from left to right for a file with the name
you typed that may be executed. If there's none, you get [command not
found](/errors/command-not-found/).

The current folder isn't in the list, for good reason. Otherwise somebody could leave a file called
`ls` in a shared folder and wait for you to look around there. So for a program in the current
folder, say where it is:

```run
hours
./hours
```

```output
-bash: hours: command not found
Shop is open until 17:00
```

A name with a slash in it is never searched for. It's a path, and Bash takes it as it is.

## Make your own commands

Put your scripts in one folder, and add that folder to `PATH`. The usual place is `~/bin` or
`~/.local/bin`.

```run
mkdir -p ~/bin
mv hours ~/bin
PATH="$HOME/bin:$PATH"
hours
```

```output
Shop is open until 17:00
```

`:$PATH` at the end keeps the old list. If you forget it, no command is found any more; close the
terminal and open a new one.

The change lasts until you close the shell. To keep it, add the same line to `~/.bashrc`:

```sh
PATH="$HOME/bin:$PATH"
```

On Ubuntu and Debian, `~/bin` and `~/.local/bin` are added for you when you log in, if they exist at
that moment. Create the folder, then log out and in again.

Scripts for everybody on the machine belong in `/usr/local/bin`. It's in the `PATH` of all users.

## Which one wins?

Because your folder is at the front, a command there comes before a system command with the same
name. That can be what you want, and it can be a trap:

```run
printf '#!/bin/bash\necho "not the real sort"\n' > ~/bin/sort
chmod +x ~/bin/sort
type -a sort
sort < /dev/null
```

```output
sort is /home/learner/bin/sort
sort is /usr/bin/sort
not the real sort
```

Choose names that don't exist yet: `type NAME` tells you. For the original, once, use its full path:

```run
/usr/bin/sort <<< "one line"
rm ~/bin/sort
```

```output
one line
```

## Bash remembers

After the first search, Bash remembers where a program is. When you've moved or removed the file, it
may still look in the old place:

```run
sort <<< "one line"
```

```output
-bash: /home/learner/bin/sort: No such file or directory
```

`hash -r` makes it forget everything and search again. A new shell does too.

```run
hash -r
sort <<< "one line"
```

```output
one line
```

## Skip an alias or a function

Your `ls` is an alias. Three ways to get the program itself for once:

| Written | Skips |
|---|---|
| `\ls` | Aliases |
| `command ls` | Aliases and functions |
| `/bin/ls` | Everything: this file and no other |

`command` is useful inside a function that has the name of the command it improves:

```run
mkdir() { command mkdir -pv "$@"; }
mkdir ~/archive/2026
unset -f mkdir
```

```output
mkdir: created directory '/home/learner/archive'
mkdir: created directory '/home/learner/archive/2026'
```

Without `command`, the function would call itself for ever. `unset -f` removes it again.

## In scripts

A script doesn't see your aliases, nor your functions. It gets `PATH`, because that's an exported
variable, but not from everywhere: cron and services start with a short one. Set it at the top when
that matters:

```sh
#!/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
```

To check that a program is there before you need it, use `command -v`. It prints the path, and fails
if there's nothing with that name:

```run
if ! command -v git > /dev/null; then
  echo "git isn't installed" >&2
fi
```

```output
git isn't installed
```

## When the wrong version runs

You installed a newer version and the old one still answers. Work through this list:

1. `type -a NAME`: which files are there, and which one comes first?
2. `echo "$PATH"`: is the folder of the new one in the list, and before the other?
3. `hash -r`: does Bash remember the old place?
4. `NAME --version` in a new terminal: are your settings read? See [startup
   files](/guides/startup-files/).

With `sudo`, another list applies on most systems: `secure_path` in its settings. A command from
`~/bin` needs its full path there: `sudo ~/bin/hours`.
