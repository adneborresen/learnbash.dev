---
title: "wrong fs type, bad option, bad superblock"
description: mount couldn't use this disk. Often it's the disk instead of its partition, there's no file system yet, or a mistyped option.
category: Files and permissions
keywords: ["missing codepage or helper program, or other error", "you might need a /sbin/mount", "volume is dirty", "unknown filesystem type", "Can't find ext4 filesystem", "Bad magic number in super-block", "Structure needs cleaning", "mount point bad superblock", "cannot mount new disk", "cannot mount usb stick", "mount nfs error", "mount windows share"]
related: [commands/mount, commands/lsblk, guides/add-a-disk, commands/dmesg, commands/mkfs, guides/share-folders, guides/raid, guides/encrypt-a-disk]
exercises: []
setup: |
  allow_sudo
  mkdir -p /mnt/scratch
---

## What it means

```
mount: /mnt/data: wrong fs type, bad option, bad superblock on /dev/sdb1, missing codepage or helper program, or other error.
       dmesg(1) may have more information after failed mount system call.
```

The message is a list of guesses. The kernel only said "I can't use that", and `mount` lists what it could be.
`fs` is short for file system, and the superblock is its first page, where its size and type are written.

**Don't run `mkfs` to repair it.** `mkfs` creates a new, empty file system. If your files are on this disk, they're
gone afterwards. First find out what is there, and what the kernel says.

## What is on the disk?

```sh
lsblk -f
```

```
NAME    FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb
└─sdb1  ext4   1.0   data            6b19796c-27d0-425a-a986-2e0185e7e783
vda
└─vda1  ext4   1.0   cloudimg-rootfs 49f4dbbd-3903-43fd-a853-f3182dc12f52   10.7G    15% /
```

Find your disk by its name, and look at the column `FSTYPE`:

| What you see | What it means |
|---|---|
| Nothing next to `sdb`, but a type next to `sdb1` | You named the whole disk. Mount the partition: `sudo mount /dev/sdb1 /mnt/data` |
| A type, such as `ext4` | There is a file system. Leave out `-t`, then check the options |
| Nothing next to the partition either | No file system yet, or its beginning is damaged |
| `crypto_LUKS`, `LVM2_member`, `linux_raid_member` | It's inside another layer, which has to be opened first. `mount` says `unknown filesystem type` here. The pages about [encrypted disks](/guides/encrypt-a-disk/), [LVM](/guides/lvm/) and [RAID](/guides/raid/) say how |

`sudo blkid /dev/sdb1` asks the disk once more. If there's no `TYPE=` in the answer, it recognised nothing.

## What does the kernel say?

`mount` doesn't know more, but the kernel writes its reason down in the same moment. You can try this here with a file
system in memory, although this practice machine has no disks:

```run
sudo mount -t tmpfs -o sise=2M scratch /mnt/scratch
sudo dmesg | tail -n 1
```

```output
mount: mounting scratch on /mnt/scratch failed: Invalid argument
[…] tmpfs: Unknown parameter 'sise'
```

A typing mistake: it's `size`. The short message is from BusyBox, whose `mount` doesn't guess.

```run
sudo mount -t tmpfs -o size=2M scratch /mnt/scratch
df -h /mnt/scratch
```

```output
Filesystem      Size  Used Avail Use% Mounted on
scratch         2.0M     0  2.0M   0% /mnt/scratch
```

These are the usual lines:

| In `dmesg` | What to do |
|---|---|
| `EXT4-fs (sdb): VFS: Can't find ext4 filesystem` | There is none here: wrong partition, wrong type, or damaged |
| `ext4: Unknown parameter 'uid'` | The option doesn't exist for this type |
| `XFS (sdc1): Filesystem has duplicate UUID …` | It's a copy of a disk that is mounted already: `-o nouuid` |
| `EXT4-fs (sdb1): bad geometry: block count … exceeds size of device` | The partition is smaller than the file system in it |
| `ntfs3…: volume is dirty and "force" flag is not set!` | Windows didn't let go of this disk properly. See [below](#the-file-system-is-damaged) |
| `FAT-fs (sdb1): codepage cp437 not found`, `IO charset … not found` | A part of the kernel is missing, usually after an update. Restart the machine |

Without `-t`, `mount` tries several types one after the other. Then the kernel may write nothing, and the last line is an
old one, or it's about a type that you've never heard of, such as `erofs`. Both mean the same as the first in the table.
Say `-t ext4` to be sure.

`uid=1000` and `umask` are options for `vfat`, `exfat` and `ntfs`, which don't know owners. On `ext4`, mount it
without them, and use [`chown`](/commands/chown/) on the folder afterwards.

If the message comes from a line in `/etc/fstab`, look at its fourth field, letter by letter: `nofial` instead of
`nofail` is enough.

## The disk is new

Then it has no file system, and needs one. Only if you're sure that nothing is on it, create it.
[Add a disk](/guides/add-a-disk/) goes through all steps, with a look before each one that deletes.

## A helper program is missing

For some types, the kernel needs help from a program called `/sbin/mount.TYPE`:

| You mount | Package on Debian and Ubuntu | On Fedora and Red Hat |
|---|---|---|
| A folder of another Linux server (`web01:/srv/photos`, NFS) | `nfs-common` | `nfs-utils` |
| A shared folder of Windows or a NAS (`//nas/photos`) | `cifs-utils` | `cifs-utils` |
| A disk from Windows (`ntfs`) | `ntfs-3g` | `ntfs-3g` |

For NFS, `mount` gives the reason itself:

```
mount: /mnt/data: bad option; for several filesystems (e.g. nfs, cifs) you might need a /sbin/mount.<type> helper program.
```

For a shared folder of Windows, it may say `mount(2) system call failed: No route to host` instead: without the helper,
the kernel doesn't know the address of `nas`.

`unknown filesystem type 'exfat'` is a little different: the kernel itself doesn't know this type. On Ubuntu servers in a
cloud, the package `linux-modules-extra-$(uname -r)` adds `exfat` and others. On older systems, `exfat-fuse` helps. If
it's a type that surely worked before, such as `vfat`, the kernel was perhaps just updated.
Restart the machine, and it finds its parts again.

## The file system is damaged

It was there yesterday, the name and the options are right, and `lsblk -f` shows nothing, or `mount` says
`Structure needs cleaning`. Look for lines with `I/O error` in `dmesg` first. If there are any, [the disk itself is
failing](/howto/is-the-disk-failing/): copy it as a whole with `ddrescue`, and repair only the copy.

Otherwise [check it](/commands/fsck/). It must not be mounted anywhere, so `not mounted` is a good answer to the first line. `-f` checks it
even if it seems all right, and `-n` answers every question with "no", so nothing is changed:

```sh
sudo umount /dev/sdb1
sudo fsck.ext4 -f -n /dev/sdb1
```

If the list is short, run it again without `-n`, and it asks before each repair. When the superblock is broken, `ext4`
has copies of it, and `fsck.ext4` usually finds them by itself:

```
ext2fs_open2: Bad magic number in super-block
fsck.ext4: Superblock invalid, trying backup blocks...
```

For `xfs`, the command is `xfs_repair`, and `xfs_repair -n` only looks. With a disk from Windows, let Windows check it, for
example with `chkdsk /f D:`, and shut Windows down completely afterwards. Its fast startup only half closes the disks.

## Usual mistakes

- **Running `fsck` on a mounted disk.** That can damage it. Unmount it first.
- **`/dev/sdb` from yesterday.** After a restart or with another stick, the letters can change. In `/etc/fstab`, use
  the `UUID`.
- **`mount disk.img /mnt/data`, with an image of a whole disk.** The partitions are inside.
  `sudo losetup -P --show -f disk.img` prints a name such as `/dev/loop0`, and then there is `/dev/loop0p1` to mount.
