---
title: hostname
description: Shows the name of the machine you are working on.
category: Disk and system
keywords: [computer name, server name, which server am I on, change hostname, machine name, ip address, get hostname]
usage: hostname [OPTION]... [NAME]
options:
  - flags: ["-s"]
    text: Show only the part before the first dot.
  - flags: ["-f"]
    text: Show the full name with the domain, such as web01.example.com.
  - flags: ["-d"]
    text: Show only the domain.
  - flags: ["-i"]
    text: Show the address that belongs to the machine's name.
  - flags: ["-I"]
    text: Show all the machine's addresses. Small versions, such as BusyBox's, don't have it.
related: [commands/uname, commands/whoami, commands/ip, commands/ssh]
exercises: [wrong-host]
setup: |
  allow_sudo
---

## Which machine is this?

```run
hostname
```

```output
learnbash
```

The prompt usually shows it after the `@`. It's worth a look before you restart or delete anything:
with several SSH windows open, it's easy to be on the wrong server.

In Bash the variable `$HOSTNAME` has the same name. Scripts use either to say where a message comes
from:

```run
echo "$(hostname): backup done"
```

```output
learnbash: backup done
```

## The full name

`hostname -f` adds the domain, such as `web01.example.com`. It has to look that up, so it can fail or
take a while when the machine's name isn't in `/etc/hosts` or in DNS:
`hostname: Temporary failure in name resolution`.

## The addresses

On Debian, Ubuntu and Fedora, `hostname -I` prints all the machine's addresses. This practice machine
has a smaller version without `-I`. `ip address` works on every Linux.

## Change the name

`hostname NAME` changes it until the next restart:

```run
sudo hostname web01
hostname
```

```output
web01
```

The prompt changes in the next shell you open. To keep the name, use `hostnamectl` on systems with
systemd. It writes the name to `/etc/hostname` as well:

```sh
sudo hostnamectl set-hostname web01
```

Then check `/etc/hosts`. If the old name is in there, add or change it, or `sudo` complains with
"unable to resolve host". On a cloud server, that file may be written anew at every start.
[This page](/errors/unable-to-resolve-host/) says where to change it for good.

## Usual mistakes

- **Expecting others to find the new name.** The name is only the machine's own opinion. Other
  computers find it through DNS or their `/etc/hosts`.
- **Typing the name by accident.** `sudo hostname backup` renames the machine. To only look, give no
  argument.
- **`hostname -i` shows 127.0.0.1 or 127.0.1.1.** That's what `/etc/hosts` says about the name, not
  the address others use.
