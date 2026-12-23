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
related: [commands/lsblk, commands/fdisk, commands/mount, guides/add-a-disk, commands/df]
exercises: []
---

This is what other systems call formatting. **Whatever is on the partition is lost**, and there's no
undo. This practice machine has neither disks nor `mkfs`, so the examples show another one, where
`/dev/sdb1` is a new partition.

## Look first

```sh
lsblk -f
```

```
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
├─sda1 ext4   1.0         0b1f6c52-6a0f-4a3e-8f0e-3f1f1f0f7c11  712.4M    20% /boot
└─sda2 ext4   1.0         c1d6fb0a-93a7-4d0b-9f53-7d2c8e5b1a40   21.3G    40% /
sdb
└─sdb1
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
mke2fs 1.47.2 (1-Jan-2025)
Creating filesystem with 26213888 4k blocks and 6553600 inodes
Filesystem UUID: 5a1d7c0e-3f52-4c0e-9a51-0d6f2b7a9e11
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632, 2654208,
        4096000, 7962624, 11239424, 20480000, 23887872

Allocating group tables: done
Writing inode tables: done
Creating journal (131072 blocks): done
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
        created on Mon Mar  2 09:37:26 2026
Proceed anyway? (y,N)
```

Take this seriously: press Enter and look at the partition again.

**In a script it doesn't ask either.** Without a terminal, `mkfs.ext4` goes ahead and overwrites the old file
system. So check it yourself. `blkid` fails if it finds nothing it knows:

```sh
if sudo blkid /dev/sdb1; then
  echo "there is something on it already" >&2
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
- **Formatting a disk to repair it.** `fsck` repairs a file system and keeps the files. `mkfs` doesn't.
- **5% is missing.** ext4 keeps that much for root. On a large disk for data only, use `-m 1`, or
  afterwards `sudo tune2fs -m 1 /dev/sdb1`, which loses nothing.
- **Believing that the old files are gone for good.** `mkfs` writes little more than an empty
  table of contents. On a magnetic disk, most of the old data can still be read with the right tools. See
  [`shred`](/commands/shred/).
