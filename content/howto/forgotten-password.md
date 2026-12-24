---
title: How do I get in when I've forgotten the password?
description: "Set a new Linux password without the old one: with another user, a key, WSL, GRUB's recovery mode, init=/bin/bash, or a hosting company's rescue system."
category: Programs and the machine
keywords: [forgot password linux, reset root password, forgot sudo password, reset password ubuntu, grub recovery mode, "init=/bin/bash", rd.break, wsl forgot password, locked out of server, single user mode, "Authentication token manipulation error", lost password]
related: [commands/passwd, commands/chroot, guides/how-linux-starts, commands/sudo, howto/list-all-users, errors/permission-denied-publickey]
exercises: []
---

Nobody can look up the old password. Linux keeps only a scrambled form of it. But root can set a new one without knowing the old, so what
you need is a way to become root:

| You still have | Type this |
|---|---|
| another user on this machine who may use `sudo` | `sudo passwd ada` |
| an SSH key for root | `ssh -t root@web01 passwd ada` |
| Linux inside Windows (WSL) | `wsl -u root` in PowerShell, then `passwd ada` |
| a screen and a keyboard at the machine | [stop the start, and get in there](#at-the-machine-itself) |
| a rented server, and nothing else | [use the console or the rescue system](#a-rented-server) |

Write your user name in place of `ada`. If you've forgotten that too, `ls /home` shows the names once you're root. With several systems in
WSL, say which one: `wsl -d Ubuntu -u root`.

You type the new password twice, and nothing appears while you type. (This practice machine can't show what follows. We tried it on Ubuntu
servers, 24.04 and 26.04.)

## At the machine itself

Restart it, and open the menu of GRUB, the program that starts Linux: press Esc when the maker's logo appears, or hold Shift on an old
machine with a BIOS. [How Linux starts](/guides/how-linux-starts/#it-hangs-how-far-did-it-get) says more about it.

### Ubuntu: recovery mode

1. Choose `Advanced options for Ubuntu`, then the first line with `(recovery mode)`.
2. Wait for the menu, and choose `root   Drop to root shell prompt`.
3. If it says `Press Enter for maintenance` (24.04) or `Press Enter for system maintenance` (26.04), press Enter. If it asks for the root
   password instead, and you don't know that one either, take the way in the next section.
4. Allow writing, set the password, and restart:

```sh
mount -o remount,rw /
passwd ada
reboot
```

```
New password:
Retype new password:
passwd: password updated successfully
```

Debian's recovery mode asks for the password of root. If root has none, it only says that the account is locked. Then the next way helps.

### Debian, Ubuntu and others: init=/bin/bash

Here the kernel starts a shell instead of the system. Nobody asks for a password, because nothing that could ask is running yet.

1. Select the first line of GRUB's menu, but don't press Enter. Press `e`.
2. Go down to the line that begins with `linux`. Press the End key, or Ctrl+E.
3. Add this at the end of the line, with a space in front. If you see `quiet splash` there, delete these two words:

```
rw init=/bin/bash
```

4. Press Ctrl+X or F10. The change counts for this one start only.
5. After some lines you see `root@(none):/#`, or `root@localhost:/#` in Ubuntu 26.04. If other lines cover it, press Enter. Type:

```sh
passwd ada
sync
reboot -f
```

`rw` means that the disk may be written to. `sync` writes everything to the disk, because `reboot -f` stops the machine at once. A plain
`reboot` doesn't work here: `System has not been booted with systemd`.

**GRUB only knows the American keyboard**, and this shell often does too. If yours is another one, `=` and `/` are on other keys, and so
are some letters. Take a new password of letters that are in the same place on both, and change it once you're in.

### Fedora and Red Hat: rd.break

This is from Red Hat's documentation; we haven't tried it. Go to the same line in GRUB, add `rd.break` at the end, and press Ctrl+X. Then
type:

```sh
mount -o remount,rw /sysroot
chroot /sysroot
passwd ada
touch /.autorelabel
exit
exit
```

The file `.autorelabel` is important. It makes [SELinux](/guides/selinux/) mark all files anew at the next start, which can take a long
time. Without it, SELinux may refuse the changed password file, and then nobody can log in.

On some versions, the start stops after Ctrl+X and asks for the password of root. Then use `rw init=/bin/bash` as above, and type
`touch /.autorelabel` before `sync`.

## A rented server

- **Look at the control panel first.** Many providers can set a new password for root there, or add an SSH key.
- **The console** in the control panel shows the screen of the server. Everything above works there too, if you're quick enough for GRUB's
  menu.
- **The rescue system** starts the server from another, small Linux. Your disk isn't in use then, and you can work on it. Find it, mount
  it, and set the password inside:

```sh
lsblk -f
mount /dev/sda1 /mnt
ls /mnt
chroot /mnt passwd ada
umount /mnt
```

Your names are different: take the large partition from the list of `lsblk`. A name such as `ubuntu--vg-ubuntu--lv` belongs behind
`/dev/mapper/`. `ls` has to show `etc`, `home` and `usr`, otherwise it's the wrong one. [`chroot`](/commands/chroot/) runs a command as if
`/mnt` were the whole system. Without it, `passwd` would change the password of the rescue system.

If the server has Fedora or Red Hat, type `touch /mnt/.autorelabel` before `umount`, for the reason above. Then switch the rescue system
off in the control panel, and restart.

## What this means for your data

You've just seen it: **whoever has the machine in their hands gets in**, without any password. A password protects against people at the
keyboard and on the network, not against somebody who carries the machine away.

Only an encrypted disk helps against that. It normally asks for its own passphrase at every start, before anything on this page is
possible. If you've forgotten that one, nobody can help you: without the passphrase or a saved recovery key, the data is lost. Keep a copy
of it somewhere else.

## Usual mistakes

- **`passwd: Authentication token manipulation error`**: the disk can only be read. `mount -o remount,rw /`, then again.
- **`passwd` without a name** changes the password of root, not yours.
- **`Kernel panic - not syncing: Attempted to kill init!`** You typed `exit` in the shell of `init=/bin/bash`. It was the only program.
  Switch the machine off and on. If you had typed `sync` before, the new password is saved.
- **The password was right all along.** Caps Lock, another keyboard layout or a number pad that is switched off look the same. Type the
  password where you'd type the user name: there you can see it. Then delete it again, and don't press Enter.
- **You only get in with a key, and `sudo` asks for a password you don't know.** The key doesn't help with that. You need one of the ways
  above.
- **The desktop asks for the old password after the login.** It wants to open its store of saved passwords, which is still locked with the
  old one. Without the old password, what's in there is lost.
