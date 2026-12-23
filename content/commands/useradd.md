---
title: useradd
description: Creates a user account, with a home folder, a login shell and groups if you ask for them.
category: Permissions and users
keywords: [create user, add user, new account, adduser, system user, user with home directory]
usage: useradd [OPTION]... NAME
options:
  - flags: ["-m", "--create-home"]
    text: Create the user's home folder.
  - flags: ["-s", "--shell"]
    arg: SHELL
    text: Set the shell the user gets at login, such as /bin/bash.
  - flags: ["-G", "--groups"]
    arg: GROUPS
    text: Add the user to these extra groups, separated by commas.
  - flags: ["-g", "--gid"]
    arg: GROUP
    text: Make this existing group the user's main group.
  - flags: ["-c", "--comment"]
    arg: TEXT
    text: Store the person's full name or a note.
  - flags: ["-p", "--password"]
    arg: ENCRYPTED
    text: Store this already encrypted password; a plain one does not work here.
  - flags: ["-u", "--uid"]
    arg: NUMBER
    text: Give the user this number instead of the next free one.
  - flags: ["-d", "--home-dir"]
    arg: FOLDER
    text: Use this as the home folder instead of /home and the name.
  - flags: ["-r", "--system"]
    text: Create an account for a service, not for a person.
  - flags: ["-e", "--expiredate"]
    arg: DATE
    text: Close the account on this day, written as 2027-01-31.
  - flags: ["-M", "--no-create-home"]
    text: Do not create a home folder, even if the system's settings say so.
  - flags: ["-U", "--user-group"]
    text: Also create a group with the user's name and make it the main group.
  - flags: ["-N", "--no-user-group"]
    text: Do not create a group with the user's name.
related: [commands/passwd, commands/usermod, commands/userdel, commands/groupadd, guides/permissions]
exercises: [a-new-colleague, the-user-list]
setup: |
  allow_sudo
  groupadd shopteam
---

## Create an account for a person

```run
sudo useradd -m -s /bin/bash -c 'Ada Marsh' ada
id ada
```

```output
uid=1001(ada) gid=1002(ada) groups=1002(ada)
```

`-m` creates the home folder and `-s` sets the shell. Without `-m` there may be no home folder, and
without `-s` the user gets the system's default shell, which may be a very basic one. `useradd` says
nothing when all went well.

The account has no usable password yet, so nobody can log in with one. Set it with `passwd`, or give
the user an SSH key instead:

```sh
sudo passwd ada
```

## Check the result

Each user is one line in `/etc/passwd`: name, a placeholder for the password, user number, group
number, full name, home folder, shell.

```run
getent passwd ada
```

```output
ada:x:1001:1002:Ada Marsh:/home/ada:/bin/bash
```

## With groups from the start

`-G` takes extra groups, separated by commas without spaces. They must exist already:

```run
sudo useradd -m -s /bin/bash -G shopteam,users ben
id -Gn ben
```

```output
ben users shopteam
```

For a user who already exists, use `usermod -aG`.

## An account for a service

A web application should have its own user, so that a break-in reaches only its files. `-r` makes a
system account with a low number, without a home folder, and `nologin` as the shell keeps people out:

```run
sudo useradd -r -s /sbin/nologin shopapp
getent passwd shopapp
```

```output
shopapp:x:…:…::/home/shopapp:/sbin/nologin
```

On Debian and Ubuntu the program is `/usr/sbin/nologin`.

## useradd or adduser?

`useradd` exists on nearly every Linux system and asks nothing, which suits scripts. On Debian and Ubuntu
`adduser ada` is friendlier by hand: it creates the home folder and asks for a password and the
name. On Fedora, `adduser` is only another name for `useradd`. The two take different options.

## Usual mistakes

- **No home folder.** The `-m` was forgotten. Copy the one every new user gets, and give it away:
  `sudo cp -r /etc/skel /home/ada`, then `sudo chown -R ada: /home/ada`. If there is no `/etc/skel`, as on
  this practice machine, start with `sudo mkdir /home/ada`.
- **`-p` with the plain password.** It wants an already encrypted one, and other users can see it in
  the process list while the command runs. Use `passwd`.
- **"Permission denied … cannot lock /etc/passwd"**: `sudo` is missing.
- **"user 'ada' already exists"**: check who that is with `id ada` before you change anything.
