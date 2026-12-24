---
title: groupadd
description: Creates a group, so that several users can share files and rights.
category: Permissions and users
keywords: [create group, new group, add group, addgroup, user group, team permissions]
usage: groupadd [OPTION]... NAME
options:
  - flags: ["-g", "--gid"]
    arg: NUMBER
    text: Give the group this number instead of the next free one.
  - flags: ["-r", "--system"]
    text: Create a group for a service, with a low number.
  - flags: ["-f", "--force"]
    text: Succeed silently if the group already exists.
  - flags: ["-U", "--users"]
    arg: USERS
    text: Put these users into the new group, separated by commas.
related: [commands/usermod, commands/groups, commands/chgrp, commands/useradd, guides/permissions]
exercises: []
setup: |
  allow_sudo
  useradd -m -s /bin/bash ada
  useradd -m -s /bin/bash ben
---

## Create a group and fill it

A new group is empty. `usermod -aG` adds the members one by one:

```run
sudo groupadd shopteam
sudo usermod -aG shopteam ada
sudo usermod -aG shopteam ben
getent group shopteam
```

```output
shopteam:x:1003:ada,ben
```

`getent group` shows the name, an unused password field, the group's number and the members. Members
who are logged in have to log in again before it counts.

## Give the group something to share

A group does nothing on its own. It becomes useful when files belong to it:

```run
sudo mkdir -p /srv/catalogue
sudo chgrp shopteam /srv/catalogue
sudo chmod 2770 /srv/catalogue
ls -ld /srv/catalogue
```

```output
drwxrws--- 2 root shopteam … /srv/catalogue
```

Members may now create files there and read each other's, others may not even look. The `2` in `2770`
(the `s` in the listing) makes new files inside belong to `shopteam` too.

```run
sudo -u ada touch /srv/catalogue/lamps.txt
sudo -u ben stat -c '%U %G' /srv/catalogue/lamps.txt
```

```output
ada shopteam
```

To change each other's files, members also need `g+w` on them. See `umask` for how new files get that.

## In scripts

Creating a group twice is an error. `-f` makes it safe to repeat:

```run
sudo groupadd shopteam
sudo groupadd -f shopteam; echo "exit status: $?"
```

```output
groupadd: group 'shopteam' already exists
exit status: 0
```

## Rename, clean up

`sudo groupmod -n NEW OLD` renames a group, and `sudo groupdel NAME` deletes one. Files of a deleted
group stay and show only its number.

```run
sudo groupdel ada
```

```output
groupdel: cannot remove the primary group of user 'ada'
```

That's the group Ada got together with her account. It goes when the user goes.

## Usual mistakes

- **"Permission denied … cannot lock /etc/group"**: `sudo` is missing.
- **The same group with different numbers.** File systems store the number. If several servers share a
  network drive, create the group with the same `-g` everywhere.
- **`usermod -G` without `-a`** when adding members takes away their other groups.
