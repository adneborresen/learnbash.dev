---
title: "Read-only file system"
description: The whole disk is mounted so that nothing can be written. By choice, or because Linux protects it after an error.
category: Files and permissions
keywords: ["cannot touch: Read-only file system", EROFS, emergency_ro, "remount rw", "disk suddenly read-only", "errors=remount-ro", "mount read-write", "mac mkdir read-only file system", "ntfs read-only", Input/output error]
related: [commands/mount, commands/dmesg, commands/df, errors/permission-denied, commands/fsck, howto/is-the-disk-failing]
exercises: []
setup: |
  allow_sudo
  mkdir -p /srv/archive
  mount -t tmpfs archivedisk /srv/archive
  printf '2025: 9120 orders\n' > /srv/archive/orders-2025.txt
  chown -R learner:learner /srv/archive
  mount -o remount,ro /srv/archive
---

## What it means

A disk, a USB stick or a part of a disk can be mounted as read-only. Then nobody can write to it, not
even root, whatever the permissions of the files say:

```run
touch /srv/archive/new.txt
rm /srv/archive/orders-2025.txt
```

```output
touch: cannot touch '/srv/archive/new.txt': Read-only file system
rm: cannot remove '/srv/archive/orders-2025.txt': Read-only file system
```

Reading still works:

```run
cat /srv/archive/orders-2025.txt
```

```output
2025: 9120 orders
```

## Which disk is it?

`df` shows where the disk of a file is mounted, and `mount` with which options:

```run
df /srv/archive/orders-2025.txt
mount | grep /srv/archive
```

```output
Filesystem     1K-blocks  Used Available Use% Mounted on
archivedisk    …
archivedisk on /srv/archive type tmpfs (ro,relatime)
```

`ro` means read-only, `rw` means that writing is allowed.

## Find out why before you change it

**It's meant to be so.** Installation media, snap packages and some backups and containers are read-only
on purpose. On a Mac, so is the part of the disk with the system: `sudo mkdir /data` fails, a folder
inside your home folder works. Write somewhere else.

**There was an error.** If a disk that worked yesterday is suddenly read-only, Linux has probably found
a problem and stopped all writing, so that nothing gets worse. The kernel's log says so. (This practice machine
has no disks. The output comes from an Ubuntu server.)

```sh
sudo dmesg | grep -iE 'error|read-only|remount'
```

```
I/O error, dev sdb, sector 1050624 op 0x1:(WRITE) flags 0x9800 phys_seg 1 prio class 2
EXT4-fs error (device sdb1): ext4_journal_check_start:84: comm cat: Detected aborted journal
EXT4-fs (sdb1): Remounting filesystem read-only
```

Lines with `I/O error` mean that [the disk itself is failing](/howto/is-the-disk-failing/), or that the connection to it was lost. Copy the
important files to another disk first, as far as they can be read. Then let the file system be checked and
[repaired](/commands/fsck/), which needs it to be unmounted. `-f` checks it even if it seems all right:

```sh
sudo umount /dev/sdb1
sudo fsck -f /dev/sdb1
```

What `mount` shows in this case depends on the version. Ubuntu 26.04 leaves the `rw` and adds the real state at the
end:

```
/dev/sdb1 on /srv/data type ext4 (rw,relatime,emergency_ro)
```

On Ubuntu 24.04 it's only `rw`, and every program, even `cat`, says `Input/output error`. The kernel's log has the
lines above on both.

For the disk the system runs from, start the machine from a rescue system. In a cloud, look at the
provider's status page too: a lost connection to the storage has the same effect.

**The device is locked, or wasn't closed properly.** SD cards have a small switch on the side. USB sticks
that were pulled out without being unmounted can come back read-only until they've been checked. So can a
Windows disk on a computer with both systems: shut Windows down completely, without its fast startup.

## Allow writing again

If the disk is healthy, mount it again with writing allowed. The files stay as they are:

```run
sudo mount -o remount,rw /srv/archive
touch /srv/archive/new.txt
ls /srv/archive
```

```output
new.txt  orders-2025.txt
```

This lasts until the next restart. After that, `/etc/fstab` decides: look for `ro` in the options of its
line. If Linux refuses (`mount point not mounted or bad option`), or you still can't write afterwards, the disk has a
problem that needs `fsck`.

## Usual mistakes

- **`sudo` or `chmod`.** The permissions aren't the reason, so neither changes anything.
- **`fsck` on a disk in use.** It can destroy data. Unmount it first.
- **Remounting and carrying on** after an error. The next write may be lost. Make a copy first.
