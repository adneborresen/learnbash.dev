---
title: mount
description: Makes the files on a disk, USB stick or network drive appear in a folder, until umount removes them.
category: Disk and system
keywords: [mount usb, attach disk, umount, unmount, fstab, network drive, "target is busy"]
usage: mount [OPTION]... [DEVICE] [FOLDER]
options:
  - flags: ["-t"]
    arg: TYPE
    text: Say which file system it is, such as ext4, vfat or nfs. Usually it is recognised by itself.
  - flags: ["-o"]
    arg: OPTIONS
    text: Give settings, separated by commas, such as ro for read-only or noexec.
  - flags: ["-a"]
    text: Mount everything that is listed in /etc/fstab.
  - flags: ["-r"]
    text: Mount it read-only, so that nothing can be changed.
  - flags: ["--bind"]
    text: Show an existing folder in a second place as well.
related: [guides/fstab, commands/lsblk, commands/df, errors/device-or-resource-busy, errors/read-only-file-system, guides/share-folders]
exercises: []
setup: |
  allow_sudo
  mkdir -p photos
  echo 'lamp' > photos/lamp.txt
---

## What mounting means

Linux has no drive letters. A disk becomes part of the one tree of folders: you choose an empty
folder, the mount point, and the disk's contents appear there.

```sh
lsblk                            # find the partition, e.g. /dev/sdb1
sudo mkdir -p /mnt/usb
sudo mount /dev/sdb1 /mnt/usb
ls /mnt/usb
```

On a desktop this happens by itself when you plug in a stick; its folder is then somewhere under `/media`
or `/run/media`.

This practice machine has no second disk. A file system in memory works the same way:

```run
sudo mkdir -p /mnt/scratch
sudo mount -t tmpfs -o size=2M scratch /mnt/scratch
df -h /mnt/scratch
```

```output
Filesystem      Size  Used Avail Use% Mounted on
scratch         2.0M     0  2.0M   0% /mnt/scratch
```

## What is mounted?

`mount` alone lists everything, including many internal entries. Search for the folder:

```run
mount | grep /mnt/scratch
```

```output
scratch on /mnt/scratch type tmpfs (rw,relatime,size=2048k)
```

`rw` means it can be read and written, `ro` read only. `df -h` gives a shorter overview; `findmnt`,
on most servers, shows it as a tree.

## Remove it again

The command is `umount`, without the first `n`. Always do this before you pull out a stick: data may
still be waiting to be written.

```run
echo "test" | sudo tee /mnt/scratch/note.txt
cd /mnt/scratch
sudo umount /mnt/scratch
```

```output
test
umount: can't unmount /mnt/scratch: Resource busy
```

Something still uses it, here your own shell, which is in that folder. Other systems say "target is
busy". `sudo lsof /mnt/scratch` shows who it is. Leave, and it works:

```run
cd
sudo umount /mnt/scratch
```

## Read-only, or a second place

`ro` protects a disk you only want to look at:

```sh
sudo mount -o ro /dev/sdb1 /mnt/usb
```

`--bind` shows an existing folder in a second place, for example inside a web server's folder:

```run
sudo mkdir -p /srv/www/photos
sudo mount --bind ~/photos /srv/www/photos
ls /srv/www/photos
```

```output
lamp.txt
```

## After every restart

What you mount by hand is gone after a restart. Permanent ones are lines in `/etc/fstab`: device,
folder, type, settings, and two numbers. The first is always `0` today. The second says when the disk is
checked at the start: `1` for the one with `/`, `2` for others, `0` for never.

```
UUID=5a1d7c0e-3f52-4c0e-9a51-0d6f2b7a9e11  /srv/data  ext4  defaults,nofail  0  2
```

`sudo blkid` shows the UUID, which stays the same when disks change their order. `nofail` lets the
machine start even when the disk is missing. A mistake can keep a server from starting, so test the file
**before** you restart: `sudo findmnt --verify` looks for mistakes, `sudo mount -a` mounts what's missing, and
`df -h` must then show it. [The file /etc/fstab](/guides/fstab/) explains every field.

## Usual mistakes

- **"mount point does not exist"**, or here "No such file or directory": create the folder first.
- **Files have disappeared.** If the folder wasn't empty, its old contents are hidden while something
  is mounted there. After `umount` they're back.
- **"wrong fs type, bad option, bad superblock"**: often the whole disk was named (`/dev/sdb`) instead
  of its partition (`/dev/sdb1`), or the disk is new and has no file system yet.
- **You can't write to it.** Look for `ro` in the output of `mount`, then at who owns the folder on
  the mounted disk.
