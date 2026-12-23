---
title: chroot
description: "Runs a command that sees another folder as the root of the system. That's how you repair a Linux that doesn't start, from a rescue system."
category: Disk and system
keywords: [rescue system, repair linux from usb, arch-chroot, repair grub, live usb, change root directory, chroot jail, "failed to run command '/bin/bash'", debootstrap, systemd-nspawn, reset root password]
usage: chroot [OPTION]... FOLDER [COMMAND [ARGUMENT]...]
options:
  - flags: ["--userspec"]
    arg: USER:GROUP
    text: Run the command as this user and group of the new system, instead of root.
related: [guides/how-linux-starts, commands/mount, commands/ldd, howto/forgotten-password, commands/fsck, guides/docker-basics, errors/cannot-execute-binary-file]
exercises: []
setup: |
  allow_sudo
---

## Repair a system that doesn't start

Start the machine from a live USB stick (one with a Linux on it that runs from there, such as Ubuntu's installer), or from the rescue system
in your provider's control panel. There, mount the disk of the broken system, and step into it with `chroot`. Every command then works on
the broken system, with its own programs.

First find its partitions. Your names are different from ours. The large one with `ext4` or `xfs` is usually `/`:

```sh
lsblk -f
sudo mount /dev/vda1 /mnt
ls /mnt                          # etc, home, usr ...? Then it's the right one
grep -v '^#' /mnt/etc/fstab      # is there a line for /boot or /boot/efi? Mount these too
sudo mount /dev/vda16 /mnt/boot
sudo mount /dev/vda15 /mnt/boot/efi
```

A name such as `ubuntu--vg-ubuntu--lv` belongs behind `/dev/mapper/`, not behind `/dev/`. If `lsblk` says `crypto_LUKS`, the disk is
encrypted: open it with `sudo cryptsetup open /dev/vda3 disk`, and look again. The part to mount is then listed below it.

The kernel's own folders aren't on the disk, and many programs need them. `--rbind` shows them in a second place, in the other system:

```sh
for d in dev proc sys run; do sudo mount --rbind --make-rslave "/$d" "/mnt/$d"; done
sudo chroot /mnt /bin/bash
```

Now you're root in the broken system. Take the line that fits the damage:

```sh
passwd ada                # a new password
nano /etc/fstab           # a wrong line that stops the start
update-initramfs -u       # write the small system for the start again
update-grub               # write the menu of the boot loader again
grub-install /dev/vda     # only if the boot loader itself is gone: the disk, not a partition
```

The last three belong to Debian and Ubuntu. On Fedora and Red Hat, a new password needs
[one step more](/howto/forgotten-password/#fedora-and-red-hat-rd-break). `update-grub` should name at least one kernel:

```
Generating grub configuration file ...
Found linux image: /boot/vmlinuz-6.8.0-155-generic
Found initrd image: /boot/initrd.img-6.8.0-155-generic
…
done
```

Then leave, unmount everything in one go, and restart without the USB stick:

```sh
exit
sudo umount -R /mnt
sudo reboot
```

(We tried these steps on an emulated Ubuntu server, with its own disk mounted a second time. The examples further down run here.)

- **`umount: /mnt: target is busy`**: `-R` is missing, or a shell is still inside. Type `exit` once more, or `cd /`.
- **`--make-rslave`** keeps the two sides apart. Without it, `umount -R` also took `/dev/pts` and `/dev/shm` away from the system we
  worked in, and it needed a restart.
- **`sudo arch-chroot /mnt`** mounts these folders by itself, and unmounts them when you leave. It's on the live system of Arch, and in the
  package `arch-install-scripts`, also on Debian and Ubuntu.

## What it does

Here is a small system with nothing but one program. `chroot` needs root's rights:

```run
mkdir -p box/bin
cp /bin/busybox box/bin/
sudo chroot box /bin/busybox ls /
```

```output
chroot: failed to run command …/bin/busybox…: No such file or directory
```

The file is there, so the message sounds wrong. What's missing is a library. Inside, `/lib` is a folder that doesn't exist yet.
[`ldd`](/commands/ldd/) shows what the program needs:

```run
ldd /bin/busybox
```

```output
	/lib/ld-musl-i386.so.1 (…)
	libc.musl-x86.so.1 => /lib/ld-musl-i386.so.1 (…)
```

```run
mkdir box/lib
cp /lib/ld-musl-i386.so.1 box/lib/
sudo chroot box /bin/busybox ls /
```

```output
bin  lib
```

For this program, `box` is the whole world. There's nothing above it:

```run
sudo chroot box /bin/busybox ls -a ..
sudo chroot box /bin/busybox ls /home
```

```output
.    ..   bin  lib
ls: /home: No such file or directory
```

For a whole Debian or Ubuntu in a folder, there's `debootstrap`. This one took a minute and 130 MB:

```sh
sudo debootstrap --variant=minbase noble /srv/noble http://archive.ubuntu.com/ubuntu
sudo chroot /srv/noble /bin/bash
```

## It's no jail

`chroot` only changes the way to the files. Processes, network and users are the same as outside, and whoever is root inside can get out.
So don't lock up a program that you don't trust this way. Use a [container](/guides/docker-basics/), or
`sudo systemd-nspawn -D /srv/noble` from the package `systemd-container`, which separates more and mounts `/proc` by itself.

If you use `chroot` for a service nevertheless, don't run it as root: `sudo chroot --userspec=www-data:www-data /srv/box /bin/server`.

## Usual mistakes

- **`failed to run command '/bin/bash': No such file or directory`.** Is it the right partition? Does `/mnt/bin/bash` exist? If so, a
  library is missing. On a system with an extra partition for `/usr`, mount that too.
- **`failed to run command '/bin/zsh'`**, although you didn't name one: without a command, `chroot` starts the shell from `$SHELL`. Write
  `/bin/bash` behind the folder.
- **`Exec format error`.** The system in the folder is for [another kind of processor](/errors/cannot-execute-binary-file/), for example that
  of a Raspberry Pi.
- **`cannot change root directory to 'box': Operation not permitted`**: `sudo` is missing.
- **`Temporary failure resolving 'archive.ubuntu.com'`** inside: `/etc/resolv.conf` often points to a file in `/run`. Mount `/run` too.
- **`systemctl restart` does nothing.** The systemd of the broken system isn't running. `systemctl enable` and `disable` work, because they
  only change files.
- **`rm -rf` on the folder while `/dev` or `/home` is still mounted in it** deletes the real files. Look first: `findmnt -R /mnt`.
