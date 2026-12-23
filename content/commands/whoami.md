---
title: whoami
description: Prints the name of the user you are working as at the moment.
category: Permissions and users
keywords: [current user, user name, which user am I, am I root, logged in as, get username]
usage: whoami
options: []
related: [commands/id, commands/who, commands/sudo, commands/groups]
exercises: [who-am-i, as-someone-else]
setup: |
  allow_sudo
  useradd -m -s /bin/bash ada
---

## Your user name

```run
whoami
```

```output
learner
```

Often the prompt shows it too, in front of the `@`. `whoami` helps when it doesn't, or when you have
changed user and aren't sure where you ended up.

## Who a command runs as

`whoami` prints the user whose rights it runs with. With `sudo` that is root, or the user you name:

```run
sudo whoami
sudo -u ada whoami
```

```output
root
ada
```

That is a harmless way to test `sudo` itself: if it prints `root`, `sudo` works.

## whoami, who and id

| Command | Answers |
|---|---|
| `whoami` | Which user am I working as? |
| `id` | The same, with numbers and groups |
| `who` | Who is logged in on this machine? |
| `logname` | Which user did I log in as at first? |

`id -un` prints exactly what `whoami` prints.

## In scripts

`$USER` usually has the same name, but it's an ordinary variable: anything can change it, and cron may
not set it at all. When it matters, ask the system:

```run
USER=somebody
echo "$USER"
whoami
```

```output
somebody
learner
```

To check for root, compare the number instead of the name: `[ "$(id -u)" -eq 0 ]`.

## Usual mistakes

- **`who am i`** with spaces is a different command. It shows your login with the terminal and the
  time, and prints nothing when the session isn't recorded as a login.
- **A name you don't expect in a job's log**: cron jobs, web servers and other services run as their
  own user. Put `whoami` or `id` in the script to see which, and give that user the rights it needs.
