---
title: su
description: Switches to another user, or to root, in the same terminal, with that user's password.
category: Permissions and users
keywords: [switch user, change user, become another user, become root, log in as, substitute user, "su: Authentication failure"]
usage: su [OPTION]... [-] [USER]
options:
  - flags: ["-", "-l"]
    text: Start a real login for the user, with their home folder and their settings.
  - flags: ["-c"]
    arg: COMMAND
    text: Run this one command as the user and come back.
  - flags: ["-s"]
    arg: SHELL
    text: Use this shell instead of the user's own, for example when that one is /sbin/nologin.
  - flags: ["-p", "-m"]
    text: Keep your own HOME, SHELL, USER and LOGNAME variables.
related: [commands/sudo, commands/whoami, commands/passwd, commands/id]
exercises: [as-someone-else]
setup: |
  allow_sudo
  useradd -m -s /bin/bash ada
  useradd -r -s /sbin/nologin shopapp
---

## Become another user

```sh
su - ada
```

`su` asks for **Ada's** password, then the prompt is hers: you're in her home folder, with her
settings. `exit` or Ctrl+D brings you back. Without a name, `su -` switches to root.

`su` relies on the other user's password. On Ubuntu and most cloud servers root has none, so `su -`
can't work there; people use `sudo` with their own password instead. When you may use `sudo`, it opens the
way to every user:

```sh
sudo su - ada      # the same as: sudo -iu ada
```

On this practice machine only that form works: `su` itself isn't allowed to switch here.

## The dash matters

With the dash (`su -`, or `su -l`) you get a complete login. Without it, you stay in the folder where you
were, and most variables, such as `PATH`, stay yours.

```run
sudo su - ada -c 'whoami; pwd'
sudo su ada -c 'whoami; pwd'
```

```output
ada
/home/ada
ada
/home/learner
```

Many "command not found" and "Permission denied" surprises after `su` come from the missing dash.
Use `su -` unless you have a reason not to.

## One command, then back

`-c` takes the whole command as one text, so quote it:

```run
sudo su - ada -c 'touch hello.txt && ls'
```

```output
hello.txt
```

`sudo -u ada COMMAND` needs less quoting, but stays in the current folder.

## Users that can't log in

Services run as users whose shell is `/sbin/nologin`, so nobody can work as them by accident:

```run
sudo su shopapp -c whoami
```

```output
This account is not available
```

Debian, Ubuntu and Fedora say "This account is currently not available."

To test something with a service's rights, name a shell with `-s`, or use `sudo -u`, which doesn't
need one:

```run
sudo su -s /bin/sh shopapp -c whoami
sudo -u shopapp whoami
```

```output
shopapp
shopapp
```

## Usual mistakes

- **"Authentication failure"**: `su` wants the password of the user you're switching *to*. If root
  has no password, use `sudo`.
- **`su` in a script.** It asks for a password and then waits. Lines after `su - ada` don't run as
  Ada: they run after her shell ends. Use `sudo -u ada COMMAND` for each command.
- **Forgetting who you are.** Shells pile up when you `su` back and forth. `whoami` tells you;
  leave with `exit` instead of another `su`.
