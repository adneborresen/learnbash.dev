---
title: Share a folder in the network
description: "A folder that several computers use at home or in the office: Samba for Windows, Mac and Linux, NFS between Linux machines, sshfs for yourself."
category: Work on servers
keywords: [samba, smb.conf, nfs, network share, cifs mount, mount windows share linux, smbpasswd, NT_STATUS_LOGON_FAILURE, NT_STATUS_ACCESS_DENIED, "mount.nfs: access denied by server", stale file handle, "Transport endpoint is not connected"]
related: [guides/permissions, guides/fstab, commands/mount, commands/rsync, commands/ufw, commands/setfacl, errors/wrong-fs-type, guides/wireguard]
exercises: [the-team-folder, cannot-write-together]
---

| Who needs the files? | Take |
|---|---|
| Only you, now and then | [`scp`](/commands/scp/) or [`rsync`](/commands/rsync/). They copy over SSH, and there's nothing to set up |
| Only you, as if the folder were on your computer | [sshfs](#only-for-you-sshfs) |
| Several people, with Windows, Mac or Linux | [Samba](#samba-for-windows-mac-and-linux) |
| Several Linux machines that you look after yourself | [NFS](#nfs-between-linux-machines) |

If you aren't sure, take Samba. Every system can use it, and each person has a password. NFS knows no passwords: it trusts the
computers.

**None of these belongs on the internet.** Open the ports only for your own network, as below. From outside, go through a VPN such as
[WireGuard](/guides/wireguard/), or use `scp`.

In the examples, the server is called `nas` and has the address 192.168.1.10. (We ran the commands on an Ubuntu 24.04 server, and those
for Samba also on 26.04. The parts for Windows, Mac, Fedora and Red Hat are from documentation.) If the name `nas` isn't found, use the
address.

## The folder

First, the folder on the server has to belong to the right people. This makes a group, and a folder in which the group may write:

```sh
sudo groupadd office
sudo usermod -aG office ada
sudo mkdir -p /srv/photos
sudo chgrp office /srv/photos
sudo chmod 2770 /srv/photos
```

The `2` makes new files belong to the group too. [Permissions explained](/guides/permissions/#a-folder-for-a-team) says how. On the server
itself, Ada has to log in again before the group counts.

## Samba, for Windows, Mac and Linux

```sh
sudo apt install samba smbclient        # Fedora, Red Hat: sudo dnf install samba samba-client
```

**1. Describe the share.** Open the settings with `sudo nano /etc/samba/smb.conf`, and add this at the end:

```ini
[photos]
   path = /srv/photos
   valid users = @office
   read only = no
   create mask = 0660
   directory mask = 2770
```

The name in brackets is what others will see. `@office` means everybody in the group `office`. On Fedora and Red Hat,
[SELinux](/guides/selinux/) has to know the folder too:

```sh
sudo semanage fcontext -a -t samba_share_t '/srv/photos(/.*)?'
sudo restorecon -Rv /srv/photos
```

**2. Check the file.** `testparm -s` reads it and prints what it understood. A mistyped word shows up at the top:

```
Unknown parameter encountered: "valid user"
Ignoring unknown parameter "valid user"
```

Samba leaves out such a line and goes on. Without `valid users`, only the permissions of the folder keep other users out.

**3. Give each person a password for Samba.** It's separate from the one for logging in. The user has to exist on the server first.
Somebody who only needs the share gets a user who can't log in:

```sh
sudo useradd -M -s /usr/sbin/nologin -G office mia
sudo smbpasswd -a mia
sudo smbpasswd -a ada
```

**4. Load the settings, and open the port** for your own network only:

```sh
sudo systemctl reload smbd              # Fedora, Red Hat: sudo systemctl enable --now smb
sudo ufw allow from 192.168.1.0/24 to any port 445 proto tcp
```

Look with `sudo ufw status`. If it says `inactive`, the rule does nothing, and everybody who reaches the server can try passwords. Then
switch `ufw` on, but [allow SSH first](/commands/ufw/), or you lock yourself out. Fedora and Red Hat have
[`firewall-cmd`](/commands/firewall-cmd/) instead, where the services are called `samba` and `nfs`.

### Connect

**From Windows:** type `\\nas\photos` or `\\192.168.1.10\photos` into the address line of the Explorer. Use the name and the password from
`smbpasswd`. New versions of Windows 11 refuse shares that need no password, so don't make one for "guests".

**From a Mac:** in the Finder, choose "Connect to Server" in the menu "Go", and type `smb://nas/photos`.

**From Linux**, `smbclient` is good for a test. It works like [`sftp`](/commands/sftp/), with `ls`, `get`, `put` and `exit`:

```
$ smbclient //nas/photos -U ada
Password for [WORKGROUP\ada]:
Try "help" to get a list of possible commands.
smb: \> put desk.jpg
putting file desk.jpg as \desk.jpg (0.1 kb/s) (average 0.1 kb/s)
smb: \> ls
  .                                   D        0  Wed Dec 23 17:24:10 2026
  ..                                  D        0  Wed Dec 23 17:24:10 2026
  lamp.jpg                            N        5  Wed Dec 23 17:23:58 2026
  desk.jpg                            A        5  Wed Dec 23 17:24:10 2026

		9065864 blocks of size 1024. 6994168 blocks available
smb: \> exit
```

To have the folder in your own file system, install `cifs-utils` and mount it. The password goes into a file that only root can read:

```sh
sudo install -m 600 /dev/null /etc/nas-credentials
sudo nano /etc/nas-credentials
sudo mkdir -p /mnt/photos
sudo mount -t cifs //nas/photos /mnt/photos -o credentials=/etc/nas-credentials,uid=ada,gid=ada
```

The file has two lines, `username=ada` and `password=…`. `uid` and `gid` say who owns the files on *this* computer. Its other users can
read them too. If they shouldn't, add `,dir_mode=0700` at the end.

To have the folder after every start, add a line to [`/etc/fstab`](/guides/fstab/#lines-to-copy), and test it with `sudo mount -a`:

```
//nas/photos  /mnt/photos  cifs  credentials=/etc/nas-credentials,uid=ada,gid=ada,_netdev,nofail  0  0
```

If `nas` is off when your computer starts, it starts all the same (`nofail`), but the folder is empty. `sudo mount -a` brings the files
back. Don't save anything there before that: it would stay on your own disk.

## NFS, between Linux machines

On the server, install `nfs-kernel-server` (Fedora, Red Hat: `nfs-utils`, then `sudo systemctl enable --now nfs-server`). One line in
`/etc/exports` says which folder, for whom, and how:

```
/srv/photos  192.168.1.0/24(rw,sync,no_subtree_check)
```

**There's no space before the bracket.** With a space, your network may only read, and *everybody* else may write. Load the file, and look
at what is shared now. If a line says `<world>`, everybody can use the folder:

```
$ sudo exportfs -ra
$ sudo exportfs -v
/srv/photos   	192.168.1.0/24(sync,wdelay,hide,no_subtree_check,sec=sys,rw,secure,root_squash,no_all_squash)
$ sudo ufw allow from 192.168.1.0/24 to any port 2049 proto tcp
```

On the other computer, install `nfs-common` (Fedora, Red Hat: `nfs-utils`), and mount it:

```
$ sudo mkdir -p /mnt/photos
$ sudo mount -t nfs nas:/srv/photos /mnt/photos
$ df -h /mnt/photos
Filesystem       Size  Used Avail Use% Mounted on
nas:/srv/photos  8.7G  2.0G  6.7G  23% /mnt/photos
```

The line for its `/etc/fstab`:

```
nas:/srv/photos  /mnt/photos  nfs  _netdev,nofail  0  0
```

`showmount -e nas` lists what a server shares. It needs more ports than the one above, so through the firewall it gets no answer, although
mounting works.

### Whose files are they?

NFS sends numbers, not names, and the server believes them. On the laptop in this example, Ada has the number 1001. On the server, that's
Mia:

```
ada@laptop:~$ touch /mnt/photos/desk.jpg
ada@laptop:~$ ls -l /mnt/photos | grep desk
-rw-rw-r-- 1 ada  office    0 Dec 23 17:09 desk.jpg

ada@nas:~$ ls -l /srv/photos | grep desk
-rw-rw-r-- 1 mia  office    0 Dec 23 17:09 desk.jpg
```

So give each person the same number on all machines. `id ada` shows it, and `sudo useradd -u 1005 mia` sets it for a new user. If that's too
much work, take Samba, where the password decides. And share only with computers where nobody else is root: root can take on any number.

`root` itself is the exception. On the server, the other computer's root counts as `nobody` (this is `root_squash`), so `sudo cp` into the
share says "Permission denied". Copy as yourself. Don't switch it off with `no_root_squash`: then root on any laptop is root in your folder.

## Only for you: sshfs

If you can log in with [SSH](/commands/ssh/), you can mount a folder of the server without changing anything there:

```sh
sudo apt install sshfs                  # Fedora: sudo dnf install fuse-sshfs
mkdir -p ~/photos
sshfs ada@nas:/srv/photos ~/photos
fusermount3 -u ~/photos                 # when you're done
```

It works over the internet too, because it's SSH. Only you see the files there: even `sudo ls ~/photos` says "Permission denied".

## When it doesn't work

| Message | What it means |
|---|---|
| `NT_STATUS_LOGON_FAILURE` | The password for Samba is wrong. Set it again: `sudo smbpasswd ada` |
| `NT_STATUS_ACCESS_DENIED`, "tree connect failed" | Samba doesn't know this user name (`sudo pdbedit -L` lists them), or the user isn't in `valid users` |
| `NT_STATUS_ACCESS_DENIED opening remote file` | You're in, but may not write there. Look at the permissions on the server: `sudo ls -la /srv/photos` |
| `NT_STATUS_BAD_NETWORK_NAME` | There's no share with this name. `smbclient -L nas -U ada` lists them |
| `NT_STATUS_IO_TIMEOUT` | The firewall lets nothing through, or the machine is off |
| `mount error(13): Permission denied` | `mount -t cifs`, and the name or password is wrong, or the user isn't in `valid users` |
| `Transport endpoint is not connected` | The connection of `sshfs` is gone. `fusermount3 -u ~/photos`, then mount it again |
| `mount.nfs: access denied by server …` | Your address isn't in `/etc/exports`, or `sudo exportfs -ra` was forgotten |
| The same, or `reason given by server: No such file or directory` | The path is mistyped, or this folder isn't in `/etc/exports` |
| `Read-only file system` in an NFS folder | There's no `rw` for your network, or a space before the bracket |
| `mount -t nfs` waits for minutes and says nothing | The firewall, or the name of the server is wrong. Try `nc -zv nas 2049` |
| `you might need a /sbin/mount.<type> helper program` | [A package is missing](/errors/wrong-fs-type/#a-helper-program-is-missing): `nfs-common` or `cifs-utils` |
| `Stale file handle` | The folder was deleted or replaced on the server. Leave it with `cd`, unmount it, and mount it again |
| `ls` hangs in an NFS folder | The server is gone, and NFS waits until it's back. `sudo umount -l /mnt/photos` takes the folder away. If that hangs as well, press Ctrl+C: the folder is gone already |

Some mistakes give no message:

- **Colleagues can't change each other's files.** The group lacks its `w`. On the server, `sudo setfacl -R -d -m g::rwX /srv/photos` gives
  it to new files, also over NFS. Files that somebody copies with `cp` keep the limits of the original. See [setfacl](/commands/setfacl/).
- **The share as the only copy.** What somebody deletes there is deleted for all. A share isn't a [backup](/guides/backups/).
