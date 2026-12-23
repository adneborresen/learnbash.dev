---
id: a-shorter-name
title: A shorter name
module: your-shell
concept: "Aliases, and the file that keeps your settings"
introduces: [alias, .bashrc]
reuses: [cd, pwd, ">>", nano, cat, quoting, type]
check: state
---

## Story

Leila checks new deliveries many times a day. Each time she types
`cd ~/shop/warehouse/deliveries/incoming`. She once made herself a short name for it, but the next
morning, in a new terminal, it was gone.

## Goal

In **every new terminal**, typing

```sh
incoming
```

takes Leila to `~/shop/warehouse/deliveries/incoming`, whatever folder she is in. Save the short
name in `~/.bashrc`, the file with the settings that Bash reads whenever a terminal opens.
Everything that is already in that file must stay.

To try it out, type `bash`. That starts a new shell, which reads the file again, like a new terminal
does. It takes a moment.

## Hint 1

Two parts: the line that gives a long command a short name, and the place where Bash finds that line
every time it starts. First get the short name to work here, then put the same line at the end of
the file.

## Hint 2

`alias NAME='LONG COMMAND'` makes a short name. There are no spaces around the `=`, and the quotes
keep the long command together. For the file, open `~/.bashrc` with `nano` and write the line below
everything else.

## Hint 3

The line is

```sh
alias incoming='cd ~/shop/warehouse/deliveries/incoming'
```

Put it on a line of its own at the end of `~/.bashrc` and save. Then type `bash`, `incoming` and
`pwd`.

## Explanation

An **alias** is a short name for a command. When it is the first word of what you type, Bash puts
the long version in its place. Anything after it stays: `alias ll='ls -l'` turns `ll ~/shop` into
`ls -l ~/shop`. `alias` alone lists the ones you have, and two were there already, the coloured `ls`
and `grep`.

Start the path with `~` or `/`. With `cd shop/warehouse/…` the alias would only work from the home
folder.

An alias that you type at the prompt lasts until you close the terminal, just like a variable. What
should be there every time goes into **`~/.bashrc`**. Bash runs the lines in it whenever it starts
an interactive shell, one where you type. So it is a list of commands, the same ones you could type
yourself:

| You want in every terminal | Line in `~/.bashrc` |
|---|---|
| a short name | `alias ll='ls -l'` |
| a variable for your programs | `export BRANCH=Porto` |
| your own folder of programs | `PATH="$HOME/bin:$PATH"` |

A change in the file doesn't reach terminals that are already open. Type `bash` for a new shell
(`exit` ends it again), or `source ~/.bashrc` to read the file into the one you have.

Where it goes wrong:

- **`>` instead of `>>`.** `echo … > ~/.bashrc` replaces the whole file: the coloured prompt and all
  other settings are gone. Before you edit such a file, make a copy: `cp ~/.bashrc ~/.bashrc.old`.
- **Lost quotes.** `echo alias incoming='cd ~/shop' >> ~/.bashrc` writes the line *without* the
  quotes, because your shell uses them up. In the editor you see what you get.
- **A missing quote at the end of the line** makes Bash read on and on for the other one. A new
  terminal then shows an error such as `unexpected EOF while looking for matching`.

The name starts with a dot, so `ls` doesn't show the file; `ls -a` does. When you log in, for
example on a server, Bash reads `~/.bash_profile` or `~/.profile` instead. On most systems that file
in turn reads `~/.bashrc`, as it does here. On a Mac, a new terminal reads `~/.zshrc`, because the
usual shell there is zsh.
