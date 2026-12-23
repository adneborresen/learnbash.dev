---
title: getent
description: "Looks up users, groups, host names and ports the way programs on this machine see them, wherever the answer comes from."
category: Permissions and users
keywords: [does user exist, check if user exists, list members of a group, home folder of a user, who is in a group, resolve host name, ldap users, "/etc/passwd", nsswitch, which port number, user id to name]
usage: getent DATABASE [KEY]...
options:
  - flags: ["-s", "--service"]
    arg: SOURCE
    text: "Ask only this source, such as files or dns. This is an option of Debian, Ubuntu and Fedora; Alpine's version doesn't have it."
related: [commands/id, commands/dig, commands/useradd, howto/list-all-users, guides/networking-basics]
exercises: [the-user-list, names-and-addresses]
setup: |
  groupadd -g 1200 shopteam
  useradd -m -u 1001 -c 'Ada King' -s /bin/bash -G shopteam ada
  useradd -m -u 1002 -c 'Sam Reed' -s /bin/bash -G shopteam sam
  useradd -m -u 1003 -c 'Ben Hall' -s /bin/bash -g shopteam ben
  host_names shop.internal
---

## Look up a user or a group

Say in which list to look, and then for what:

```run
getent passwd ada
getent group shopteam
```

```output
ada:x:1001:1001:Ada King:/home/ada:/bin/bash
shopteam:x:1200:ada,sam
```

The lines look like those in the file `/etc/passwd`: name, an `x` where the password used to be, number of the
user, number of the group, full name, home folder, shell. For a group, the members are after the last colon.

You can also give a number, for example when `ls -l` shows only a number instead of a name:

```run
getent passwd 1002
```

```output
sam:x:1002:1002:Sam Reed:/home/sam:/bin/bash
```

## Why not search `/etc/passwd`?

In many companies, people aren't in that file at all. They're in a central directory (LDAP or Active Directory), and
the machine asks there. `getent` goes through all the sources that this machine uses, in the same way as `login`, `ssh` and
`sudo` do. If `getent passwd ada` prints nothing, Ada doesn't exist for them either.

Which sources there are, and in which order, is in `/etc/nsswitch.conf` on most systems:

```
passwd:         files sss
group:          files sss
hosts:          files dns
```

`files` are the files in `/etc`, `sss` is a central directory, `dns` the name servers.

Besides, `grep ada /etc/passwd` also finds `adam` and everybody whose name or folder contains `ada`. `getent` compares the
whole name.

## Which address does a name have?

```run
getent ahosts shop.internal
```

```output
127.0.0.1       STREAM shop.internal
127.0.0.1       DGRAM  shop.internal
```

This is the address that `curl` or `ssh` would use. They look into `/etc/hosts` first and ask DNS only if there's nothing.
[`dig`](/commands/dig/) asks DNS and never sees that file. If the two disagree, there's a line in `/etc/hosts`.

`ahosts` shows all addresses, in the order in which programs try them. There are two or three lines for each, one for every
kind of connection. `getent hosts NAME` is shorter, but if a name has an IPv6 address, it shows only that one.

## Other lists

| Command | Answers |
|---|---|
| `getent passwd` | all users |
| `getent group` | all groups |
| `getent ahostsv4 NAME` | only the IPv4 addresses |
| `getent hosts 203.0.113.10` | which name belongs to an address |
| `getent services 5432` | what a port is usually used for |
| `sudo getent shadow NAME` | the hash of the password, and until when it's valid |

```run
getent services 5432 https
```

```output
postgresql         5432/tcp  postgresql
https               443/tcp  https
```

## In scripts

`getent` succeeds when it finds something, and fails with exit status 2 when it doesn't:

```run
for name in ada sma; do
  if getent passwd "$name" > /dev/null; then
    echo "$name exists"
  else
    echo "$name doesn't exist"
  fi
done
```

```output
ada exists
sma doesn't exist
```

This finds the home folder of somebody else. Not every home is `/home/NAME`:

```run
home=$(getent passwd ada | cut -d : -f 6)
echo "$home"
```

```output
/home/ada
```

## Usual mistakes

- **Nothing is printed.** That is the answer: there's no such user, group or name. Check the exit status with `echo $?`.
- **Somebody is missing in a group.** The list has only those who were added to it. For Ben, `shopteam` is the main group, and
  that's stored with the user. `id ben` shows it.
- **`getent passwd` doesn't list everybody.** Many central directories don't hand out the whole list. Ask for one name.
- **`getent ada`** gives an error, because the first word must be the list: `getent passwd ada`.
- **A change in the directory isn't visible yet.** The machine remembers answers for a while. With `sss`,
  `sudo sss_cache -E` makes it ask again.
- **"command not found" on a Mac.** Use `dscl . -read /Users/ada` or `dscacheutil -q host -a name shop.internal`.
