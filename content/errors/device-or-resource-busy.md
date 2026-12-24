---
title: "Device or resource busy"
description: Something still uses the disk, folder or file, so it can't be unmounted or removed. Find the program and close it.
category: Files and permissions
keywords: ["target is busy", "Resource busy", "umount: can't unmount: Resource busy", EBUSY, "cannot eject usb", "cannot remove: Device or resource busy", ".nfs file", "sed: cannot rename"]
related: [commands/mount, commands/lsof, commands/kill, commands/rm]
exercises: [who-has-the-file]
setup: |
  allow_sudo
  mkdir -p /mnt/usb
  mount -t tmpfs usbstick /mnt/usb
  mkdir -p /mnt/usb/photos
  printf 'x\n' > /mnt/usb/photos/lamp.jpg
  chown -R learner:learner /mnt/usb
---

## What it means

The system can't take something away while it's in use. Mostly it's about a disk or USB stick:

```run
cd /mnt/usb/photos
sudo umount /mnt/usb
```

```output
umount: can't unmount /mnt/usb: Resource busy
```

The words depend on the program and the system: `Device or resource busy` on most, `Resource busy` on
this page's machine and on a Mac, `target is busy` from the `umount` of Ubuntu and Debian.

## It's your own terminal

A folder is in use as long as a shell is in it, and here it's this one. Go somewhere else:

```run
cd ~
sudo umount /mnt/usb && echo "you can pull it out"
```

```output
you can pull it out
```

Check your other terminals and the file manager as well.

## It's another program

This puts the stick back and lets a program use a file on it:

```run
sudo mount -t tmpfs usbstick /mnt/usb
sudo touch /mnt/usb/shop.log
tail -f /mnt/usb/shop.log &
sleep 2
sudo umount /mnt/usb
```

```output
[1] …
umount: can't unmount /mnt/usb: Resource busy
```

`lsof` with the place where it's mounted lists who has files open there. `sudo` shows the programs of
all users:

```run
sudo lsof /mnt/usb
```

```output
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NODE NAME
tail    … learner … /mnt/usb/shop.log
```

`PID` is the number of the process. Close the program in its own way if it has one: save the file, stop
the service. Otherwise end it with `kill`:

```run
kill %1
sleep 1
sudo umount /mnt/usb && echo "done"
```

```output
...
done
```

`kill %1` works here because it's a job of this shell. For any other process, use its number:
`kill PID`. If `lsof` isn't installed, `fuser -m /mnt/usb` lists the numbers.

## Nothing is found, but it's still busy

- Another disk is mounted inside this one. `mount | grep /mnt/usb` shows it. Unmount that first.
- A swap file, a loop device or a shared folder uses it: look at `swapon --show` and `losetup -a`.
- `sudo umount -l /mnt/usb` takes the disk out of the folder tree now and finishes when it's no longer
  used. Don't pull out a stick after that: data may still be waiting to be written.

## When you delete or rename

`rm -r` and `mv` can't remove a folder on which something is mounted:

```run
sudo mount -t tmpfs usbstick /mnt/usb
sudo rmdir /mnt/usb
```

```output
rmdir: failed to remove '/mnt/usb': Resource busy
```

Unmount it, then delete it. Be careful with `rm -r`: it deletes the files on the mounted disk first, and
only then fails on the folder.

In a Docker container, `/etc/hosts` and `/etc/resolv.conf` are mounted one by one. `sed -i` wants to
replace the file, so it fails with `cannot rename …: Device or resource busy`. Write into the existing
file instead:

```sh
sed 's/old/new/' /etc/hosts > /tmp/hosts && cat /tmp/hosts > /etc/hosts
```

On network disks (NFS), files called `.nfs…` stay until the program that has them open ends.
