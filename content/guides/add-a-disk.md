---
title: "Add a disk: partition, format and mount it"
description: "Put a new disk into use on Linux: find it with lsblk, partition it, create a file system, mount it, and add it to /etc/fstab so it survives a restart."
category: Work on servers
keywords: [mount new disk linux, format disk linux, fstab uuid, nofail, mkfs.ext4, add volume to server, attach storage, new hard drive, extend disk, resize partition, umount target is busy]
related: [guides/fstab, howto/use-a-bigger-disk, guides/lvm, errors/wrong-fs-type, errors/device-or-resource-busy, guides/raid, guides/encrypt-a-disk]
exercises: [how-full-is-it, who-has-the-file]
---

A new disk in a server, a volume that you added at your cloud provider, a second drive in a desktop: the
steps are the same. There are five, and only two of them can destroy anything.

| Step | Command | Destroys data? |
|---|---|---|
| 1. Find the disk | `lsblk` | no |
| 2. Divide it into partitions | `fdisk` | **yes**, once you type `w` |
| 3. Create a file system | `mkfs.ext4` | **yes**, at once |
| 4. Mount it in a folder | `mount` | no |
| 5. Mount it at every start | `/etc/fstab` | no, but a mistake can keep the machine from starting |

This practice machine has no disks, so none of this can be run here. The output below comes from a server with
Ubuntu and a new disk of 20 GB. Your names and sizes will be different, and that's what matters most: **`sdb` here
may be the disk with your data on your machine.** Never copy steps 2 and 3 without checking the name.

If the disk already has files on it that you want to keep, leave out steps 2 and 3.

## 1. Find the disk

```sh
lsblk -f
```

```
NAME    FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb
vda
├─vda1  ext4   1.0   cloudimg-rootfs 49f4dbbd-3903-43fd-a853-f3182dc12f52   10.7G    15% /
├─vda14
├─vda15 vfat   FAT32 UEFI            5FA9-57B3                              98.2M     6% /boot/efi
└─vda16 ext4   1.0   BOOT            57ca1e72-7b1f-4185-ac6f-14411cb96695  755.4M     7% /boot
```

`vda` holds the system: one of its partitions is mounted at `/`. `sdb` is new. It has no partitions, no file
system, and isn't mounted. Check that the size and the model fit what you bought. On a virtual server, the model only
names the software behind it:

```sh
lsblk -d -o NAME,SIZE,MODEL
```

```
NAME SIZE MODEL
sdb   20G QEMU HARDDISK
vda   14G
```

Is there something on it after all? `wipefs` without options only shows what it finds:

```sh
sudo wipefs /dev/sdb
```

No output means that no known partition table and no file system was found. If a line appears, stop, and find out
whose data it is.

If the new disk isn't in the list, look at the end of `sudo dmesg`. Names differ: `sdb` in most machines,
`nvme1n1` for fast SSDs, `vdb` or `xvdf` on virtual servers.

## 2. Create a partition

A partition is a section of the disk. One for the whole disk is right in most cases. (A volume from a cloud provider
is often used without any: then leave out this step, and write `/dev/sdb` where this page has `/dev/sdb1`. It's easier
to enlarge later.) [`fdisk`](/commands/fdisk/) asks questions, and **nothing is written before you type `w`**. With `q`
you leave without a change.

```sh
sudo fdisk /dev/sdb
```

Type `g` for a new, empty partition table, then `n` for a new partition, and press Enter three times to
accept what it offers. `p` shows the plan:

```
Command (m for help): p
Disk /dev/sdb: 20 GiB, 21474836480 bytes, 41943040 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 5DA6FF6C-538B-4571-B574-D05104C0B2A0

Device     Start      End  Sectors Size Type
/dev/sdb1   2048 41940991 41938944  20G Linux filesystem
```

Is it the right disk, with the right size? This is the last moment to say no. Then type `w`. `g` and `w`
together make everything that was on the disk unreachable.

`lsblk` now shows `sdb1` below `sdb`. On an NVMe disk it's called `nvme1n1p1`.

## 3. Create a file system

A partition is only space. The file system is what makes files and folders out of it.

```sh
sudo mkfs.ext4 -L data /dev/sdb1
```

```
mke2fs 1.47.0 (5-Feb-2023)
Creating filesystem with 5242368 4k blocks and 1310720 inodes
Filesystem UUID: 6b19796c-27d0-425a-a986-2e0185e7e783
...
Writing superblocks and filesystem accounting information: done
```

**This replaces whatever was there, and there's no way back.** [`mkfs`](/commands/mkfs/) protects you only a little:
it refuses if the partition is mounted, and asks if it finds an old file system:

```
/dev/sdb1 contains a ext4 file system labelled 'data'
	last mounted on /srv/data on Wed Dec 23 11:38:57 2026
Proceed anyway? (y,N)
```

If you see that question and didn't expect it, the answer is no. In a script it doesn't even ask.

`-L data` gives it a label, so that you recognise it later. `ext4` is a good choice for nearly everything.
Red Hat uses `xfs` (`mkfs.xfs`), which can be made larger but not smaller. For a stick that Windows and Macs should
read, take `exfat`.

## 4. Mount it

Choose a folder where its files should appear, create it, and connect the two:

```sh
sudo mkdir -p /srv/data
sudo mount /dev/sdb1 /srv/data
df -h /srv/data
```

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1        20G   24K   19G   1% /srv/data
```

The folder should be empty: files that were in it before are hidden as long as the disk is mounted. The missing
gigabyte is kept back for root, so that a full disk doesn't stop the system.

A new file system belongs to root. If you or a program should write there, change the owner of the folder **after**
mounting:

```sh
sudo chown ada:ada /srv/data
```

The folder `lost+found` belongs to the file system. Leave it there.

## 5. Mount it at every start

What you mounted by hand is gone after a restart. Permanent mounts are lines in `/etc/fstab`. Names such as `sdb`
can change when another disk is added, so use the UUID:

```sh
sudo blkid /dev/sdb1
```

```
/dev/sdb1: LABEL="data" UUID="6b19796c-27d0-425a-a986-2e0185e7e783" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="…"
```

Make a copy of the file, then open it:

```sh
sudo cp /etc/fstab /etc/fstab.bak
sudo nano /etc/fstab
```

Add one line at the end:

```
UUID=6b19796c-27d0-425a-a986-2e0185e7e783  /srv/data  ext4  defaults,nofail  0  2
```

| Field | Here | Means |
|---|---|---|
| 1 | `UUID=…` | what to mount. Not the `PARTUUID` |
| 2 | `/srv/data` | the folder, which must exist |
| 3 | `ext4` | the file system |
| 4 | `defaults,nofail` | settings, separated by commas |
| 5 | `0` | for an old backup program. Always `0` |
| 6 | `2` | check it at the start, after the main disk. `0` for never, and for `xfs` |

**`nofail` is important.** Without it, a server whose second disk is missing or broken waits for 90 seconds, and then
stops in *emergency mode*, where nobody can log in over the network. With it, the server starts, and only the disk is
missing.
Leave `nofail` out only if the machine is useless without that disk. More options, and lines for network drives, are
in [the guide to /etc/fstab](/guides/fstab/).

## Test it before you restart

A mistake in this file shows itself at the next start, perhaps months later. So test it now. Unmount the disk, let
`findmnt` check the file, then let the system mount what's in it:

```sh
sudo umount /srv/data
sudo systemctl daemon-reload
sudo findmnt --verify
sudo mount -a
findmnt /srv/data
```

```
Success, no errors or warnings detected
TARGET    SOURCE    FSTYPE OPTIONS
/srv/data /dev/sdb1 ext4   rw,relatime
```

The last command has to show your folder. Ubuntu servers often get a warning (`[W]`) about `/swap.img` as well, which
is harmless.

**Don't rely on `mount -a` being silent:** if the UUID has a typo, `nofail` makes it skip that line without a word.
`findmnt --verify` finds that one:

```
/srv/data
   [E] unreachable on boot required source: UUID=6b19796c-27d0-425a-a986-2e0185e7e784

0 parse errors, 1 error, 0 warnings
```

And `mount -a` finds others, such as `default` instead of `defaults`: `wrong fs type, bad option, bad superblock …`.
If something is wrong and you don't see what, go back: `sudo cp /etc/fstab.bak /etc/fstab`.

If you can, restart now, while you remember what you did. Then look with `df -h`.

## Unmount it: "target is busy"

```sh
sudo umount /srv/data
```

It's `umount`, without the first `n`. After it, you can take the disk out. If something still uses it, you get this:

```
umount: /srv/data: target is busy.
```

Often it's your own shell, because you are in that folder: type `cd` and try again. Otherwise this lists the programs:

```sh
sudo lsof /srv/data
```

Stop them properly, a database with `systemctl stop`. More about it:
[device or resource busy](/errors/device-or-resource-busy/). When the disk is gone for good, remove its line from
`/etc/fstab` too.

## The provider has made the disk larger

With a cloud server you often don't add a disk but enlarge the one you have. Afterwards, `lsblk` shows a
larger disk with a partition of the old size. Two more steps are needed. They work while the disk is in use, and they
keep your data, but have a backup all the same:

```sh
sudo growpart /dev/vda 1         # the partition: disk, space, number
sudo resize2fs /dev/vda1         # the file system, for ext4
sudo xfs_growfs /                # ... for xfs, with the folder instead
```

Without a partition, the second step is enough, with the name of the disk. `growpart` is in the package
`cloud-guest-utils` on Debian and Ubuntu, `cloud-utils-growpart` on Fedora. If `lsblk` shows `lvm` in the column TYPE,
your system has another layer in between, and these commands aren't enough: see [LVM](/guides/lvm/). The whole way,
with the output of each step, is in [use a bigger disk](/howto/use-a-bigger-disk/).

## Usual mistakes

- **Confusing the disk and the partition.** You partition `sdb`, but format and mount `sdb1`.
- **`mkfs` on a disk "that Linux can't read".** First ask why. `wrong fs type` can also mean that you took the wrong
  name, or that it was made on Windows or a Mac. Afterwards it's empty.
- **`chown` before mounting.** That changes the empty folder below, not the disk.
- **A backup on a second partition of the same disk.** Disks break as a whole. See
  [backups](/guides/backups/).
- **The disk wasn't mounted, and a program wrote into the empty folder**, onto the main disk. `df` shows a full disk,
  and the files seem to be nowhere. Unmount, and look into the folder.
- **Pulling out a disk that's still mounted.** Data may be waiting to be written. `umount` first.
