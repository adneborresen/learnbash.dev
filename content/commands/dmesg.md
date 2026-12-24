---
title: dmesg
description: Shows the messages of the kernel, about disks, memory, USB devices and the system's start.
category: Disk and system
keywords: [kernel log, kernel messages, hardware errors, boot messages, out of memory killer, usb not recognised]
usage: dmesg [OPTION]...
options:
  - flags: ["-T", "--ctime"]
    text: Show the date and time of each message instead of seconds since the start.
  - flags: ["-l", "--level"]
    arg: LEVELS
    text: Show only messages of these levels, such as err,warn.
  - flags: ["-w", "--follow"]
    text: Wait for new messages and show them as they come.
  - flags: ["-H", "--human"]
    text: Show the messages page by page, with colours and readable times.
  - flags: ["-c", "--read-clear"]
    text: Show the messages and delete them.
related: [commands/journalctl, commands/lsblk, commands/free, commands/less, errors/killed, howto/is-the-disk-failing, commands/modprobe]
exercises: []
setup: |
  allow_sudo
---

## Read the kernel's messages

Many systems let only root read them, because they contain details about the machine:

```run
dmesg
```

```output
dmesg: klogctl: Operation not permitted
```

With `sudo` it works. The newest message is at the bottom:

```run
sudo dmesg | tail -n 5
```

On a server, a line looks like this:

```
[ 1843.204117] usb 1-1: new high-speed USB device number 2 using xhci_hcd
```

The number in brackets is the time in seconds since the system started. To read all the messages, use
`sudo dmesg | less`.

## Look for a problem

After you plug something in, or when a disk behaves strangely, the last lines usually tell. For a word:

```sh
sudo dmesg | grep -i -E 'error|fail|usb|sda'
```

Was a program stopped because memory ran out?

```sh
sudo dmesg -T | grep -i 'out of memory'
```

```
[Wed Dec 23 12:41:59 2026] Out of memory: Killed process 5401 (python3) total-vm:1385648kB, …
```

## Readable times, and only problems

On ordinary servers `dmesg` has more options than on this practice machine, which only has a small
version:

```sh
sudo dmesg -T                      # date and time
sudo dmesg -T --level=err,warn     # only errors and warnings
sudo dmesg -w                      # wait for new messages; Ctrl+C ends it
```

The times of `-T` are calculated and wrong when a laptop was asleep in between.

## Usual mistakes

- **Looking here for a program's errors.** `dmesg` only has the kernel's messages. Services write to
  `/var/log` or to the journal, which `journalctl` shows.
- **An old message seems to be missing.** The space is limited, and new messages push out the oldest.
  After a restart it begins again. `sudo journalctl -k -b -1` shows the kernel's messages from before
  the last restart, if the system keeps them.
- **`dmesg -c`** shows the messages and deletes them. Others will miss them.
- **"Operation not permitted" or "read kernel buffer failed"**: use `sudo`.
