---
title: "Startup files: .bashrc, .bash_profile and the others"
description: Which files Bash reads when it starts, why a setting works in one window and not in another, and where to put yours.
category: Understand the shell
keywords: [bashrc vs bash_profile, bash configuration, dotfiles, login shell, interactive shell, make alias permanent, reload bashrc, .profile, reset bashrc, restore default bashrc]
related: [commands/alias, commands/export, guides/where-commands-come-from, commands/source, guides/terminal-shell-bash]
exercises: [a-shorter-name, find-your-own-commands, desk-setup, command-vanished]
---

An alias or variable you set at the prompt is gone when you close the shell. To keep it, you write
it into a file that Bash reads each time it starts. There are several, because Bash starts in
several ways.

**The short answer:** put your settings in `~/.bashrc`, and make sure that `~/.bash_profile` or
`~/.profile` reads it. On Ubuntu, Debian and this machine that's already so.

## Which file is read when

| Bash is started | It reads |
|---|---|
| By a terminal window on Linux | `~/.bashrc` |
| As a login shell: over SSH, on the console, by Terminal on macOS | `/etc/profile`, then the first it finds of `~/.bash_profile`, `~/.bash_login`, `~/.profile` |
| To run one command over SSH: `ssh web01 uptime` | `~/.bashrc`, on most systems |
| To run a script | None of them |
| By cron or a service | None of them |

Two words from the manual describe this. A shell is *interactive* when a person types into it. It's
a *login shell* when it's the first one after logging in. Bash itself can tell you:

```run
shopt -q login_shell && echo "login shell"
[[ $- == *i* ]] && echo "interactive"
```

```output
login shell
interactive
```

`$-` contains one letter for each option that is on, and `i` stands for interactive.

## Watch it happen

Add a line to each of the two files that says so:

```run
echo 'echo "(.bashrc)"' >> ~/.bashrc
echo 'echo "(.bash_profile)"' >> ~/.bash_profile
```

Now start Bash in three ways. `-i` makes it interactive, `-l` a login shell, `-c` gives it a command
to run:

```run
bash -i -c 'echo "in a new window"'
```

```output
(.bashrc)
in a new window
```

```run
bash -l -i -c 'echo "after logging in"'
```

```output
(.bashrc)
(.bash_profile)
after logging in
```

```run
bash -c 'echo "in a script"'
```

```output
in a script
```

The login shell read both, but only because `~/.bash_profile` on this machine contains this line:

```run
grep '^\[' ~/.bash_profile
```

```output
[ -f ~/.bashrc ] && . ~/.bashrc
```

If your settings work in a window but not over SSH, that line is missing. Add it.

## Take the lines out again

`head -n -1` prints a file without its last line:

```run
head -n -1 ~/.bashrc > new-rc && cat new-rc > ~/.bashrc
head -n -1 ~/.bash_profile > new-rc && cat new-rc > ~/.bash_profile
rm new-rc
bash -i -c 'echo "quiet again"'
```

```output
quiet again
```

## What goes where

**`~/.bashrc`**: everything for typing: aliases, functions, the [prompt](/prompt/), history settings, `shopt`
options.

**`~/.bash_profile`** (or `~/.profile`): the line that reads `~/.bashrc`, and variables that
programs outside the terminal should see too. On many Linux desktops, `~/.profile` is read when you
log in, before any window opens.

If `~/.bash_profile` exists, Bash ignores `~/.profile`. Some installers create a new
`~/.bash_profile` and so switch off the `~/.profile` that was working. If your settings stop working
after an installation, look for that.

A useful `~/.bashrc` can be short:

```sh
# Only for shells that a person types into
[[ $- == *i* ]] || return

PATH="$HOME/bin:$PATH"
export EDITOR=nano

HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth      # no repeats in a row, nothing that starts with a space
shopt -s histappend         # several windows don't overwrite each other's history

alias ll='ls -lh'
alias ..='cd ..'
```

The file that comes with your system has more in it. Add your lines at the end instead of replacing
it.

## Try a change

A shell that is already open doesn't notice that the file has changed. Read it again with `.` (or
`source`, the same):

```run
echo "alias ll='ls -lh'" >> ~/.bashrc
. ~/.bashrc
type ll
```

```output
ll is aliased to `ls -lh'
```

Running it as a script, `bash ~/.bashrc`, does nothing useful: the script gets a shell of its own,
and that shell ends.

A mistake in this file can make every new shell complain, or even close at once. So after a change,
keep the old window open and try a new one. `bash -n ~/.bashrc` finds syntax errors without running
anything. If a new window closes at once, repair the file in the old one, or start `bash --norc`,
which doesn't read it.

## Back to the original

When an account is made, it gets its `~/.bashrc` from the folder `/etc/skel`. There the original still is:

```sh
mv ~/.bashrc ~/bashrc.old
cp /etc/skel/.bashrc ~/
```

Then open a new terminal, and take over from `~/bashrc.old` what you still want.

## Scripts and cron don't read any of this

A script knows no aliases, and none of the variables in `~/.bashrc` that aren't exported. That's
good: it works the same for everybody. Whatever a script needs, it should set itself.

Cron jobs and services don't even get your `PATH`. The [guide to cron](/guides/cron/) shows what to
do.

A command sent over SSH, such as `ssh web01 hours`, is a case in between. `~/.bashrc` is read, but on
Ubuntu and Debian it stops at its first lines when nobody is typing. So a `PATH` that you set at the
end of the file is missing. Give the full path of the command, or set `PATH` above those lines.

## Settings for all users

`/etc/profile` and the files in `/etc/profile.d/` apply to everybody's login shells. Debian and
Ubuntu also read `/etc/bash.bashrc` for interactive shells. For your own account, leave those alone.

## Usual mistakes

- **Printing something in `~/.bashrc`.** `scp` and `rsync` start a shell on the other machine and
  talk to it; an `echo` in between breaks them. Print only after the line that tests for `i`.
- **`~` in quotes.** `PATH="$PATH:~/bin"` puts a real `~` into the list. Bash understands it there,
  other programs don't. Write `$HOME`.
- **zsh doesn't read these files.** On a Mac, the file is `~/.zshrc`.
- **A setting for one project in `~/.bashrc`.** It's better in a file in that project, read with
  `. ./settings.sh` when you need it.
