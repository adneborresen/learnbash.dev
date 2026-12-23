---
title: userdel
description: Deletes a user account, and with -r the home folder too. Look before you delete.
category: Permissions and users
keywords: [delete user, remove user, remove account, delete home directory, deluser]
usage: userdel [OPTION]... USER
options:
  - flags: ["-r", "--remove"]
    text: Delete the home folder and the user's mailbox as well.
  - flags: ["-f", "--force"]
    text: Delete the account even if the user is logged in, and files that belong to others.
related: [commands/useradd, commands/usermod, commands/groupadd, commands/find, commands/tar]
exercises: []
setup: |
  allow_sudo
  mkdir -p /srv/shop
  useradd -m -s /bin/bash ada
  useradd -m -s /bin/bash ben
  echo 'summer prices' > /home/ada/prices.txt
  echo 'banner' > /srv/shop/banner.txt
  chown -R ada: /home/ada /srv/shop/banner.txt
---

## Look first

Two questions before an account goes: does anything still run as this user, and which files belong to
them?

```run
ps -u ada
sudo find /home /srv -user ada
```

```output
  PID TTY          TIME CMD
/home/ada
/home/ada/prices.txt
/srv/shop/banner.txt
```

Nothing runs. There's a home folder, and one file outside it. On a real server search `/` with
`-xdev`, and look at the user's scheduled jobs with `sudo crontab -l -u ada`.

Keep what may be needed later:

```run
sudo tar -czf /root/ada-home.tar.gz -C /home ada
```

## Close it before you delete it

An account that is only closed can be opened again. This is often the better first step when
somebody leaves:

```run
sudo usermod -L -e 1 ada
```

## Delete the account

Without `-r`, the home folder stays:

```run
sudo userdel ada
ls -ln /home
```

```output
total 0
drwxr-xr-x 2 1001 1001 …  ada
drwxr-xr-x 2 1002 1002 …  ben
drwxr-xr-x … learner
```

The folder now belongs to the number 1001 instead of a name. The next new user may get that number,
and with it Ada's files. Give such files to somebody:

```run
sudo find /home /srv -nouser
sudo chown -R learner: /home/ada /srv/shop/banner.txt
```

```output
/home/ada
/home/ada/prices.txt
/srv/shop/banner.txt
```

## Delete the home folder too

There is no undo and no question. Do this only when you've looked at what's in it:

```run
sudo userdel -r ben
ls /home
```

```output
userdel: ben mail spool (/var/mail/ben) not found
ada
learner
```

The message only says that Ben had no mailbox. The account and `/home/ben` are gone.

## Usual mistakes

- **"user ada is currently used by process 2154"**: Ada is logged in or a program runs as her. Stop it
  with `sudo pkill -u ada`, then try again. That's safer than `-f`.
- **"group ada not removed because it has other members"**: `userdel` also deletes the user's own
  group, but not while others are in it.
- **Expecting files elsewhere to go.** `-r` only covers the home folder and the mailbox.
- **On Debian and Ubuntu** there's also `deluser ada`, which can make a backup:
  `sudo deluser --remove-home --backup ada`.
