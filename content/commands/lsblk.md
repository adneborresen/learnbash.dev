---
title: lsblk
description: Lists disks and their partitions as a tree, with sizes and the folders where they are mounted.
category: Disk and system
keywords: [list disks, find usb stick, partitions, block devices, disk size, uuid, /dev/sda]
usage: lsblk [OPTION]... [DEVICE]...
options:
  - flags: ["-f", "--fs"]
    text: Show the file system, the label, the UUID and the free space of each partition.
  - flags: ["-o", "--output"]
    arg: COLUMNS
    text: Show these columns, separated by commas, such as NAME,SIZE,MODEL.
  - flags: ["-d", "--nodeps"]
    text: Show only whole disks, without their partitions.
  - flags: ["-p", "--paths"]
    text: Show the full names, such as /dev/sda1.
  - flags: ["-e", "--exclude"]
    arg: NUMBERS
    text: Leave out kinds of devices by number; 7 hides the loop devices.
  - flags: ["-b", "--bytes"]
    text: Show sizes in bytes.
  - flags: ["-n", "--noheadings"]
    text: Leave out the line with the names of the columns, for scripts.
  - flags: ["-J", "--json"]
    text: Print the list as JSON.
related: [commands/mount, commands/df, commands/dd, commands/dmesg, guides/raid, guides/encrypt-a-disk]
exercises: []
---

`lsblk` is on nearly every Linux server and desktop, but not on this practice machine, which has no
disks: everything here lives in memory.

## Which disks are there?

```sh
lsblk
```

```
NAME   MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
sda      8:0    0 232.9G  0 disk
├─sda1   8:1    0     1G  0 part /boot
└─sda2   8:2    0 231.9G  0 part /
sdb      8:16   0 465.8G  0 disk
└─sdb1   8:17   0 465.8G  0 part /srv/data
sdc      8:32   1  14.9G  0 disk
└─sdc1   8:33   1  14.9G  0 part
```

This machine has three disks. `sda` has two partitions; the second one holds the system. `sdc` is
removable (`RM` is 1) and has the size of a 16 GB USB stick: `lsblk` counts in units of 1024, so numbers
are smaller than on the package. It isn't mounted: the last column is empty.

The names appear in commands with `/dev/` in front: `/dev/sdc1`. Fast SSDs are called `nvme0n1`, with
partitions such as `nvme0n1p1`; virtual servers often have `vda`.

## Find the USB stick you plugged in

Run `lsblk` before and after. The new line is your stick. The model helps when there are several:

```sh
lsblk -d -o NAME,SIZE,MODEL,TRAN
```

```
NAME   SIZE MODEL                      TRAN
sda  232.9G Samsung SSD 870 EVO 250GB  sata
sdb  465.8G WDC WD5000LPCX-24VHAT0     sata
sdc   14.9G Ultra Fit                  usb
```

Be certain before you use a name with `dd` or `mkfs`: they erase what's there.

## File systems and UUIDs

```sh
lsblk -f
```

```
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb
└─sdb1 ext4   1.0   data  5a1d7c0e-3f52-4c0e-9a51-0d6f2b7a9e11  198.6G    54% /srv/data
```

On a partition, an empty FSTYPE means that there's no file system yet. The UUID belongs in `/etc/fstab`,
because names such as `sdb` can change when a disk is added.

## In scripts

`-n` leaves out the heading and `-o` picks the column:

```sh
lsblk -ndo SIZE /dev/sdb
```

The answer can have a space in front, such as ` 20G`. With `-b` it's a plain number of bytes that a script can
compare.

## Usual mistakes

- **A long list of `loop0`, `loop1` …** on Ubuntu: those are installed snap packages, not disks. Hide
  them with `lsblk -e 7`.
- **Confusing the disk and the partition.** You mount `sdc1`, not `sdc`.
- **Using it to see how full a disk is.** `SIZE` is the total. `df -h` or `lsblk -f` show what's free.
- **The new disk doesn't appear.** Look at the last lines of `sudo dmesg`.
