---
title: How do I use the space after making a disk bigger?
description: "The cloud volume or virtual disk is larger now, but df still shows the old size: growpart, resize2fs, xfs_growfs and pvresize, step by step."
category: Programs and the machine
keywords: [extend disk linux, growpart, resize2fs, xfs_growfs, pvresize, expand partition, resize partition linux, increase disk size vm, aws ebs volume bigger, "df shows old size", "NOCHANGE: partition 1 is size", unallocated space]
related: [guides/lvm, guides/add-a-disk, commands/lsblk, guides/disk-full, commands/df]
exercises: [how-full-is-it]
---

```sh
lsblk                            # which disk, which partition?
sudo growpart /dev/sda 1         # enlarge the partition: disk, space, number
sudo resize2fs /dev/sda1         # enlarge the file system in it (ext4)
sudo xfs_growfs /srv/data        # ... for xfs instead, with the folder
```

A disk, the partition on it and the file system in the partition each have a size of their own. Your provider or the virtual
machine only changed the first. The other two follow while the disk is in use, and your files stay. Have a backup all the
same: you're changing the partition table.

This practice machine has no disks. The output comes from an Ubuntu server, whose `sda` has grown from 20 to 40 GB.

## 1. See what has grown

```sh
lsblk
df -hT /srv/data
```

```
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   40G  0 disk
└─sda1   8:1    0   20G  0 part /srv/data
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4   20G   24K   19G   1% /srv/data
```

The disk has 40 GB, the partition 20. For the disk with the system, look at `/` instead of `/srv/data`. What you do next
depends on `lsblk`:

| Below the disk | Do this |
|---|---|
| A partition (`part`) with the folder | The steps on this page |
| Nothing, the folder is next to `sda` itself | Only step 3, with `/dev/sda` |
| A partition, and below it a line with `lvm` | Step 2, then [the steps for LVM](#with-lvm) |

If the disk still has the old size, Linux hasn't noticed yet. Restart the machine. If its name begins with `sd`, you can also ask it
again: `echo 1 | sudo tee /sys/class/block/sda/device/rescan`. Some providers need a restart in any case, and some of them a
complete stop and start in their web page.

## 2. The partition

```sh
sudo growpart /dev/sda 1
```

```
CHANGED: partition=1 start=2048 old: size=41938944 end=41940991 new: size=83883999 end=83886046
```

There's a space before the number of the partition. On an NVMe disk, the partition `nvme0n1p1` is `/dev/nvme0n1 1`.
`growpart -N` only shows what it would do.

`growpart` is in the package `cloud-guest-utils` on Debian and Ubuntu, and `cloud-utils-growpart` on Fedora and Red Hat. If
you can't install it, `sudo parted /dev/sda resizepart 1 100%` does the same.

## 3. The file system

The column `Type` of `df -hT` says which command it is:

| Type | Command | Give it |
|---|---|---|
| `ext4` | `sudo resize2fs /dev/sda1` | The partition |
| `xfs` | `sudo xfs_growfs /srv/data` | The folder, `/` for the main one |
| `btrfs` | `sudo btrfs filesystem resize max /srv/data` | The folder |

```sh
sudo resize2fs /dev/sda1
df -h /srv/data
```

```
Filesystem at /dev/sda1 is mounted on /srv/data; on-line resizing required
old_desc_blocks = 3, new_desc_blocks = 5
The filesystem on /dev/sda1 is now 10485499 (4k) blocks long.

Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        40G   24K   38G   1% /srv/data
```

## With LVM

[LVM](/guides/lvm/) puts another layer between the partition and the file system. `lsblk` shows it, here on `sdb`:

```
NAME          MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdb             8:16   0  60G  0 disk
└─sdb1          8:17   0  40G  0 part
  └─data-shop 252:0    0  40G  0 lvm  /srv/shop
```

```sh
sudo growpart /dev/sdb 1
sudo pvresize /dev/sdb1
sudo lvextend -r -l +100%FREE /dev/data/shop
```

```
  Size of logical volume data/shop changed from <40.00 GiB (10239 extents) to <60.00 GiB (15359 extents).
  Logical volume data/shop successfully resized.
...
The filesystem on /dev/mapper/data-shop is now 15727616 (4k) blocks long.
```

`pvresize` tells LVM about the larger partition. (Newer versions of `growpart` do that themselves, and a second time does no
harm.) `lvextend` enlarges the volume, and because of `-r` the file system too, whichever type it is. `sudo lvs` shows the names
of the group and the volume. A server installed by Ubuntu has `/dev/ubuntu-vg/ubuntu-lv`, usually on partition 3.

If LVM was given the whole disk, without a partition, leave out `growpart` and name the disk: `sudo pvresize /dev/sdb`.

## NOCHANGE: the partition can't grow

```
NOCHANGE: partition 1 is size 83883999. it cannot be grown
```

Look at `lsblk` again. If the partition is as large as the disk, all is well: go on with step 3. Otherwise another partition
begins right behind it, and a partition can only grow into free space that follows it. The other message for the same
situation is `could only be grown by 2046 [fudge=2048]`.

**It's a swap partition.** Debian's installer often puts one there:

```
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   40G  0 disk
├─sda1   8:1    0   19G  0 part /
├─sda2   8:2    0    1K  0 part
└─sda5   8:5    0  974M  0 part [SWAP]
```

Swap holds nothing that you want to keep. Switch it off, and delete it. `sda2` is only the wrapper around `sda5`, so it goes too:

```sh
sudo swapoff /dev/sda5
sudo sfdisk --dump /dev/sda > sda-partitions.txt     # a copy of the table
sudo fdisk /dev/sda
```

```
Command (m for help): d
Partition number (1,2,5, default 5): 2

Partition 2 has been deleted.

Command (m for help): p
...
Device     Boot Start      End  Sectors Size Id Type
/dev/sda1  *     2048 39944191 39942144  19G 83 Linux

Command (m for help): w
```

`p` has to show the partition with your files, unchanged. If it doesn't, leave with `q`, and nothing has happened. After `w`,
go on with `growpart`. Then remove the line with `swap` from [`/etc/fstab`](/guides/fstab/), and [create a swap
file](/howto/add-swap/) in its place. If Debian now waits at each start with `Gave up waiting for suspend/resume device`, it's still
looking for the old partition. Write `RESUME=none` into `/etc/initramfs-tools/conf.d/resume`, and run `sudo update-initramfs -u`.

**It's a partition with files.** Then don't delete anything. Moving it to the end of the disk means starting the machine
from a rescue system with GParted, and hours of copying. It's mostly better to leave the first partition as it is, and to
use the free space in another way: make a new partition of it (`n` in [`fdisk`](/commands/fdisk/)), and [mount
it](/guides/add-a-disk/#3-create-a-file-system) in a folder of its own.

## Usual mistakes

- **Forgetting step 3.** `lsblk` shows the new size and `df` the old one. Only `df` tells you what you can use.
- **`resize2fs: Device or resource busy … Couldn't find valid filesystem superblock`**: you named the disk, `/dev/sda`. The file system
  is in `/dev/sda1`. On `xfs`, it says `Bad magic number in super-block`, because it's the wrong command.
- **`lsblk` shows the old size of the partition**, although the change was written: `sudo partprobe /dev/sda` makes the kernel
  read the table again. If it says that it couldn't, restart the machine.
- **`growpart` fails because the disk is completely full**, with `failed to make temp dir` or `failed: sfdisk --list`. It needs a
  few kilobytes in `/tmp`. Give it a place in memory: `sudo env TMPDIR=/dev/shm growpart /dev/sda 1`.
- **`MBR/dos partitioned disk is larger than 2TB`.** The old kind of [partition table](/commands/fdisk/#usual-mistakes) ends there, and
  `growpart` may then fail with `failed to resize` and change nothing. `sudo parted /dev/sda resizepart 1 2199GB` takes what's
  possible. For more, the disk needs GPT.
- **Expecting it to work backwards.** A provider can't make a disk smaller again. For that, you'd create a new one and copy.
- **Doing it by hand when it has happened already.** Images for the cloud often contain `cloud-init`, which enlarges the
  partition and the file system of `/` at every start. There, a restart is all it takes. Look with `df -h` first.
