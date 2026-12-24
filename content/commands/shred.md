---
title: shred
description: Overwrites a file before deleting it, so that it's hard to recover. On SSDs and many file systems it can't promise that.
category: Files and folders
keywords: [secure delete, delete file permanently, wipe disk, erase file securely, overwrite file, unrecoverable, sell old disk, srm]
usage: shred [OPTION]... FILE...
options:
  - flags: ["-u", "--remove"]
    text: Delete the file after overwriting it.
  - flags: ["-v", "--verbose"]
    text: Show each pass as it happens, which is useful for whole disks.
  - flags: ["-n", "--iterations"]
    arg: NUM
    text: Overwrite this many times instead of 3.
  - flags: ["-z", "--zero"]
    text: Finish with a pass of zeros, so that it does not look like random data.
  - flags: ["-x", "--exact"]
    text: Overwrite exactly the size of the file, without rounding up to a whole block.
  - flags: ["-f", "--force"]
    text: Change the permissions if you may not write to the file.
related: [commands/rm, howto/recover-a-deleted-file, commands/lsblk, commands/mkfs, guides/backups, guides/encrypt-a-disk]
exercises: []
setup: |
  mkdir -p export
  printf 'name;card\nAda;4111 1111 1111 1111\n' > export/customers.csv
  printf 'token=4f1c-77ab-09de\n' > export/token.txt
  printf 'name;card\nBen;5500 0000 0000 0004\n' > export/refunds.csv
---

## What it does

`rm` only removes the name. The contents stay on the disk until something else needs the space, and special
tools may still find them. `shred` writes random data over the contents first. With `-u`, it deletes the
file afterwards:

```run
ls export
shred -u export/customers.csv
ls export
```

```output
customers.csv  refunds.csv  token.txt
refunds.csv  token.txt
```

It asks nothing, and there's no undo. Without `-u`, the file stays, full of random data:

```run
grep -c token export/token.txt
shred export/token.txt
grep -c token export/token.txt
```

```output
1
0
```

**Before you rely on it, read the next section.** `shred` was made for magnetic disks that write new data to
the same place as the old. Most machines today work in another way.

## Where it fails

| Where the file is | Does `shred` help? |
|---|---|
| Magnetic disk with ext4 or XFS and their usual settings, or FAT | Yes |
| SSD, USB stick, memory card | Not reliably. The device writes to another place and keeps the old data for a while |
| Btrfs, ZFS, and others that copy on write | No. New data always goes to a new place |
| A file system that also keeps contents in its journal, such as ext4 with `data=journal` | Not reliably. A copy may be left in the journal |
| Network drives, cloud disks, anything with snapshots | No. You don't know where else the data is |

`shred` can't notice any of this. It reports no error, and the file is gone from the folder either way.

Even on the right disk, it only overwrites this one file. Older versions of it, the temporary copy of an
editor, the backup and the download folder still have the contents.

## What works instead

- **Encrypt the disk before anything secret is on it.** Then everything is unreadable without the key,
  deleted files too. On Linux that's [LUKS](/guides/encrypt-a-disk/), usually one tick during the installation. On a Mac it's
  FileVault, on Windows BitLocker.
- **Encrypt single files** that you pass on, for example with `gpg -c export.csv`, and don't leave the
  readable version lying around.
- **A password, key or token that got out: change it.** That's the only thing that surely makes the old one
  useless.
- **Keep it off the disk.** On most Linux systems, `mktemp -p /dev/shm` creates a file in memory. It's gone
  after a restart, and only reaches the disk if the machine swaps.

## A whole disk, before you give it away

For a magnetic disk, `shred` is a good choice, because it reaches everything, deleted files included. It
destroys all that's on the disk, so be sure which one it is:

```sh
lsblk -o NAME,SIZE,MODEL,MOUNTPOINTS
```

```
NAME     SIZE MODEL                  MOUNTPOINTS
sda    232.9G Samsung SSD 870 EVO
├─sda1     1G                        /boot
└─sda2 231.9G                        /
sdb    465.8G WDC WD5000LPCX-24VHAT0
└─sdb1 465.8G
```

The old disk is `sdb`: the right size, the right model, and mounted nowhere. This practice machine has no
disks, so you can't try it here:

```sh
sudo shred -v -n 1 /dev/sdb
```

This takes hours. One pass is enough for today's disks; three only take longer.

An SSD has its own command for erasing everything. For NVMe, that's `nvme format` with `--ses=1`, from the
package `nvme-cli`. For others, look for "secure erase" in the manufacturer's tool or in the computer's setup.

## See what happens

`-v` shows each pass, `-n` sets the number, and `-z` adds a last one with zeros:

```run
shred -v -n 1 -z export/refunds.csv
ls -l export/refunds.csv
```

```output
shred: export/refunds.csv: pass 1/2 (random)...
shred: export/refunds.csv: pass 2/2 (000000)...
-rw-r--r-- 1 learner learner 4096 … export/refunds.csv
```

The file was tiny and now has 4096 bytes. `shred` fills the whole block, because remains of older files can
be at its end.

## Usual mistakes

- **Shredding the file and forgetting the backup**, the attachment and the trash.
- **"failed to open for writing: Is a directory"**: `shred` doesn't take folders. For the files in one:
  `find old-export -type f -exec shred -u {} +`. Run it with `-print` instead of `-exec …` first.
- **A file with two names.** After `shred`, the contents are gone under the [other name](/commands/ln/) too.
- **Typing `/dev/sda` out of habit.** That's often the disk the system runs from.
- **On a Mac**, there's no `shred`. With FileVault switched on, deleting is usually enough.
