---
title: mkfs
description: Creates a file system on a partition, so that it can store files. Everything on it is lost.
category: Disk and system
keywords: [format disk, format usb stick, mkfs.ext4, create file system, ext4, xfs, fat32, exfat, new disk, erase partition]
usage: mkfs.TYPE [OPTION]... DEVICE
options:
  - flags: ["-t", "--type"]
    arg: TYPE
    text: Create this type of file system; mkfs -t ext4 is the same as mkfs.ext4.
  - flags: ["-L"]
    arg: NAME
    text: Give the file system a name, which lsblk -f shows and mount can use; with mkfs.vfat, use -n.
  - flags: ["-n"]
    text: With mkfs.ext4, only show what would be done; with mkfs.vfat, this gives the name.
  - flags: ["-m"]
    arg: PERCENT
    text: With mkfs.ext4, keep this share of the space for root, instead of 5 percent.
  - flags: ["-F"]
    text: With mkfs.ext4, do it even if something looks wrong; with mkfs.vfat, -F 32 means FAT32.
  - flags: ["-c"]
    text: With mkfs.ext4, look for damaged places on the disk first, which takes long.
related: [commands/lsblk, commands/fdisk, commands/mount, guides/add-a-disk, commands/df, commands/fsck]
exercises: []
---

This is what other systems call formatting. **Whatever is on the partition is lost**, and there's no
undo. This practice machine has neither disks nor `mkfs`. The output comes from an Ubuntu server, where
`/dev/sdb1` is a new partition.

## Look first

```sh
lsblk -f
```

```
NAME    FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb
└─sdb1
vda
├─vda1  ext4   1.0   cloudimg-rootfs 49f4dbbd-3903-43fd-a853-f3182dc12f52   10.7G    15% /
…
└─vda16 ext4   1.0   BOOT            57ca1e72-7b1f-4185-ac6f-14411cb96695  755.4M     7% /boot
```

An empty FSTYPE and no folder in the last column: nothing on `sdb1` is known or in use. If there's a
type, there are probably files. Mount it and look before you go on.

Take the partition (`sdb1`), not the disk (`sdb`). If the disk has no partition yet, create one with
[`fdisk`](/commands/fdisk/).

## Create a file system

```sh
sudo mkfs.ext4 -L data /dev/sdb1
```

```
mke2fs 1.47.0 (5-Feb-2023)
Creating filesystem with 5242368 4k blocks and 1310720 inodes
Filesystem UUID: 6b19796c-27d0-425a-a986-2e0185e7e783
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632, 2654208,
        4096000

Allocating group tables: done
Writing inode tables: done
Creating journal (32768 blocks): done
Writing superblocks and filesystem accounting information: done
```

`-L` gives it a name of your choice. `sudo mkfs.ext4 -n /dev/sdb1` is the rehearsal: it prints nearly the
same and creates nothing. Only for the ext types, though: `mkfs.vfat -n` gives the name.

Then give it a folder:

```sh
sudo mkdir -p /srv/data
sudo mount /dev/sdb1 /srv/data
df -h /srv/data
```

It belongs to root at first. `sudo chown ada: /srv/data` hands it to a user. The line in `/etc/fstab`
that mounts it after every restart is explained with [`mount`](/commands/mount/).

## Which type?

| Type | Command | Good for |
|---|---|---|
| ext4 | `mkfs.ext4 -L data` | Linux disks, if you have no reason for another |
| XFS | `mkfs.xfs -L data` | Large disks and files; usual on Red Hat. Can grow, but hardly shrink |
| FAT32 | `mkfs.vfat -F 32 -n STICK` | USB sticks for any device; no file of 4 GiB or more |
| exFAT | `mkfs.exfat -L STICK` | USB sticks with large files, for Linux, Windows and macOS |

Put the partition at the end of each. The last two don't know Linux owners and permissions. If a command
is missing, install `xfsprogs`, `dosfstools` or `exfatprogs`. If Windows doesn't show a stick that you
divided with `fdisk`, the partition has the wrong [type](/commands/fdisk/#the-letters).

## Don't count on a question

**`mkfs.vfat` and `mkfs.exfat` never ask.** They overwrite whatever is there, as long as it isn't mounted.

`mkfs.ext4` stops if it finds something:

```
/dev/sdb1 contains a ext4 file system labelled 'data'
        created on Wed Dec 23 11:53:52 2026
Proceed anyway? (y,N)
```

Take this seriously: press Enter and look at the partition again.

**In a script it doesn't ask either.** Without a terminal, `mkfs.ext4` goes ahead and overwrites the old file
system. So check it yourself. `blkid` prints the type it finds, and nothing for an empty partition:

```sh
type=$(sudo blkid -s TYPE -o value /dev/sdb1)
if [[ $type ]]; then
  echo "there is something on it already: $type" >&2
  exit 1
fi
sudo mkfs.ext4 -L data /dev/sdb1
```

`mkfs.xfs` is the careful one: it refuses if there's something, in a script too, until you add `-f`.

## Usual mistakes

- **The wrong name.** `/dev/sdb` and `/dev/sda` are one key apart. Run `lsblk` right before, every time,
  and never copy the name from a tutorial.
- **"Found a gpt partition table in /dev/sdb"**: you named the whole disk. Answer `N` and use
  `/dev/sdb1`.
- **"/dev/sdb1 is mounted; will not make a filesystem here!"**: it's in use, so it's probably the wrong
  one. If it's the right one, `umount` it first.
- **`mkfs /dev/sdb1` without a type** creates the old ext2, which has no journal. Say `mkfs.ext4`.
- **Formatting a disk to repair it.** [`fsck`](/commands/fsck/) repairs a file system and keeps the files. `mkfs` doesn't.
- **5% is missing.** ext4 keeps that much for root. On a large disk for data only, use `-m 1`, or
  afterwards `sudo tune2fs -m 1 /dev/sdb1`, which loses nothing.
- **Believing that the old files are gone for good.** `mkfs` writes little more than an empty
  table of contents. On a magnetic disk, most of the old data can still be read with the right tools. See
  [`shred`](/commands/shred/).
