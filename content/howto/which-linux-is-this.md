---
title: How do I find out which Linux this is?
description: "See the name and version of the Linux distribution in /etc/os-release, use it in a script, and check the kernel and the processor."
category: Programs and the machine
keywords: [linux version, check ubuntu version, which distribution, os version, distro, os-release, lsb_release, kernel version, 64 bit, arm or x86]
related: [commands/uname, commands/source, commands/apt, guides/first-hour-on-a-server]
exercises: [where-things-live, choose-a-path]
---

```run
cat /etc/os-release
```

```output
NAME="Alpine Linux"
ID=alpine
VERSION_ID=3.…
PRETTY_NAME="Alpine Linux v3.…"
...
```

Nearly every Linux of the last ten years has this file, with the same names in it. On Ubuntu, the line `PRETTY_NAME`
says something like `Ubuntu 24.04.3 LTS`.

## In a script

The lines are assignments, so Bash can read the file with `.`. Inside `$( )`, the variables don't get in the way of
your own:

```run
cat > how-to-install.sh <<'END'
#!/bin/bash
system=$(. /etc/os-release && echo "$ID")
case $system in
  debian|ubuntu) echo "sudo apt install $1" ;;
  fedora|rhel)   echo "sudo dnf install $1" ;;
  arch)          echo "sudo pacman -S $1" ;;
  alpine)        echo "sudo apk add $1" ;;
  *)             echo "Unknown system: $system" >&2; exit 1 ;;
esac
END
bash how-to-install.sh jq
```

```output
sudo apk add jq
```

Relatives of these systems have a name of their own in `ID`, and `ID_LIKE` says what they're based on: `ubuntu debian`
for Linux Mint, `rhel centos fedora` for Rocky Linux.

## Which kernel, which processor?

```run
uname -r
uname -m
```

```output
6.…
i686
```

You need the second one to choose the right download:

| `uname -m` | Is |
|---|---|
| `x86_64` | a usual PC or server, 64 bits; downloads often call it `amd64` |
| `aarch64` | ARM with 64 bits, `arm64`: Raspberry Pi, many cloud servers |
| `i686` | an old PC with 32 bits, or this practice machine |

## Usual mistakes

- **`uname -a` to find the distribution.** It only knows the kernel. In a container, that's the kernel of the machine
  around it, while `/etc/os-release` describes the container.
- **`lsb_release: command not found`**: this program isn't installed everywhere. The file is.
- **No `/etc/os-release`**: it's probably not Linux. On a Mac, use `sw_vers`.
