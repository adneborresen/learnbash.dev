---
title: "TERM environment variable not set"
description: A program wants to use the screen, but doesn't know what kind of terminal it has. In cron there's none; over SSH the server may not know yours.
category: Running commands
keywords: ["tput: No value for $TERM and no -T specified", "Error opening terminal: xterm-kitty", "Error opening terminal: unknown", "xterm-ghostty unknown terminal type", "missing or unsuitable terminal", "terminal is not fully functional", "E558: Terminal entry not found in terminfo", "open terminal failed", "TERM environment variable is unset", "clear in cron", terminfo]
related: [commands/tput, howto/print-in-colour, commands/ssh, guides/cron, guides/scripts-in-containers-and-ci]
exercises: [works-here-not-there]
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh
  ssh-keygen -q -t ed25519 -N '' -C learner -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/*
---

## What it means

Programs that clear the screen, move the cursor or use colours have to know what kind of terminal they write to. Its name is in
the variable `TERM`. Without it, most give up. `env -u` takes the variable away for one command:

```run
echo "$TERM"
env -u TERM clear
env -u TERM tput bold
```

```output
xterm-256color
TERM environment variable not set.
tput: No value for $TERM and no -T specified
```

There are two different cases, and the message says which one you have:

| Message | Case |
|---|---|
| `TERM environment variable not set.` | [There's no terminal](#in-a-script-cron-a-service-or-ci) |
| `tput: No value for $TERM and no -T specified` | |
| `Error opening terminal: unknown.` | |
| `'xterm-kitty': unknown terminal type.` | [This machine doesn't know yours](#unknown-terminal-type) |
| `tput: unknown terminal "xterm-kitty"` | |
| `Error opening terminal: xterm-kitty.` | |
| `missing or unsuitable terminal: xterm-kitty` | |

`WARNING: terminal is not fully functional`, from `less`, `man` or `git log`, can be either. Newer versions of `top` end without a
word in both.

## In a script: cron, a service or CI

Nobody is watching there, so there's nothing to clear and no use for colours. Don't invent a `TERM`. Do these things only if
the output goes to a terminal, which `[[ -t 1 ]]` finds out:

```run
cat > report.sh <<'END'
#!/bin/bash
if [[ -t 1 ]]; then
  clear
fi
echo "214 orders"
END
env -u TERM bash report.sh > report.txt
cat report.txt
```

```output
214 orders
```

[How do I print text in colour?](/howto/print-in-colour/) shows the same for `tput`. For `top` there's `top -b -n 1`, which prints
plain text and needs no terminal.

`echo` doesn't show the problem. When the variable is missing, Bash sets one for itself, with the name of a terminal that can do
nothing, and doesn't pass it on to other programs:

```run
env -u TERM bash -c 'echo "TERM is $TERM"; clear'
```

```output
TERM is dumb
TERM environment variable not set.
```

## Over SSH and in containers

A single command sent over SSH gets no terminal, and so no `TERM`. `-t` asks for one:

```run
ssh web01 clear
ssh -t web01 'echo "TERM is $TERM"'
```

```output
TERM environment variable not set.
TERM is xterm-256color
Connection to web01 closed.
```

Docker does the same. Write `docker exec -it web top`, not `docker exec web top`: with `-t`, the container gets a terminal and
`TERM=xterm`.

If the message appears with every `scp` or `ssh web01 COMMAND`, there's a `clear` or `tput` in the `~/.bashrc` on the server.
Put it below the line that ends the file for everything but a real session: `[[ $- == *i* ]] || return`.

## Unknown terminal type

The variable is set, but this machine has no description of a terminal with that name. It happens after `ssh` from a newer
terminal, such as kitty or Ghostty, to a server. `ssh` passes on the name, but not the description:

```run
TERM=xterm-kitty clear
TERM=xterm-kitty tput colors
```

```output
'xterm-kitty': unknown terminal type.
tput: unknown terminal "xterm-kitty"
```

**For now**, take a name that every machine knows. Nearly all terminals of today understand it:

```run
export TERM=xterm-256color
tput colors
```

```output
256
```

**For good**, teach it to the server. This sends the description of the terminal you're sitting at, and saves it there in
`~/.terminfo`. Type it on your own computer:

```sh
infocmp -x | ssh web01 -- tic -x -
```

In kitty, `kitten ssh web01` does that by itself.

If you can't or don't want to change the server, let `ssh` give another name, in `~/.ssh/config` (OpenSSH 8.7 or later):

```
Host web01
  SetEnv TERM=xterm-256color
```

Debian and Ubuntu also have packages with more descriptions: `kitty-terminfo` for kitty, and `ncurses-term` for many others.

### It works, but not with `sudo`

`sudo` keeps the name, but root doesn't look into your `~/.terminfo`. Install the description for everybody, on the server:

```sh
infocmp -x | sudo tic -x -
```

## Usual mistakes

- **`export TERM=xterm` in a script**, to silence the message. Now `tput` and `clear` write their invisible characters into the log
  and the mail of the cron job.
- **`export TERM=…` in `~/.bashrc`.** It's true for the terminal you had on that day, and wrong in the next one. Inside
  [`tmux`](/commands/tmux/), `TERM` has to begin with `tmux` or `screen`.
- **`TERM=dumb` or `vt100`.** The message is gone, but so are the colours, and more.
