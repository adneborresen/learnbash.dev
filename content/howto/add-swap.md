---
title: How do I add swap to a server?
description: "Create a swap file on a Linux server, switch it on for good, choose its size, and know when more swap doesn't help."
category: Programs and the machine
keywords: [swap file, create swapfile, swapon, mkswap, fallocate, fstab swap, swappiness, out of memory, more virtual memory, how much swap, remove swap]
related: [commands/free, howto/what-uses-the-memory, commands/truncate, errors/killed, guides/server-is-slow]
exercises: []
---

```sh
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

Swap is a place on the disk where Linux puts what's in memory but isn't needed at the moment. A server without any has to
stop a program as soon as the memory is full. (This practice machine has no disk. The output comes from an Ubuntu server.)

- `fallocate` makes a file of 2 GB. Check with `df -h /` first that there's room. If there isn't, `fallocate` fails, but
  leaves a file that fills the disk to the last byte: delete it.
- `chmod 600` lets only root read it. Everything that's in memory can end up in this file, passwords too.
- `mkswap` prepares the file, and `swapon` starts using it.
- The line in `/etc/fstab` switches it on again after a restart. Add it only once, and with `tee -a`: without the `-a`,
  `tee` replaces the whole file, and the server may not start any more.

## Check it

As long as there's no swap, this prints nothing, so run it before you begin too: perhaps there is some already. Afterwards,
it shows the file:

```sh
swapon --show
```

```
NAME      TYPE SIZE USED PRIO
/swapfile file   2G   0B   -2
```

Test the line in `/etc/fstab` now, and not at the next restart. `swapoff` switches the file off, and `swapon -a` switches on
what's in `/etc/fstab`. The last command has to show the file again:

```sh
sudo swapoff /swapfile
sudo swapon -a
swapon --show
```

## How much?

- **A small server with 1 to 4 GB of memory**: 1 to 2 GB. That's enough for a peak, such as an update or a build.
- **A larger one**: 2 to 4 GB, whatever its size. Nobody wants to wait for a server that has moved 30 GB to the disk.
- **A laptop that hibernates**: at least as much as it has memory, because hibernating saves the memory there. With a swap
  file, that also needs settings for the start of the system. A swap partition is easier.

## When it doesn't help

A disk is many times slower than memory. Swap is good for what is rarely used, and for short peaks. If the programs
constantly need more than there is, the machine only moves data back and forth. In `vmstat 1`, the columns `si` and `so`
then stay above 0, and everything is slow. A program that keeps growing fills the swap as well, only later. First see
[what uses the memory](/howto/what-uses-the-memory/).

When memory gets short, Linux has two ways to make room: move something to the swap, or drop files that it keeps in memory
and can read again. The setting [`swappiness`](/commands/sysctl/) says which one it prefers. 60 is the usual value, and with a lower one it
swaps later:

```run
cat /proc/sys/vm/swappiness
```

```output
60
```

Many people set 10 on a server with a database. The first line is for now, the second for the time after a restart:

```sh
sudo sysctl vm.swappiness=10
echo 'vm.swappiness = 10' | sudo tee /etc/sysctl.d/90-swappiness.conf
```

## Remove it

```sh
sudo swapoff /swapfile
```

This moves everything back into the memory, so compare `used` in the line `Swap` of `free -h` with `available` first. If
there isn't enough room, Linux stops programs to make some. Then delete the line in `/etc/fstab`, and after that the
file: `sudo rm /swapfile`.

## Usual mistakes

- **`fallocate failed: Operation not supported`**, or `swapon` says `it appears to have holes`: this file system needs a
  file that has really been written. `sudo dd if=/dev/zero of=/swapfile bs=1M count=2048 status=progress` does that. Be
  careful with the name after `of=`, because `dd` overwrites it. Then go on with `chmod`.
- **On Btrfs**, one command replaces the first three:
  `sudo btrfs filesystem mkswapfile --size 2G /swapfile`.
- **`insecure permissions 0644`**: the `chmod 600` is missing. The swap works, but everybody can read it.
- **`swapon failed: Operation not permitted`** in a container, or on some cheap virtual servers: they share the kernel with
  others, so only the host can add swap.
