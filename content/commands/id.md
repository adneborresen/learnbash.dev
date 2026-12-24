---
title: id
description: Shows who you are to the system, with your user number and all the groups you belong to.
category: Permissions and users
keywords: [user id, uid, gid, which groups am I in, current user, am I root]
usage: id [OPTION]... [USER]...
options:
  - flags: ["-u", "--user"]
    text: Print only the user's number.
  - flags: ["-g", "--group"]
    text: Print only the number of the user's main group.
  - flags: ["-G", "--groups"]
    text: Print the numbers of all groups the user belongs to.
  - flags: ["-n", "--name"]
    text: Print names instead of numbers; use it together with -u, -g or -G.
  - flags: ["-r", "--real"]
    text: Print who started the process instead of whose rights it has; use it with -u, -g or -G.
related: [commands/whoami, commands/groups, commands/sudo, commands/usermod, guides/permissions]
exercises: [who-am-i, a-new-colleague, users-report]
setup: |
  allow_sudo
  groupadd shopteam
  groupadd accounts
  useradd -m -s /bin/bash ada
  usermod -aG shopteam,accounts ada
---

## Who am I?

```run
id
```

```output
uid=1000(learner) gid=1000(learner) groups=1000(learner)
```

`uid` is your user number, `gid` your main group, and `groups` all the groups you are in. The system
works with the numbers; the names in brackets come from `/etc/passwd` and `/etc/group`.

New files you create belong to your user and your main group. The other groups give you access to
files that belong to those groups.

## Another user

```run
id ada
```

```output
uid=1001(ada) gid=1003(ada) groups=1003(ada),1001(shopteam),1002(accounts)
```

This is the quickest way to see whether somebody is really in a group. A user number and a group
number have nothing to do with each other, even when they're the same.

## One piece of it

Useful in scripts: `-u` for the user, `-g` for the main group, `-G` for all groups. Add `-n` to get
names.

```run
id -un
id -Gn ada
```

```output
learner
ada shopteam accounts
```

Root always has the number 0, whatever its name. A script that needs root's rights can check for that
at the start:

```run
if [ "$(id -u)" -ne 0 ]; then echo "Please run this with sudo."; fi
sudo id -u
```

```output
Please run this with sudo.
0
```

In a Bash script, the variable `$EUID` has the same number without starting a program.

## Usual mistakes

- **`id` doesn't show a new group.** `id` alone shows what your current session has, and that is
  fixed at login. `id NAME` reads the user list again. If the group is in the second and not in the
  first, log out and in.
- **"no such user"**: the name is misspelt or the user doesn't exist on this machine. User names are
  case-sensitive.
- **Different numbers on two machines.** Disks and network drives store the number, not the name. If Ada
  is 1001 here and 1004 there, her files seem to belong to somebody else. Compare `id ada` on both.
