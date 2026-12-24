---
title: fdisk
description: Shows the partitions of a disk, and creates or deletes them. Nothing is changed until you write it.
category: Disk and system
keywords: [create partition, new disk, partition table, delete partition, format disk, gpt, mbr, parted, sfdisk, list partitions]
usage: fdisk [OPTION]... DEVICE
options:
  - flags: ["-l", "--list"]
    text: Show the partitions of the disk, or of all disks, without changing anything.
  - flags: ["-x", "--list-details"]
    text: Like -l, with more details, such as the UUID of each partition.
  - flags: ["-o", "--output"]
    arg: COLUMNS
    text: With -l, show these columns, separated by commas, such as Device,Size,Type.
related: [commands/lsblk, commands/mkfs, commands/mount, guides/add-a-disk, commands/dd]
exercises: []
---

A new disk is empty. Before it can hold files, it usually gets a partition (this page), a file system
([`mkfs`](/commands/mkfs/)) and a folder where it appears ([`mount`](/commands/mount/)).

**On a disk with files, a mistake here can cost you all of them.** This practice machine has neither
disks nor `fdisk`. The output comes from an Ubuntu server with a new, second disk.

## Be sure which disk it is

```sh
lsblk
```

```
NAME    MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sdb       8:16   0   20G  0 disk
vda     253:0    0   14G  0 disk
├─vda1  253:1    0   13G  0 part /
├─vda14 253:14   0    4M  0 part
├─vda15 253:15   0  106M  0 part /boot/efi
└─vda16 259:0    0  913M  0 part /boot
```

`sdb` has the size of the new disk, no partitions below it and no folder in the last column. `vda` holds
the system: keep away from it. Names can change after a restart, so look every time.

`fdisk -l` looks more closely, and changes nothing:

```sh
sudo fdisk -l /dev/sdb
```

```
Disk /dev/sdb: 20 GiB, 21474836480 bytes, 41943040 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
```

No list of partitions follows, so there are none.

## One partition for the whole disk

Name the disk (`/dev/sdb`), not a partition. `fdisk` then asks for one letter at a time:

```sh
sudo fdisk /dev/sdb
```

```
Welcome to fdisk (util-linux 2.39.3).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0x487afa28.

Command (m for help): g
Created a new GPT disklabel (GUID: 5DA6FF6C-538B-4571-B574-D05104C0B2A0).

Command (m for help): n
Partition number (1-128, default 1):
First sector (2048-41943006, default 2048):
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-41943006, default 41940991):

Created a new partition 1 of type 'Linux filesystem' and of size 20 GiB.

Command (m for help): w
The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.
```

- `g` creates an empty partition table of the modern kind, GPT. On a disk with partitions, that means
  they're gone.
- `n` makes a new partition. Enter three times takes the suggested values: the whole disk.
- `w` writes it to the disk and ends. **Up to here, nothing has happened.** `q` ends without writing.

`lsblk` now shows `sdb1`. It has no file system yet: go on with [`mkfs`](/commands/mkfs/).

On a disk that was used before, `fdisk` may say "Partition #1 contains a ext4 signature" and ask "Do you
want to remove the signature?" It has found an old file system in this place. If you didn't expect one, answer `N`,
then press `q`, and find out what it is.

## The letters

| Key | What it does |
|---|---|
| `p` | Print the partitions as they'd be after writing |
| `F` | Show the space that's still free |
| `n` | New partition |
| `d` | Delete a partition |
| `t` | Change the type, such as to Linux swap |
| `g` | Start again with an empty GPT table |
| `q` | Quit without writing |
| `w` | Write and quit |

Press `p` before every `w`. For a partition of a certain size, answer the question about the last sector
with `+20G`.

A USB stick for Windows needs the type *Microsoft basic data*: press `t`, then `L` for the list with the
numbers. Windows gives no drive letter to the type *Linux filesystem*, even if it could read the files.

## Keep a copy of the table

`sfdisk`, which comes with `fdisk`, saves the table as text. If you delete the wrong partition, you can
restore it, as long as nothing has been written over the contents:

```sh
sudo sfdisk --dump /dev/sdb > sdb-partitions.txt
sudo sfdisk /dev/sdb < sdb-partitions.txt        # this puts it back
```

This is a copy of the table, not of the files. It doesn't replace a backup.

## Usual mistakes

- **The wrong disk.** If you notice it before `w`, press `q` and nothing has changed. A clear sign is the
  warning "This disk is currently in use - repartitioning is probably a bad idea" at the start.
- **"Permission denied" or "command not found"**: `sudo` is missing. On Debian, ordinary users don't have
  the folder with `fdisk` in their `PATH`.
- **"Failed to remove partition 1 from system: Device or resource busy"**, in older versions "Re-reading the
  partition table failed": a part of this disk is mounted. Your change is on the disk, but the kernel uses the
  old table until the next restart, or until you unmount the disk and run `sudo partprobe`. If you didn't
  expect that, check whether it's the right disk.
- **Only 2 TB of a large disk can be used.** The old kind of table (`dos` in the output of `fdisk -l`)
  ends there. Such a disk needs GPT. `g` creates it and empties the disk, so copy the files elsewhere first.
- **Creating a file system on `/dev/sdb`** after making `/dev/sdb1`. That overwrites the new table. From
  here on, use the name with the number.
- **The virtual disk has grown, but the partition hasn't.** Don't delete it. `sudo growpart /dev/sdb 1`,
  from the package `cloud-guest-utils` on Debian and Ubuntu, enlarges it in place. Then
  `sudo resize2fs /dev/sdb1` enlarges an ext4 file system: see [use a bigger disk](/howto/use-a-bigger-disk/).
- **On a Mac**, `fdisk` is another program. Use `diskutil list`.
