---
title: "RAID: two disks that hold the same data"
description: "Set up a RAID 1 on Linux with mdadm, mount it at every start, replace a broken disk, and get a mail when one fails. With the RAID levels compared."
category: Work on servers
keywords: [mdadm, software raid, raid 1, mirror two disks, raid levels, raid 5 or raid 10, "/proc/mdstat", degraded array, replace failed disk raid, mdadm.conf, md127, "active (auto-read-only)"]
related: [guides/add-a-disk, guides/backups, guides/lvm, guides/fstab, commands/lsblk, howto/is-the-disk-failing, howto/send-an-email, errors/wrong-fs-type]
exercises: []
---

With a RAID 1, two disks hold the same data. When one of them breaks, the server goes on with the other, and you replace the broken one.

**A RAID isn't a backup.** What you delete is deleted on both disks in the same moment, and so is what a faulty program or an intruder
destroys. You need [a backup](/guides/backups/) as well.

This page is about disks for data, not about the one from which the server starts. It uses `mdadm`, the RAID of Linux itself. We ran it on
Ubuntu servers, 24.04 and 26.04, with two test disks of 1 GB. What it says about Fedora and Red Hat is from documentation.

## Which level?

| Level | Disks | How many may break | Space with disks of 4 TB | For |
|---|---|---|---|---|
| 0 | 2 or more | **none**: one breaks, all is lost | 8 TB from 2 disks | speed, for data you can lose |
| 1 | 2 | 1 | 4 TB from 2 disks | most servers. The simplest one |
| 5 | 3 or more | 1 | 8 TB from 3 disks | more space from the same disks. Slower at writing |
| 6 | 4 or more | 2 | 8 TB from 4 disks | many large disks |
| 10 | 4 or more | 1, or 2 if they aren't from the same pair | 8 TB from 4 disks | databases: safe and fast |

With large disks, prefer 6 or 10 to 5. After a failure, all other disks are read from beginning to end. That takes many hours, and with
level 5, no second one may break during that time.

## Create it

**This overwrites both disks.** So first be sure which ones are empty:

```sh
lsblk
sudo wipefs -n /dev/sda /dev/sdb
```

```
NAME    MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda       8:0    0    1G  0 disk
sdb       8:16   0    1G  0 disk
vda     253:0    0   10G  0 disk
├─vda1  253:1    0    9G  0 part /
…
```

`wipefs -n` changes nothing. It lists what it finds on the disks, and here it found nothing. If a line appears, stop. **On your machine,
`sda` may be the disk with the system.**

**1. Make one partition on each disk**, a little smaller than the disk. If you have to replace a disk one day, the new one may have a few
megabytes less, and then it still fits. Start [`sudo fdisk /dev/sda`](/commands/fdisk/), and type:

| Type | For |
|---|---|
| `g` | a new partition table |
| `n`, Enter, Enter, `-100M` | a partition that leaves 100 MB free at the end |
| `t`, `raid` | its type |
| `p` | look at the plan: is it the right disk? |
| `w` | write it. Before that, nothing has changed, and `q` leaves without a change |

Then the same for `/dev/sdb`.

**2. Join them.** If `mdadm` is missing, install the package of that name.

```sh
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sda1 /dev/sdb1
```

```
mdadm: Note: this array has metadata at the start and
    may not be suitable as a boot device. …
Continue creating array? y
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
```

This question is only about disks from which the computer starts. For a data disk, answer `y`. But if there's a line such as
`/dev/sda1 appears to contain an ext2fs file system`, there are files on it: answer `n`.

Ubuntu 26.04 first offers a `write-intent bitmap`. Answer `y`. If a disk is only gone for a short time, Linux then copies what has changed,
and not the whole disk.

`/dev/md0` is the new disk that consists of both. Such a group of disks is called an *array*. Linux now copies one to the other, and you can
already use it:

```sh
cat /proc/mdstat
```

```
md0 : active raid1 sdb1[1] sda1[0]
      944128 blocks super 1.2 [2/2] [UU]
      [============>........]  resync = 60.8% (574848/944128) finish=0.0min speed=95808K/sec
```

With disks of several terabytes, that takes hours. **`[UU]` is what you want to see:** each `U` is a disk that works. A missing one is `_`.

**3. Write down its name.** Without this step, it can have another one after a restart, usually `/dev/md127`:

```sh
sudo mdadm --detail --scan | sudo tee -a /etc/mdadm/mdadm.conf
sudo update-initramfs -u
```

`tee -a` adds a line to the file. The second command copies the file into the small system that starts the server, and may take a minute.
On Fedora and Red Hat, the file is `/etc/mdadm.conf`, and the second command is `sudo dracut -f`.

**4. Give it a file system, and a line in `/etc/fstab`,** as with any other disk. Use `md0`, never `sda1` or `sdb1`:

```sh
sudo mkfs.ext4 -L data /dev/md0
sudo mkdir -p /srv/data
sudo blkid /dev/md0
sudo nano /etc/fstab
```

```
UUID=6a34ba06-0728-49a5-86d3-0aa19be603e3  /srv/data  ext4  defaults,nofail  0  2
```

The UUID is the one that `blkid` shows. [Test the line](/guides/fstab/#test-it-before-you-restart), and mount it with `sudo mount -a`.
`lsblk` now shows `md0` below both disks.

## Be told when a disk fails

A RAID with one broken disk works as before. **If nobody tells you, you notice it when the second one breaks.** Ubuntu watches the disks and
sends a mail to `root`. On a new server, this mail never arrives, because nothing there can send mail. Try it:

```sh
sudo mdadm --monitor --scan --oneshot --test
```

If it answers `/usr/sbin/sendmail: not found`, install [`msmtp-mta`](/howto/send-an-email/), and write its settings into `/etc/msmtprc`,
where they're valid for the whole system. **Your password is in this file, and at first every user can read it.** So run
`sudo chmod 600 /etc/msmtprc`. In `/etc/mdadm/mdadm.conf`, change the line with `MAILADDR` to your address, for example
`MAILADDR ada@example.com`. Load it with `sudo systemctl restart mdmonitor`, and test again.

When a disk fails, a mail with the subject `Fail event on /dev/md0:web01` arrives, up to a minute later.

## Replace a broken disk

Try this once while there's nothing important on the RAID, and add the same disk again at the end. `--fail` declares a disk broken:

```sh
sudo mdadm /dev/md0 --fail /dev/sdb1
cat /proc/mdstat
```

```
md0 : active raid1 sdb1[1](F) sda1[0]
      944128 blocks super 1.2 [2/1] [U_]
```

`(F)` marks the broken one. The files are still there, and you can go on writing.

**Never use `--fail` on the last good disk.** It says `Device or resource busy`, but from then on nothing more is written to the RAID until
a restart. We lost the file that we had written a moment before.

**1. Find the right disk in the case.** If you pull out the good one, the last copy is gone. `lsblk -d -o NAME,SIZE,MODEL,SERIAL` shows the
serial numbers, which are also on the labels. If the broken disk isn't in the list any more, look for the number of the good one, and don't
touch that.

**2. Take it out of the RAID,** then out of the case. If the server can't change disks while it runs, switch it off in between:

```sh
sudo mdadm /dev/md0 --remove /dev/sdb1
```

If it says `stat failed for /dev/sdb1: No such file or directory`, Linux doesn't see the disk at all. Write `--remove detached` instead.

**3. Put in the new disk.** Look at `lsblk` again, because names can change. Make a partition on it as above, at least as large as the one
on the other disk. Then add it:

```sh
sudo mdadm /dev/md0 --add /dev/sdb1
cat /proc/mdstat
```

A line such as `recovery = 39.0%` shows how far it is. Until it says `[UU]` again, nothing else may break.

**The disk still works, but [reports errors](/howto/is-the-disk-failing/)?** If you can connect a third one, let the new one take over
first. Then there are two copies all the time: `--add /dev/sdc1` as above, then `sudo mdadm /dev/md0 --replace /dev/sda1 --with /dev/sdc1`.
When `/proc/mdstat` marks the old one with `(F)`, take it out with `--remove`.

## A disk is missing after a restart

Ubuntu 26.04 waits half a minute for the missing disk, and then starts the RAID with the other one. Ubuntu 24.04 doesn't. With `nofail` in
`/etc/fstab`, the server starts, but the folder is empty, and there's no message and no mail:

```
$ cat /proc/mdstat
md0 : inactive sda1[0](S)
$ sudo mount /dev/md0 /srv/data
mount: /srv/data: can't read superblock on /dev/md0.
```

The data isn't lost. Linux waits for the second disk. Start the RAID with one:

```sh
sudo mdadm --run /dev/md0
sudo mount -a
```

Now replace the other one, with steps 1 and 3 above. There's nothing to remove any more. From here on, the RAID also starts with one disk
by itself, as it does if the disk had failed before the restart.

## Check it from time to time

A place on a disk can go bad, and nobody notices because nobody reads it. So Ubuntu compares the two disks once a month. This starts it by
hand. The last line shows how many differences there are, and should print `0`. If not, look [whether a disk is
failing](/howto/is-the-disk-failing/):

```sh
sudo mdadm --action=check /dev/md0
sudo mdadm --wait /dev/md0
cat /sys/block/md0/md/mismatch_cnt
```

## Other ways

- [LVM](/guides/lvm/) can keep a single volume on two disks: `lvcreate --type raid1 -m 1`.
- Btrfs and ZFS are file systems with a RAID of their own. They keep checksums, so they know which of two different copies is the right one.
- With a RAID controller, or on a rented virtual server, Linux sees one disk, and you need none of this.

## Usual mistakes

| What you see | What to do |
|---|---|
| `unknown filesystem type 'linux_raid_member'` | You tried to mount one of the disks. Mount `/dev/md0` |
| `/dev/md127` instead of `/dev/md0` | [Step 3](#create-it) is missing. With a UUID in `/etc/fstab`, it's still mounted |
| `/dev/sdb1 not large enough to join array` | The partition on the new disk is too small |
| `active (auto-read-only)` | Harmless. It changes when something is written |
| `DeviceDisappeared event … /dev/md/md0` in the test of the mail | Harmless, if `/proc/mdstat` says `[UU]` |
| `failed to add /dev/sda1 to /dev/md0: Invalid argument` | The RAID is from a newer system. One made on Ubuntu 26.04 can't be read by 24.04, so have a rescue stick with 26.04 |

**Don't use `mdadm --create` to repair a RAID.** It makes a new one, and can overwrite what you want to save. An existing one is started
with its partitions: `sudo mdadm --assemble /dev/md0 /dev/sda1 /dev/sdb1`.
