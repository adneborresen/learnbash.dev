---
title: fsck
description: "Checks a file system for errors and repairs it. Only on a disk that isn't mounted, or it makes the damage worse."
category: Disk and system
keywords: [repair file system, check disk linux, e2fsck, fsck.ext4, xfs_repair, btrfs check, "UNEXPECTED INCONSISTENCY; RUN fsck MANUALLY", lost+found, fsck on boot, "structure needs cleaning", corrupted disk, chkdsk linux, check filesystem, repair filesystem]
usage: fsck [OPTION]... DEVICE
options:
  - flags: ["-n"]
    text: Only look. Answer every question with no, and change nothing.
  - flags: ["-f"]
    text: Check everything, even if the file system is marked as clean. Only for ext2, ext3 and ext4.
  - flags: ["-y"]
    text: Answer every question with yes, and so repair everything without asking.
  - flags: ["-p"]
    text: Repair what is harmless without asking, and stop if there is more. That's what happens at the start of the system.
related: [errors/read-only-file-system, commands/mkfs, guides/fstab, howto/is-the-disk-failing, guides/how-linux-starts, commands/lsblk, commands/chroot]
exercises: []
---

## Never on a mounted disk

A file system that's in use changes all the time. If `fsck` repairs it at the same moment, the two write over each other's work, and
files are destroyed. So look first where it's mounted, unmount it, and only then repair it:

```sh
lsblk -f                      # the names, the types, and in the last column the folders
sudo umount /dev/sdb1
sudo fsck -f /dev/sdb1
```

If `umount` says `target is busy`, [a program still uses it](/errors/device-or-resource-busy/). `fsck.ext4` itself refuses as well:
`/dev/sdb1 is mounted. e2fsck: Cannot continue, aborting.` Don't look for a way around that. **For a USB stick with FAT, nothing stops
you:** there, `fsck` writes although the stick is mounted. For the disk the system runs from, see [below](#the-disk-with-the-system).

**If the disk itself is failing**, don't repair it: each access can make it worse. Lines with `I/O error` in `sudo dmesg` are the sign.
[Look at that first](/howto/is-the-disk-failing/), and save the files.

## Look, then repair

`-n` changes nothing, and `-f` means a full check:

```sh
sudo fsck -f -n /dev/sdb1
```

```
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Inode 13 ref count is 5, should be 1.  Fix? no

Unattached inode 15
Connect to /lost+found? no
…
data: ********** WARNING: Filesystem still has errors **********
```

(This practice machine has no disk. We tried everything on emulated Ubuntu servers, and damaged their disks on purpose.)

**Without `-f` it said `clean`, in spite of the damage.** It then only reads a mark that says whether the disk was last unmounted in order.

A repair can also go wrong. If the files matter and there's no copy of them, copy the whole disk first, with [`dd`](/commands/dd/): `if=` is
the damaged one, `of=` a new file on another disk, with enough space for all of it. Then the same as above, without `-n`:

```sh
sudo dd if=/dev/sdb1 of=/srv/backup/sdb1.img bs=4M status=progress
sudo fsck -f /dev/sdb1
```

It asks before each repair. `y` or Enter means yes, `a` means yes to all that follow. Hardly anybody can judge the single questions, so
`-y` is usual: it repairs everything without asking. That makes the file system whole again, but not every file. What can't be saved is cut
off or removed. Repeat it until it finds nothing more, and mount the disk again.

## Did it work?

| Exit status | Means |
|---|---|
| 0 | No errors |
| 1 | Errors were found and repaired: good news. A script with `set -e` stops all the same |
| 2 | Repaired, and the machine should be restarted |
| 4 | There are still errors |
| 8 | The check itself didn't work, for example because the disk is mounted |

## lost+found

A file whose name is lost goes to the folder `lost+found`, at the top of the disk. Its new name is a number:

```
$ sudo ls -l /srv/data/lost+found
…
-rw-r--r-- 1 root root     14 Dec 23 17:07 #15
-rw-r--r-- 1 root root 300000 Dec 23 17:07 #25
```

What's in them? `sudo sh -c 'file /srv/data/lost+found/*'` tells you. Without `sh -c`, your own shell looks for the names, and it may not
read this folder.

## The disk with the system

It's in use as long as the machine runs, so it's checked and repaired while the machine starts. These lines, for Ubuntu and Debian, order
a full check of all ext4 disks for the next start. **It repairs without asking**, as with `-y`, so save your files first:

```sh
echo 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT fsck.mode=force fsck.repair=yes"' |
  sudo tee /etc/default/grub.d/99-fsck.cfg
sudo update-grub
sudo reboot
```

On a large disk it takes long, and you can't reach the machine meanwhile. It may restart once more by itself. Afterwards, look at the
result, and take the order back. `findmnt -n -o SOURCE /` shows the name to use for `/dev/vda1`:

```sh
sudo tune2fs -l /dev/vda1 | grep -E 'state|checked'    # "clean", and the new date
sudo rm /etc/default/grub.d/99-fsck.cfg
sudo update-grub
```

In front of the screen, you don't need the file: press `e` in [GRUB's menu](/guides/how-linux-starts/#it-hangs-how-far-did-it-get), and add
`fsck.mode=force fsck.repair=yes` at the end of the line that begins with `linux`. Then press Ctrl+X. It counts for this start only.

### The start has stopped

At each start, harmless errors are repaired without a question. If there's more, you read `UNEXPECTED INCONSISTENCY; RUN fsck MANUALLY`, and
the machine waits. SSH doesn't work yet: you need the screen, or the console in your provider's control panel.

| What you see | What to do |
|---|---|
| `(initramfs)` | Type `fsck -y /dev/vda1`, with the name from the lines above it. Then `exit`, and the start goes on |
| `Press Enter for system maintenance` (Ubuntu 26.04) | Press Enter, then the same |
| `Give root password for maintenance` or `Enter root password …` | It's another disk, and this is [emergency mode](/guides/how-linux-starts/#emergency-mode). Log in. `systemctl --failed --full` shows the label or UUID of the disk, and `lsblk -f` which partition that is. Type `fsck -y /dev/sdb1`, then `exit` |

A cloud server with Ubuntu 24.04 may start in spite of the damage. `systemctl --failed` then shows `systemd-fsck-root.service`: order the
check as above. With a rescue system, such as a live USB stick, you can repair every disk, because none of them is in use there.

By itself, the system looks at every disk with a number other than 0 in the last field of [`/etc/fstab`](/guides/fstab/), at each start.
That's quick, because ext4 keeps a journal: after a power cut, it only has to finish what's written there.

## Other file systems

For XFS and Btrfs, `fsck` does nothing. It says so, and still ends with 0. They have commands of their own:

| Type | Look | Repair |
|---|---|---|
| FAT, exFAT (USB sticks) | `sudo fsck -n /dev/sdb1` | `sudo fsck -y /dev/sdb1` |
| XFS | `sudo xfs_repair -n /dev/sdb1` | `sudo xfs_repair /dev/sdb1` |
| Btrfs | `sudo btrfs check /dev/sdb1` | Not `--repair`: its manual advises against it. Copy the files first, and ask people who know it |

If `xfs_repair` says that there are `valuable metadata changes in a log`, mount the disk once and unmount it again. That finishes what was
begun. `-L` throws these changes away, so it's only for a disk that can't be mounted any more. A mounted Btrfs can check its data while it
works: `sudo btrfs scrub start -B /srv/archive`. NTFS belongs to Windows: repair it there, with `chkdsk`.

## Usual mistakes

- **`fsck /dev/sdb`** for the whole disk: `Bad magic number in super-block`. The file system is on the partition, `/dev/sdb1`. Don't type
  the `e2fsck -b 8193` that the message suggests.
- **`fsck -f -n` on a mounted disk.** It's harmless, but it reports errors that don't exist, because the disk changes while it looks.
- **`e2fsck: need terminal for interactive repairs`**: in a script, nobody can answer. Decide for `-n`, `-p` or `-y`.
- **Formatting instead.** [`mkfs`](/commands/mkfs/) also gives you a file system without errors, and without your files.
- **Again and again new errors on the same disk.** That isn't chance. The disk, its cable or the memory is failing.
