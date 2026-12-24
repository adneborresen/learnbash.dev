---
title: Encrypt a disk or a USB stick
description: "Encrypt a disk, a partition or a USB stick on Linux with LUKS and cryptsetup, open it at every start, change the passphrase, and save the header."
category: Work on servers
keywords: [luks, cryptsetup, encrypt usb stick linux, encrypt hard drive linux, crypttab, luksFormat, luksOpen, "unknown filesystem type 'crypto_LUKS'", "No key available with this passphrase", full disk encryption, luksHeaderBackup, encrypted container]
related: [guides/add-a-disk, guides/fstab, howto/protect-a-file-with-a-password, howto/make-a-password, guides/backups, commands/lsblk, commands/shred, guides/install-linux]
exercises: []
---

Whoever finds your USB stick, steals your laptop or gets your old disk can read all files on it. The password for logging in doesn't help:
they connect the disk to another computer. If the disk is encrypted, they see only meaningless data.

| It protects | It doesn't protect |
|---|---|
| A disk that's lost, stolen, sold, or sent in for repair | A running computer. While the disk is open, everybody who may read the files can read them, and so can a virus |
| All files on it, also deleted ones | Copies in other places: the cloud, a mail, a backup without encryption |

Linux has **LUKS** for this, with the command `cryptsetup`. We ran the examples on Ubuntu servers, 24.04 and 26.04, with empty test disks
of 1 GB. What the page says about programs with windows and about VeraCrypt is from documentation. Do you want something else?

- **One file or folder:** [protect a file with a password](/howto/protect-a-file-with-a-password/).
- **The disk with your system:** choose the encryption [when you install Linux](/guides/install-linux/#install-it). Adding it to a system
  that's already there is difficult and risky.
- **A stick for Windows or Mac too:** they can't open LUKS. Take VeraCrypt, a program that exists for all three.

## Encrypt it

**This deletes everything on the disk or the stick.** Copy the files somewhere else first. Then find its name:

```sh
lsblk -o NAME,SIZE,MODEL,FSTYPE,MOUNTPOINTS
```

In this example, it's the partition `/dev/sda1`. **On your computer, `sda` may be the disk with your system.** A new disk needs [a
partition](/guides/add-a-disk/#2-create-a-partition) first. If something from the stick is mounted, unmount it with `sudo umount /dev/sda1`.
If `cryptsetup` is missing, install the package of that name.

```sh
sudo cryptsetup luksFormat /dev/sda1
```

```
WARNING!
========
This will overwrite data on /dev/sda1 irrevocably.

Are you sure? (Type 'yes' in capital letters): YES
Enter passphrase for /dev/sda1:
Verify passphrase:
```

A passphrase is a long password. Four or more random words are good, see [how to make one](/howto/make-a-password/). You don't see what you
type. **If you lose it, the files are lost.** Nobody can reset it. So put it into a password manager now.

Open the partition, and give it a name, here `backup`:

```sh
sudo cryptsetup open /dev/sda1 backup
```

The opened disk appears as `/dev/mapper/backup`. **Were there secret files on it before?** `luksFormat` has written only the first few
megabytes, and the rest is still there, unencrypted. So fill the opened disk with zeros now, before you go on. With a large disk, that takes
hours, and it ends with `No space left on device`, which is right here:
`sudo dd if=/dev/zero of=/dev/mapper/backup bs=1M status=progress`

Create a file system in `/dev/mapper/backup`, **not** in `/dev/sda1`, and mount it:

```sh
sudo mkfs.ext4 -L backup /dev/mapper/backup
sudo mkdir -p /mnt/backup
sudo mount /dev/mapper/backup /mnt/backup
sudo chown ada:ada /mnt/backup
lsblk /dev/sda
```

```
NAME       MAJ:MIN RM  SIZE RO TYPE  MOUNTPOINTS
sda          8:0    0    1G  0 disk
└─sda1       8:1    0 1022M  0 part
  └─backup 252:0    0 1006M  0 crypt /mnt/backup
```

`chown` gives the new file system to you. Put your own name in place of `ada`. What you write into `/mnt/backup` is now encrypted on its way
to the disk.

## Every time you use it

```sh
sudo cryptsetup open /dev/sda1 backup
sudo mount /dev/mapper/backup /mnt/backup
```

And when you're done:

```sh
sudo umount /mnt/backup
sudo cryptsetup close backup
```

It's locked again only after `close`. Then you can take the stick out.

**On a desktop, you need none of this.** Plug the stick in, and a window asks for the passphrase. The program Disks can also encrypt a
stick: choose the partition, then "Format Partition" in the menu, and tick "Password protect volume (LUKS)".

## Open it at every start

Two files work together: `/etc/crypttab` says what to open, [`/etc/fstab`](/guides/fstab/) what to mount afterwards. In the first one, use
the UUID, because names such as `sda1` can change. `sudo blkid /dev/sda1` shows it. Take the one after `UUID=`, not after `PARTUUID=`.

### With a key file

Nobody has to type anything here. A file that only root can read takes the place of the passphrase:

```sh
sudo install -d -m 700 /etc/cryptsetup-keys.d
sudo dd if=/dev/urandom of=/etc/cryptsetup-keys.d/backup.key bs=64 count=1
sudo chmod 400 /etc/cryptsetup-keys.d/backup.key
sudo cryptsetup luksAddKey /dev/sda1 /etc/cryptsetup-keys.d/backup.key
```

The last command asks for your passphrase, which goes on working. Then add a line to `/etc/crypttab`:

```
backup  UUID=2f34a63c-32a8-4b05-a0af-5fc5ae931691  /etc/cryptsetup-keys.d/backup.key  luks,nofail
```

And one to `/etc/fstab`:

```
/dev/mapper/backup  /mnt/backup  ext4  defaults,nofail  0  2
```

Test both before you restart. Close the disk first: while it's open, this works even with a mistake in the file.

```sh
sudo umount /mnt/backup
sudo cryptsetup close backup
sudo systemctl daemon-reload
sudo systemctl start systemd-cryptsetup@backup
sudo mount -a
findmnt /mnt/backup
```

The last command shows a line with `/dev/mapper/backup` if all went well. If the system asks for the passphrase, it didn't find the key
file: compare its name.

**The key lies on the disk with the system.** So this protects a data disk that's sold or sent in on its own. If somebody takes the whole
computer, it protects nothing, unless the disk with the system is encrypted too.

### With a passphrase

With `none` in place of the key file, the system asks for the passphrase at every start. **On a server that you reach only over the network,
this locks you out:** it stops in the middle of the start, and SSH doesn't answer until somebody types the passphrase at the screen.

```
private  UUID=5c4613cd-d893-4461-86ad-250bc65a35c4  none  luks
```

Did you make a key file for this disk before? Then delete it. systemd finds `/etc/cryptsetup-keys.d/private.key` by itself, and doesn't ask.

On a server, write `luks,noauto` at the end, and `noauto` in `/etc/fstab` as well. It then starts without this disk, and you open it
yourself after each restart:

```sh
sudo systemctl start systemd-cryptsetup@private
sudo mount /srv/private
```

Close it with `sudo systemctl stop systemd-cryptsetup@private`. After `cryptsetup close`, systemd believes that it's still open, and the
next `start` does nothing.

## Change the passphrase, or add another

A disk can have several passphrases and key files, up to 32. Each of them opens it.

| Command | What it does |
|---|---|
| `sudo cryptsetup luksChangeKey /dev/sda1` | Replaces a passphrase by a new one |
| `sudo cryptsetup luksAddKey /dev/sda1` | Adds one, for example for a colleague. It asks for an existing one first |
| `sudo cryptsetup luksRemoveKey /dev/sda1` | Asks for a passphrase, and deletes that one |
| `sudo cryptsetup luksDump /dev/sda1` | Shows under `Keyslots:` how many there are. It can't show the passphrases |
| `sudo cryptsetup open --test-passphrase /dev/sda1` | Tries a passphrase, and opens nothing. No message means that it's right |

If you remove the last one, nobody gets in any more. `cryptsetup` warns you:
`This is the last keyslot. Device will become unusable after purging this key.`

## Save the header

The first 16 MB of the disk are the *header*. It holds the real key, locked with your passphrases. If this small part is damaged or
overwritten, **all files are lost, even if you know the passphrase.** So save it:

```sh
sudo cryptsetup luksHeaderBackup /dev/sda1 --header-backup-file sda1-header.img
```

Only root can read the file. Keep it somewhere else, not on the same disk. We ran `luksFormat` a second time on a disk with files, and the
old passphrase only got `No key available with this passphrase.` This brought the files back:

```sh
sudo cryptsetup luksHeaderRestore /dev/sda1 --header-backup-file sda1-header.img
```

The saved header knows only the passphrases of that day. Whoever has the file and an old passphrase can open the disk, even if you've
removed that passphrase since. So after each change, save the header again and delete the old file.

It isn't a backup of your files. You need [a backup](/guides/backups/) as well, and it should be encrypted too.

## An encrypted container in a file

If you don't want to give a whole disk away, a large file can take its place. You can copy it to any disk:

```sh
truncate -s 200M vault.img
sudo cryptsetup luksFormat vault.img
sudo cryptsetup open vault.img vault
sudo mkfs.ext4 /dev/mapper/vault
sudo mkdir -p /mnt/vault
sudo mount /dev/mapper/vault /mnt/vault
sudo chown ada:ada /mnt/vault
```

It's opened and closed like a disk. `ls` shows the full size at once, but the file takes up only as much space as you've filled.

## When it doesn't work

| Message | What it means |
|---|---|
| `No key available with this passphrase.` | A typing error. Look at Caps Lock and the keyboard layout |
| `Operation aborted.` | You typed `yes`. It has to be `YES` |
| `unknown filesystem type 'crypto_LUKS'` | It's still locked. `cryptsetup open` first, then mount `/dev/mapper/backup` |
| `Device backup is still in use.` | Unmount it before `close`. If that says [`target is busy`](/errors/device-or-resource-busy/), a program is using it |
| `Device /dev/sdb is not a valid LUKS device.` | The wrong name, often the disk instead of the partition: `/dev/sdb1`. Or the header is damaged |
| `/dev/sda1 contains a crypto_LUKS file system` | From `mkfs`: you're about to delete the encryption with all files. Answer `n` |

**The passphrase is forgotten.** Is the disk still open? Then copy the files now, before you restart. If it's closed, and there's no second
passphrase, no key file and no other copy, the files are gone. Nobody has a second way in.
