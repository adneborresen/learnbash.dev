---
title: uname
description: Shows which kernel and which kind of processor the system has.
category: Disk and system
keywords: [linux version, kernel version, architecture, 32 or 64 bit, x86_64, arm64, which linux]
usage: uname [OPTION]...
options:
  - flags: ["-a", "--all"]
    text: Show everything on one line.
  - flags: ["-r", "--kernel-release"]
    text: Show the version of the kernel.
  - flags: ["-m", "--machine"]
    text: Show the kind of processor, such as x86_64 or aarch64.
  - flags: ["-s", "--kernel-name"]
    text: Show the name of the kernel, such as Linux or Darwin (macOS).
  - flags: ["-n", "--nodename"]
    text: Show the machine's name.
  - flags: ["-o", "--operating-system"]
    text: Show the operating system, such as GNU/Linux.
related: [commands/hostname, commands/uptime, commands/lsblk, commands/apt]
exercises: []
---

## The kernel version

```run
uname -r
```

```output
6.…-virt
```

That's the version of the kernel, the core of the system. It isn't the version of Ubuntu or Debian.

## Which Linux is it?

That's in a file, on every current system:

```run
grep PRETTY_NAME /etc/os-release
```

```output
PRETTY_NAME="Alpine Linux …"
```

On an Ubuntu server it says something like `PRETTY_NAME="Ubuntu 24.04.5 LTS"`.

## Which download do I need?

`-m` shows the kind of processor:

```run
uname -m
```

```output
i686
```

| Answer | Download |
|---|---|
| `x86_64` | "amd64", "x64" or "x86_64": most PCs and servers |
| `aarch64`, `arm64` | "arm64": Raspberry Pi 4 and 5, newer Macs, some cloud servers |
| `armv7l` | "armhf", 32-bit ARM |
| `i686` | "i386", 32-bit PCs, like this practice machine |

The wrong choice ends in "cannot execute binary file: Exec format error".

## Everything at once

```run
uname -a
```

```output
Linux learnbash 6.… GNU/Linux
```

People ask for this line in bug reports. It shows the kernel's name, the machine's name, the kernel's
version and build date, and the processor.

## In scripts

A script for Linux and macOS can ask where it runs:

```run
case $(uname -s) in
  Linux) echo "on Linux" ;;
  Darwin) echo "on macOS" ;;
  *) echo "somewhere else" ;;
esac
```

```output
on Linux
```

## Usual mistakes

- **Reading the kernel version as the system's version.** Two servers with the same Ubuntu can run
  different kernels, and the other way round.
- **A new kernel is installed, but `uname -r` shows the old one.** It's used after the next restart.
- **In a container** you see the kernel of the machine underneath, but the container's own
  `/etc/os-release`.
