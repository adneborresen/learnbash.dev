---
title: "The file /etc/fstab, line by line"
description: "What the six fields of /etc/fstab mean, lines to copy for disks, sticks, NFS, Windows shares, swap and tmpfs, and how to test them before a restart."
category: Work on servers
keywords: [fstab explained, fstab options, mount at boot, automount linux, nofail, noexec, fstab uuid, fstab nfs, fstab cifs credentials, bind mount fstab, server does not boot after fstab, emergency mode]
related: [guides/add-a-disk, commands/mount, howto/add-swap, guides/how-linux-starts, guides/lvm, guides/encrypt-a-disk]
exercises: []
---

What you mount by hand is gone after a restart. `/etc/fstab` lists what the system mounts by itself at every start: one line for
each disk, network drive or swap file. A wrong line can keep a server from starting, so [test it](#test-it-before-you-restart)
while the server still runs.

This practice machine has no disks and no systemd. All output here comes from an Ubuntu server.

## The six fields

```
UUID=efe28871-dc3f-486c-8cf6-79c17c15d565  /srv/data  ext4  defaults,nofail  0  2
```

| Field | Here | Means |
|---|---|---|
| 1. What | `UUID=efe2…` | The disk, partition, network drive or file |
| 2. Where | `/srv/data` | The folder where it appears. `none` for swap |
| 3. Type | `ext4` | The file system: `ext4`, `xfs`, `vfat`, `nfs`, `swap` … |
| 4. Options | `defaults,nofail` | Settings, with commas and **without spaces** |
| 5. Dump | `0` | For an old backup program. Always `0` |
| 6. Check | `2` | When to check it at the start: `1` for `/`, `2` for other ext4 disks, `0` for never |

Any number of spaces or tabs can stand between the fields. Lines with `#` in front are comments. In the sixth field, write `0`
for everything that isn't ext4 or FAT: xfs, network drives, swap, tmpfs.

A folder with a space in its name needs `\040` instead of the space: `/srv/my\040photos`.

## What: UUID, name or label

Names such as `/dev/sdb1` are given in the order in which the disks are found. With one more disk, yesterday's `sdb` can be today's
`sdc`. The UUID was written on the partition when its file system was created, and stays with it:

```sh
sudo blkid /dev/sda1
```

```
/dev/sda1: LABEL="data" UUID="efe28871-dc3f-486c-8cf6-79c17c15d565" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="44ed370a-01"
```

Take the `UUID`, without the quotes, and not the `PARTUUID`. `LABEL=data` works as well, if you make sure that no second disk has the
same label. For [LVM](/guides/lvm/), write the name of the volume, `/dev/data/shop`. It doesn't change.

## The options people need

| Option | Effect |
|---|---|
| `defaults` | The usual settings (`rw,suid,dev,exec,auto,nouser,async`): read and write, mounted at the start, only by root. Needed only if no other option is there |
| `nofail` | The server starts even if this one is missing or broken |
| `ro` | Read only |
| `noexec` | Programs on it can't be started, although `bash script.sh` still works |
| `nosuid`, `nodev` | Ignore set-user-ID programs and device files. Good for disks that others can write to |
| `noatime` | Don't note when a file was read. Saves a little writing. The normal setting, `relatime`, is already sparing with it |
| `noauto` | Don't mount it at the start, only with `mount /mnt/stick` |
| `user` | Everybody may mount it, not only root, and unmount it again. Includes `noexec`, `nosuid` and `nodev` |
| `x-systemd.automount` | Mount it when somebody first opens the folder |
| `x-systemd.device-timeout=10s` | Wait 10 seconds for the disk, not 90 |
| `_netdev` | It's reached over the network, so wait for that |

**Use `nofail` for everything but the disk with the system.** With it, the start goes on without waiting. That has two
consequences:

- **Nothing tells you that a disk is missing.** Not even `systemctl --failed` lists it. (A damaged one is there, as `systemd-fsck@…`.) Look
  at `df -h`, or ask `sudo findmnt --verify`.
- **A service can start before its disk is there**, and write into the empty folder. If the files of a database are on this disk, type
  `sudo systemctl edit mysql`, and add two lines. It then waits for the disk, and doesn't start without it:

```
[Unit]
RequiresMountsFor=/srv/data
```

## Lines to copy

**A second disk**, and a volume of LVM:

```
UUID=efe28871-dc3f-486c-8cf6-79c17c15d565  /srv/data  ext4  defaults,nofail  0  2
/dev/data/shop                             /srv/shop  xfs   defaults,nofail  0  0
```

**A USB stick or another disk with FAT or exFAT.** These don't know owners, so you say here who gets the files, for all of
them at once. `chmod` and `chown` have no effect on it:

```
UUID=5632-49C3  /mnt/stick  vfat  noauto,user,uid=1000,gid=1000,umask=022  0  0
```

The numbers of a user are in the output of `id ada`. `umask` names the permissions that are taken away: `022` gives `rwxr-xr-x`, and `077`
hides everything from others. The same options work for a disk from Windows (NTFS), with the type `ntfs-3g` and the package of that name.
`findmnt --verify` warns that the kernel doesn't know this type, which is harmless.

**A folder of another Linux server ([NFS](/guides/share-folders/#nfs-between-linux-machines)).** It needs the package `nfs-common`, or `nfs-utils` on Fedora and Red Hat:

```
nas:/srv/export  /srv/nas  nfs  defaults,nofail,_netdev  0  0
```

**A shared folder of Windows or a NAS ([CIFS](/guides/share-folders/#connect))**, with the package `cifs-utils`:

```
//nas/photos  /srv/photos  cifs  credentials=/etc/nas-credentials,uid=ada,gid=ada,nofail,_netdev  0  0
```

Everybody can read `/etc/fstab`, so the password goes into a file that only root can read:

```sh
sudo touch /etc/nas-credentials
sudo chmod 600 /etc/nas-credentials
sudo nano /etc/nas-credentials
```

```
username=ada
password=…
```

For `nfs` and `cifs`, systemd knows without `_netdev` that they need the network. A disk that's reached over the network with
iSCSI does need it. If the other machine is often off, use `x-systemd.automount` together with `nofail`: nobody waits for it at
the start, only the first one who opens the folder. With `x-systemd.idle-timeout=10min` it's unmounted again when nobody uses it.
To try that without a restart: `sudo systemctl daemon-reload`, then `sudo systemctl start srv-nas.automount`. The name is the
folder's, with `-` instead of `/`.

**Swap**, as [a file](/howto/add-swap/) or a partition:

```
/swapfile  none  swap  sw  0  0
```

**A folder in memory.** It's fast, and empty after each restart. Always set a size. `mode=1777` lets everybody write there, as in
`/tmp`:

```
tmpfs  /srv/cache  tmpfs  size=200M,mode=1777  0  0
```

**An existing folder in a second place** (bind mount). Put it below the line for the disk that the folder is on, because
`mount -a` goes from top to bottom:

```
/srv/data/photos  /srv/www/photos  none  bind,nofail  0  0
```

## Test it before you restart

Make a copy, change the file, then go through four commands:

```sh
sudo cp /etc/fstab /etc/fstab.bak
sudo nano /etc/fstab

sudo systemctl daemon-reload     # systemd reads the file again
sudo findmnt --verify            # looks for mistakes in it
sudo mount -a                    # mounts what isn't mounted yet
findmnt /srv/data                # is it there, with the right options?
```

```
Success, no errors or warnings detected
TARGET    SOURCE    FSTYPE OPTIONS
/srv/data /dev/sda1 ext4   rw,relatime
```

You need both tests, because each one finds something else. Here are four wrong lines, one after the other: a UUID with a typing
error, the wrong file system, a space in the folder's name, and `default` instead of `defaults`:

```
findmnt: /etc/fstab: parse error at line 7 -- ignored
...
/srv/photos
   [E] unreachable on boot required source: UUID=5a1d7c0e-3f52-4c0e-9a51-0d6f2b7a9e11
/srv/data2
...
   [W] ext3 does not match with on-disk ext4
```

- **`findmnt --verify` doesn't check the options.** It says nothing about `default`. `mount -a` does: `wrong fs type, bad option, bad
  superblock on /dev/sda1`. [How to read that message](/errors/wrong-fs-type/).
- **`mount -a` says nothing about a missing disk** if the line contains `nofail`.
- **`mount -a` leaves alone what is mounted already.** After changing the options of such a line, use
  `sudo mount -o remount /srv/data`, and look with `findmnt /srv/data` whether they've arrived.
- **Swap isn't included.** `sudo swapon -a` tests it, and `swapon --show` has to list it. The warning
  `non-bind mount source /swapfile is a directory or regular file` is harmless.

A missing folder isn't a problem at the start, because systemd creates it. `mount -a` complains: `mount point does not exist`.

## The server doesn't start any more

systemd waits 90 seconds for a disk that isn't there. If the line has no `nofail`, it then gives up:

```
[ TIME ] Timed out waiting for device dev-d…1d7c0e-3f52-4c0e-9a51-0d6f2b7a9e11.
[DEPEND] Dependency failed for srv-data.mount - /srv/data.
[DEPEND] Dependency failed for local-fs.target - Local File Systems.
...
You are in emergency mode. After logging in, type "journalctl -xb" to view
system logs, "systemctl reboot" to reboot, or "exit"
to continue bootup.
Give root password for maintenance
(or press Control-D to continue):
```

With a wrong option there's no waiting: `[FAILED] Failed to mount srv-data.mount - /srv/data.` appears at once, and the rest is the
same.

**Try SSH first.** On Ubuntu 24.04, the start sometimes goes on behind this message, up to the normal login, and only the disk is missing. Then
correct the file with `sudo`, and that's all.

If SSH doesn't answer, go to the machine's screen, or to the console in your provider's web page. Log in as root, then:

```sh
findmnt --verify                 # which line is it?
nano /etc/fstab                  # put a # in front of it, or correct it
exit
```

`exit` reads the file again and goes on with the start, up to the login. If the mistake is still there, you're back in the same place.
If the file can't be saved, the main disk is mounted read only: `mount -o remount,rw /`. What to do when root has no password
is in [how Linux starts](/guides/how-linux-starts/#emergency-mode).

A network drive that can't be reached never leads to emergency mode. Without `nofail`, though, logging in can take much longer, because the
system waits for the attempt to end.

## Usual mistakes

- **`echo '…' | sudo tee /etc/fstab`** replaces the whole file. `tee -a` adds a line. With `sudo nano` this can't happen.
- **Spaces after the commas** in the options. The rest then counts as the next field. `findmnt --verify` reports a `parse error`.
- **The old line of a disk that's gone.** Remove it when you take out the disk. Without `nofail`, the next start ends in emergency
  mode.
- **The same UUID twice.** A disk that was copied with `dd` has the same UUID as the original. Give the copy a new one while
  it isn't mounted: for ext4, `sudo e2fsck -f /dev/sdc1`, then `sudo tune2fs -U random /dev/sdc1`. For xfs,
  `sudo xfs_admin -U generate /dev/sdc1`.
- **`mount: (hint) your fstab has been modified, but systemd still uses the old version`**: `sudo systemctl daemon-reload` is missing.
- **Only the option you wanted, and no `defaults`.** That's fine. `nofail,noatime` means the same as `defaults,nofail,noatime`.
