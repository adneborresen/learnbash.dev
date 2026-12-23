---
title: How do I list all users?
description: "List the user accounts of a Linux machine, tell people from system accounts, and see who may use sudo and who is logged in."
category: Programs and the machine
keywords: [list users linux, show all users, user accounts, /etc/passwd, getent passwd, who has sudo, sudo users, system accounts, who is logged in, uid 1000]
related: [commands/getent, commands/id, commands/useradd, commands/last, guides/first-hour-on-a-server, howto/was-my-server-hacked]
exercises: [the-user-list]
setup: |
  allow_sudo
  useradd -m -u 1001 -s /bin/bash ada
  useradd -m -u 1002 -s /bin/bash sam
  useradd -r -u 990 -s /sbin/nologin shopdb
  getent group sudo > /dev/null || groupadd -r sudo
  usermod -aG sudo ada
  echo '%sudo ALL=(ALL:ALL) ALL' > /etc/sudoers.d/sudo
  chmod 440 /etc/sudoers.d/sudo
---

```run
getent passwd | awk -F: '$3 >= 1000 && $3 < 60000 { print $1 }'
```

```output
learner
ada
sam
```

These are the people. `getent passwd` lists every account, one per line, and `awk` prints the names of those whose number
is between 1000 and 60000. For all accounts, leave out the part with `awk`.

## People and system accounts

Most accounts aren't people. Services such as a database or a mail server run under a name of their own, so that a
broken one can't touch everything:

```run
getent passwd shopdb ada
```

```output
shopdb:x:990:990::/home/shopdb:/sbin/nologin
ada:x:1001:1001::/home/ada:/bin/bash
```

The fields are separated by colons: the name, an `x` where the password used to be, the number of the user, the number of
the group, a comment, the home folder and the shell. Two of them tell you what kind of account it is:

- **The number.** Linux gives system accounts numbers below 1000, and people numbers from 1000 on. `root` is 0. `nobody`,
  usually 65534, isn't a person either.
- **The shell.** If it's `nologin` or `false`, nobody can log in and get a prompt.

## Who may use sudo?

Usually the members of one group. It's called `sudo` on Debian and Ubuntu, and `wheel` on Fedora and Red Hat:

```run
getent group sudo wheel
```

```output
sudo:x:…:ada
wheel:x:…:root
```

The members are after the last colon. But a rule can also be for a single person, in `/etc/sudoers` or in a file in
`/etc/sudoers.d/`. `sudo` itself knows for sure. It only tells you about others if you may do everything yourself:

```run
sudo -l -U ada | tail -n 2
sudo -l -U sam
```

```output
User ada may run the following commands on learnbash:
    (ALL : ALL) ALL
User sam is not allowed to run sudo on learnbash.
```

## Who is logged in?

`w` shows who is logged in at the moment and what they're doing, and [`last`](/commands/last/) who was here before.

## In a script

Let `read` split the lines at the colons:

```run
getent passwd | while IFS=: read -r name _ uid _ _ home _; do
  (( uid >= 1000 && uid < 60000 )) && echo "$name lives in $home"
done
```

```output
learner lives in /home/learner
ada lives in /home/ada
sam lives in /home/sam
```

## Usual mistakes

- **`ls /home`** shows folders, not accounts. The folder of somebody who left may still be there, and an account can have
  its folder elsewhere, or none.
- **`cat /etc/passwd`** only has the accounts of this machine. In a company, they often come from a central directory.
  `getent` asks that too, but many directories don't hand out the whole list. `getent passwd ada` still finds one person.
- **`users` and `who`** only list those who are logged in now.
- **On a Mac**, there's no `getent`, and people aren't in `/etc/passwd`. `dscl . list /Users` lists them, together
  with the system accounts: the names that begin with `_`, and `daemon`, `nobody` and `root`.
