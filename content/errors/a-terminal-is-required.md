---
title: "sudo: a terminal is required to read the password"
description: sudo wants to ask for a password, but nobody can type one there. Use ssh -t, let root run the job, or allow this one command without a password.
category: Running commands
keywords: ["a terminal is required to authenticate", "either use the -S option to read from standard input", "configure an askpass helper", "no tty present and no askpass program specified", "you must have a tty to run sudo", "sudo: a password is required", "interactive authentication is required", "Pseudo-terminal will not be allocated because stdin is not a terminal", "ssh run sudo command", "sudo in cron job", "sudo without password", "sudo in ci pipeline"]
related: [commands/sudo, commands/visudo, commands/ssh, guides/cron, errors/not-in-the-sudoers-file, howto/answer-questions-automatically]
exercises: [borrowed-powers, every-night-at-three]
setup: |
  printf '#!/bin/sh\necho "shop restarted"\n' > /usr/local/bin/restart-shop
  printf '#!/bin/sh\necho "backup done"\n' > /usr/local/bin/backup-shop
  chmod 755 /usr/local/bin/restart-shop /usr/local/bin/backup-shop
  printf '%s\n' 'Defaults:learner authenticate' 'learner ALL=(root) ALL' \
    'learner ALL=(root) NOPASSWD: /usr/local/bin/restart-shop ""' > /etc/sudoers.d/learner
  chmod 440 /etc/sudoers.d/learner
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

`sudo` asks for your password in the terminal. If there is none, it can't ask, and gives up. The usual case is `ssh`
with a command behind the name of the server:

```run
ssh web01 sudo backup-shop
```

```output
sudo: a terminal is required to read the password; either use ssh's -t option or configure an askpass helper
sudo: a password is required
```

The same happens in a cron job, in a CI pipeline, and behind a button of an editor that starts a command. The words
depend on the version of `sudo`:

| Message | Where |
|---|---|
| `… either use the -S option to read from standard input or configure an askpass helper` | most systems |
| `sudo: A terminal is required to authenticate` | [Ubuntu 26.04](/guides/ubuntu-26-04/) |
| `sudo: no tty present and no askpass program specified` | older ones, such as Ubuntu 18.04 |

An askpass helper is a program that asks in a window instead. That's for a desktop, and rarely what you need here.

A tty is another word for a terminal. `tty` shows whether there is one:

```run
ssh web01 tty
ssh -t web01 tty
```

```output
not a tty
/dev/pts/…
Connection to web01 closed.
```

## You're sitting in front of it: ssh -t

With `-t`, `ssh` opens a terminal on the server for this command. `sudo` can ask, and you type the password:

```sh
ssh -t web01 sudo backup-shop
```

There has to be a terminal at your end, too. With a here-document (`ssh web01 <<'END'`), the input of `ssh` is the
text and not the keyboard. Then, even with `-t`, you only get
`Pseudo-terminal will not be allocated because stdin is not a terminal.` Copy the script first, then start it:

```sh
scp setup.sh web01:
ssh -t web01 sudo bash setup.sh
```

## A job at night: let root run it

In a cron job, nobody is there to type. Leave out `sudo`, and put the job into the table of root:

```sh
sudo crontab -e
```

```
15 3 * * * /usr/local/bin/backup-shop
```

Everything in this table runs as root. So the script must belong to root, and nobody else may be able to change it. A
[service of systemd](/guides/run-a-script-as-a-service/) runs as root anyway, unless its file has a line with `User=`.

If only one step of a long script needs root, you can turn it round: root runs the job, and does the rest as an ordinary
user, with `sudo -u shop make-report`. Root needs no password for that.

## Allow one command without a password

A program that deploys the shop has to restart it afterwards, and only that. Give it a rule for exactly this command:

```sh
sudo visudo -f /etc/sudoers.d/deploy
```

```
deploy ALL=(root) NOPASSWD: /usr/local/bin/restart-shop ""
```

The `""` means "without arguments". The path is the full one, and [`visudo`](/commands/visudo/) checks the line before it
saves. On this machine, there is such a rule for you:

```run
ssh web01 sudo restart-shop
```

```output
shop restarted
```

`sudo -l` lists what you may do. With `-n`, it never asks:

```run
ssh web01 'sudo -n -l | tail -n 2'
```

```output
    (root) ALL
    (root) NOPASSWD: /usr/local/bin/restart-shop ""
```

**If it still asks**, `sudo` uses another rule, or none:

- When several rules fit, the last one counts. If `NOPASSWD:` comes first and then a rule such as `(root) ALL`, a
  password is needed again. Files in `/etc/sudoers.d` are read in alphabetical order.
- You start something else than the rule says: with an argument in spite of the `""`, or as `sudo bash restart-shop`.
- The file has a dot in its name, such as `deploy.conf`. `sudo` skips these without a word.

## In a script

`sudo -n` fails at once instead of asking. So a script can check at the start, and not stop half-way:

```run
if ! sudo -n backup-shop; then
  echo "please run this in a terminal" >&2
fi
```

```output
sudo: a password is required
please run this in a terminal
```

(Ubuntu 26.04 says `interactive authentication is required`.) If a person starts the script, put `sudo -v` at the top. It
asks for the password once, and `sudo` remembers that for some minutes.

In a container or a CI job, you're often root already. Then leave out `sudo`: it may not even be installed. If a
button in your editor starts the script, take the step with `sudo` out of it, or start it in the terminal of the
editor.

## "you must have a tty to run sudo"

```
sudo: sorry, you must have a tty to run sudo
```

This one isn't about the password. The setting `requiretty` forbids `sudo` without a terminal, even for commands with
`NOPASSWD:`. Older versions of Red Hat and CentOS came with it. Switch it off for the one user who needs it, again
with `visudo`:

```
Defaults:deploy !requiretty
```

## Usual mistakes

- **`echo 'password' | sudo -S …`.** The message itself mentions `-S`, and it works. But then the password is in the
  script, in the history and perhaps in a Git repository, and everybody who can read one of them can become root.
- **`deploy ALL=(ALL) NOPASSWD: ALL`.** Whoever gets into this account has the whole machine. Name the commands.
- **`ssh -t web01 sudo cat orders.csv > orders.csv`.** With a terminal, everything comes back the same way. The question
  for the password lands in the file, and every line gets a Windows line ending.
- **A rule for a script that `deploy` can change.** Then it's a rule for everything. The script must belong to root.
- **`ssh root@web01` as a way out.** On most servers it's switched off for a good reason.
