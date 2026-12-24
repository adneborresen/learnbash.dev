---
title: "LVM, step by step"
description: "Volumes that grow while they're in use: set up LVM, enlarge a volume with lvextend, add a disk, take a snapshot before an update, and remove it all again."
category: Work on servers
keywords: [logical volume manager, lvextend, extend lvm, ubuntu server only uses half of the disk, pvcreate vgcreate lvcreate, ubuntu-vg ubuntu-lv, lvm snapshot, resize logical volume, volume group, "Insufficient free space", pvmove, lvreduce]
related: [howto/use-a-bigger-disk, guides/add-a-disk, guides/fstab, commands/lsblk, guides/disk-full, guides/raid]
exercises: [how-full-is-it]
---

A partition has a fixed place on one disk. When it's full, the free space next door or on a second disk doesn't help. LVM puts a
layer in between: it collects disks in a pool, and you cut volumes of any size out of it. A volume can grow while programs are
using it, and it can stretch over several disks.

```
/srv/shop            the folder where the files are
    |
/dev/data/shop       a logical volume (LV) with a file system: a slice of the pool
    |
  data               the volume group (VG): the pool
  /    \
sda    sdb           physical volumes (PV): the disks in it
```

The names of the commands follow these layers: `pv…` for disks, `vg…` for the group, `lv…` for volumes. Most need `sudo`.

Did Ubuntu's installer leave half of your disk unused? Go straight to [the command for that](#ubuntu-uses-only-half-of-the-disk).

This practice machine has no disks, so nothing here can be run. The output comes from an Ubuntu server. Its system is on `vda`,
and `sda` and `sdb` are empty. **On your machine, `sda` may be the disk with everything on it.** Look at `lsblk` before each step
that names a disk.

## What is there already?

Three commands, one for each layer. If all of them print nothing, LVM isn't in use:

```sh
sudo pvs
sudo vgs
sudo lvs
```

```
  PV         VG   Fmt  Attr PSize   PFree
  /dev/sda   data lvm2 a--  <40.00g <20.00g
  VG   #PV #LV #SN Attr   VSize   VFree
  data   1   1   0 wz--n- <40.00g <20.00g
  LV   VG   Attr       LSize  Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  shop data -wi-ao---- 20.00g
```

The most important number is `VFree`: what's left in the pool. `<40.00g` is a little less than 40 GB, because LVM keeps some
space for itself. In `lsblk`, volumes have the type `lvm`.

## Set it up

```sh
lsblk                                     # which disk is the empty one?
sudo wipefs /dev/sda                      # shows what's on it. No output: nothing
sudo pvcreate /dev/sda                    # prepare the disk for LVM
sudo vgcreate data /dev/sda               # a group named data, with this disk
sudo lvcreate -n shop -L 20G data         # a volume named shop, 20 GB from data
```

```
  Physical volume "/dev/sda" successfully created.
  Volume group "data" successfully created
  Logical volume "shop" created.
```

If `pvcreate` finds something, it asks first: `WARNING: ext4 signature detected on /dev/sda at offset 1080. Wipe it? [y/n]`. If
you didn't expect that, the answer is `n`. It's either the wrong disk, or one with files. When `lvcreate` asks the same about the new
volume, it has found the remains of an older one in this place, and `y` is right.

A partition such as `/dev/sdb1` works as well as a whole disk. Leave some room in the group. What isn't given to a volume can go
later to the one that needs it.

From here on, the volume behaves like a partition. Its name is made of the group and the volume, `/dev/data/shop`:

```sh
sudo mkfs.ext4 -L shop /dev/data/shop
sudo mkdir -p /srv/shop
sudo mount /dev/data/shop /srv/shop
df -h /srv/shop
```

```
Filesystem             Size  Used Avail Use% Mounted on
/dev/mapper/data-shop   20G   24K   19G   1% /srv/shop
```

`/dev/mapper/data-shop` is a second name for the same volume. The line in [`/etc/fstab`](/guides/fstab/) that mounts it at every
start:

```
/dev/data/shop  /srv/shop  ext4  defaults,nofail  0  2
```

Here the name is as good as a UUID. LVM recognises its disks by what's written on them, whether they're called `sda` or `sdc`
today.

## Make a volume bigger

This is what you'll need most. It works while the volume is in use:

```sh
sudo vgs                                       # is there room? See VFree
sudo lvextend -r -L +10G /dev/data/shop
df -h /srv/shop
```

```
  Size of logical volume data/shop changed from 20.00 GiB (5120 extents) to 30.00 GiB (7680 extents).
  Logical volume data/shop successfully resized.
...
The filesystem on /dev/mapper/data-shop is now 7864320 (4k) blocks long.
Filesystem             Size  Used Avail Use% Mounted on
/dev/mapper/data-shop   30G   24K   28G   1% /srv/shop
```

- **`-r` enlarges the file system too**, whether it's ext4 or xfs. Without it, `lvs` shows the new size and `df` the old one. If you
  forgot it, catch up with `sudo resize2fs /dev/data/shop` for ext4, or `sudo xfs_growfs /srv/shop` for xfs.
- **`-L +10G` adds 10 GB, `-L 10G` means 10 GB in total.** The plus sign is easy to forget.
- **`-l +100%FREE` adds everything that's left.** This is the small `l`, which counts in percent, or in pieces of 4 MB, called
  extents: `-l +10` adds only 40 MB. (`vgcreate -s 16M` would make a group with larger pieces.)
- **Swap in a volume** has no file system, so leave out `-r`: `swapoff`, `lvextend`, `mkswap`, `swapon`. `mkswap` gives it a new
  UUID. If `/etc/fstab` names the old one, change the line to `/dev/data/swap`.

### Ubuntu uses only half of the disk

The installer of Ubuntu Server uses LVM and gives the system only a part of the disk, unless you change it there: half of it
between 20 and 200 GB, and 100 GB of a larger one. The rest waits in the group `ubuntu-vg`:

```sh
sudo vgs
```

```
  VG        #PV #LV #SN Attr   VSize   VFree
  ubuntu-vg   1   1   0 wz--n- <38.00g 19.00g
```

This gives all of it to the system, without a restart:

```sh
sudo lvextend -l +100%FREE -r /dev/ubuntu-vg/ubuntu-lv
```

Take `-L +15G` instead if you want to keep something for a [snapshot](#a-snapshot-before-an-update) or another volume. Other
systems have other names, such as `/dev/rhel/root` on Red Hat. `sudo lvs` shows them.

If `/` is already full to the last byte, `lvextend` stops with `write error failed: No space left on device`: LVM first wants to
save a copy of its settings in `/etc/lvm`. Delete something small, or leave out the copy this once with `-An`:

```sh
sudo lvextend -An -l +100%FREE -r /dev/ubuntu-vg/ubuntu-lv
```

If `VFree` is 0 and the disk is larger all the same, your provider has enlarged it. Then [the partition has to grow
first](/howto/use-a-bigger-disk/#with-lvm).

## The group is full: add a disk

```
  Insufficient free space: 5120 extents needed, but only 2559 available
```

The number of extents times 4 MB is the size. If you asked for the last 10 GB with `-L +10G`, and only a few megabytes are missing,
use `-l +100%FREE`. Otherwise the group needs another disk:

```sh
lsblk
sudo pvcreate /dev/sdb
sudo vgextend data /dev/sdb
sudo lvextend -r -L +20G /dev/data/shop
lsblk
```

```
NAME        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda           8:0    0   40G  0 disk
└─data-shop 252:0    0   50G  0 lvm  /srv/shop
sdb           8:16   0   60G  0 disk
└─data-shop 252:0    0   50G  0 lvm  /srv/shop
```

It's one volume with 50 GB, on two disks. **If one of the two breaks, the whole file system is lost**, and not only half of it. LVM
doesn't replace a [backup](/guides/backups/). It can keep every volume on two disks (`lvcreate --type raid1 -m 1`), but you have to
ask for it. Or put the volume group on [a RAID](/guides/raid/).

## A snapshot before an update

A snapshot keeps the state of a volume at one moment. It's made at once, because it only stores what changes afterwards. That
needs free room in the group:

```sh
sudo lvcreate -s -n before-update -L 5G data/shop
sudo lvs
```

```
  LV            VG   Attr       LSize  Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  before-update data swi-a-s---  5.00g      shop   0.16
  shop          data owi-aos--- 50.00g
```

`Data%` says how full it is. **At 100 the snapshot is broken and can't be used any more.** The volume itself isn't harmed. So give
it enough room for the changes that you expect, and don't keep it for weeks. It also makes writing slower.

**The update went well:** `sudo lvremove data/before-update` deletes only the snapshot.

**It went wrong:** go back. Everything written to the volume since then is lost, and the snapshot is used up:

```sh
sudo umount /srv/shop
sudo lvconvert --merge data/before-update
sudo mount /dev/data/shop /srv/shop
```

```
  Merging of volume data/before-update started.
  data/shop: Merged: 100.00%
```

If you forgot `umount`, the answer is `Merging of snapshot … will occur on next activation`, and the old state isn't back yet, not
even after unmounting and mounting again. Switch the volume off and on in between: `sudo umount /srv/shop`, then
`sudo lvchange -an data/shop` and `sudo lvchange -ay data/shop`.

The volume with the system can't be unmounted. There, the same answer means: restart the machine. The folder `/boot` is usually a
partition of its own, and not part of the snapshot. If the update brought a new kernel, choose the old one in the boot menu.

**You only need one old file:** mount the snapshot in another folder, and copy the file from there. xfs also needs the option
`nouuid`, because the snapshot has the same UUID as the original: `-o ro,nouuid`.

```sh
sudo mkdir -p /mnt/old
sudo mount -o ro /dev/data/before-update /mnt/old
```

## Make a volume smaller

Growing is safe. Shrinking isn't: if the volume gets smaller than the file system in it, the end is cut off. Make a backup first. The
volume can't be in use, and **xfs can't be made smaller at all** (`Xfs filesystem shrinking is unsupported`, or `File system reduce
is required and not supported (xfs)`).

```sh
sudo umount /srv/shop
sudo lvreduce -r -L 25G data/shop
sudo mount /dev/data/shop /srv/shop
```

```
shop: 11/3276800 files (0.0% non-contiguous), 251738/13107200 blocks
Resizing the filesystem on /dev/mapper/data-shop to 6553600 (4k) blocks.
...
  Size of logical volume data/shop changed from 50.00 GiB (12800 extents) to 25.00 GiB (6400 extents).
```

**Never leave out `-r` here.** It checks the file system and shrinks it before the volume. Newer versions of LVM, such as the one in Ubuntu
26.04, refuse to cut off a file system without it: `File system reduce is required`. Older ones only ask, with
`THIS MAY DESTROY YOUR DATA (filesystem etc.)`, and that's meant literally: afterwards,
`mount` says [`wrong fs type, bad option, bad superblock`](/errors/wrong-fs-type/). If this has just happened, write nothing, and set
the old size again with `lvextend`, without `-r`.

With xfs, create a new, smaller volume, and copy the files there. If there's room, that's the safer way for ext4 too.

## Take a disk out

The disk is old, or you want it back. If the other disks have enough room, LVM moves everything away from it while the volumes
are in use:

```sh
sudo pvs                          # PFree of the others: enough room?
sudo pvmove /dev/sda              # empty the disk. This can take hours
sudo vgreduce data /dev/sda       # take it out of the group
sudo pvremove /dev/sda            # remove the mark of LVM from it
```

```
  /dev/sda: Moved: 4.17%
  /dev/sda: Moved: 100.00%
  Removed "/dev/sda" from volume group "data"
  Labels on physical volume "/dev/sda" successfully wiped.
```

If the machine is restarted in the middle, nothing is lost. LVM goes on with it after the start. `sudo pvmove` without a name shows how
far it is, and finishes it.

## Remove everything

From the top layer down. **This deletes the files:**

```sh
sudo umount /srv/shop
sudo nano /etc/fstab              # remove the line for /srv/shop
sudo lvremove data/shop
sudo vgremove data
sudo pvremove /dev/sda /dev/sdb
```

`lvremove` asks before it deletes. Read the name in the question.

## What the messages mean

| Message | What to do |
|---|---|
| `Insufficient free space: … extents needed` | [Add a disk](#the-group-is-full-add-a-disk), or ask for less |
| `write error failed: No space left on device` | `/` is full: [add `-An`](#ubuntu-uses-only-half-of-the-disk) |
| `File system reduce is required (see resize2fs or --resizefs.)` | `-r` is missing. [Read this first](#make-a-volume-smaller) |
| `Can't open /dev/sdb exclusively. Mounted filesystem?` | The disk is in use. Look at `lsblk`: it's probably the wrong one |
| `Can't initialize physical volume … of volume group "data" without -ff` | It's in a group already, perhaps with files. Look at `sudo pvs`, and don't use `-ff` |
| `Cannot use /dev/sdb: device is partitioned` | There are partitions on it. Name one of them, `/dev/sdb1` |
| `Logical volume data/shop contains a filesystem in use` | `umount` it first |
| `Physical volume "/dev/sda" still in use` | There's still data on it: `pvmove` first |
| `unknown filesystem type 'LVM2_member'` | You tried to mount the disk. Mount the volume, `/dev/data/shop` |
| `Volume group "data" has insufficient free space (0 extents)` | No room for a snapshot |

## When you don't need it

- **A cloud server with one disk.** The provider enlarges the disk, and a partition at its end [grows without
  LVM](/howto/use-a-bigger-disk/). One layer less is one thing less to know at three in the morning.
- **A second disk for one purpose.** [A partition and a file system](/guides/add-a-disk/) do.
- **USB disks** that you also plug into other machines.

It's worth it if the machine is your own and has several disks, if you don't know yet which folder will need the space, or if you want
snapshots. The installers of Ubuntu Server and Red Hat set it up by themselves, so you may have it already.

## Usual mistakes

- **Giving everything to one volume on the first day.** Growing takes a minute and disturbs nobody. For shrinking, you have to
  switch off what uses the volume.
- **A snapshot as a backup.** It's on the same disks, and it depends on the original.
- **A hyphen in the name.** `/dev/ubuntu-vg/ubuntu-lv` is `ubuntu--vg-ubuntu--lv` in `df` and `lsblk`. The doubled ones belong to the
  name.
- **A disk from another machine shows no volumes.** `sudo vgchange -ay` switches them on. On Red Hat 9 and later, add the disk to LVM's
  list first: `sudo vgimportdevices data`.
