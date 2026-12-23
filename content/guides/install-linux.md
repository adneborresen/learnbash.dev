---
title: Install Linux
description: "Get a Linux of your own: in Windows, in a virtual machine, from a USB stick, next to Windows, on a Raspberry Pi or a rented server, step by step."
category: Start here
keywords: [install ubuntu, dual boot windows linux, linux usb stick, bootable usb, virtualbox ubuntu, linux on old laptop, raspberry pi ssh, raspberry pi, verify ubuntu iso sha256, bitlocker linux, secure boot linux, linux on a mac]
related: [guides/what-is-linux, guides/open-a-terminal, guides/from-windows, commands/dd, commands/sha256sum, guides/first-hour-on-a-server, guides/first-ten-commands, guides/package-managers]
exercises: [look-around, where-things-live]
---

| You want | Take | You need |
|---|---|---|
| To learn commands now | [This site](/playground/): press Run on any page | A browser |
| Linux commands for your files on Windows | [WSL](/guides/open-a-terminal/#windows) | Windows 10 or 11, ten minutes |
| A whole Linux with a desktop, without touching your system | [A virtual machine](#in-a-virtual-machine) | 16 GB of memory, 40 GB of free disk |
| To see whether Linux likes your computer | [A USB stick, without installing](#try-it-from-the-stick) | A stick with 8 GB or more |
| An old computer to work again | [Install it alone](#install-it) | The stick. Everything on the computer is deleted |
| Both, chosen at every start | [Next to Windows](#next-to-windows) | The stick, a backup, 50 GB of free disk |
| A small computer that's always on | [A Raspberry Pi](#on-a-raspberry-pi) | The Pi, its power supply, a memory card with 32 GB |
| A server on the internet | [Rent a small one](#a-rented-server) | A few euros a month |

(We checked the image and wrote it with `dd` on Ubuntu, there onto a virtual stick. The steps in the installer, on Windows, on a Mac and on
the Raspberry Pi follow the instructions of Ubuntu and Raspberry Pi, as of December 2026.)

## Which Linux?

**Ubuntu 26.04 LTS.** Most instructions on the web are written for Ubuntu, and this version gets updates until April 2031. Versions
without the letters LTS get them for nine months only.

The desktop wants 6 GB of memory and 25 GB of disk. With less memory, take Xubuntu or Lubuntu: the same Ubuntu with a smaller desktop.
[What is Linux?](/guides/what-is-linux/#four-names-youll-hear) compares it with others.

## Download and check the image

The image is one large file that contains the whole installation. Get it from ubuntu.com, not from another site. There are two kinds:

| Your processor | Name of the file |
|---|---|
| Intel or AMD, nearly all PCs | `ubuntu-26.04.1-desktop-amd64.iso` (6 GB) |
| ARM, such as the M chips in Macs (for a virtual machine) | `ubuntu-26.04.1-desktop-arm64.iso` |

The last number grows with each new edition of the image.

A damaged download leads to strange errors in the middle of the installation. So check it. The list of checksums is next to the images on
releases.ubuntu.com/26.04 and is called `SHA256SUMS`. Put it in the same folder as the image:

```
$ cd ~/Downloads
$ curl -sO https://releases.ubuntu.com/26.04/SHA256SUMS
$ sha256sum -c --ignore-missing SHA256SUMS
ubuntu-26.04.1-desktop-amd64.iso: OK
```

`--ignore-missing` leaves out the images in the list that you don't have. If it says `FAILED`, download the image again.
(The images for ARM have their own list, on cdimage.ubuntu.com.)

In PowerShell on Windows, `Get-FileHash ubuntu-26.04.1-desktop-amd64.iso` prints the checksum, on a Mac
`shasum -a 256 ubuntu-26.04.1-desktop-amd64.iso` does, both in the folder with the image. Compare it with the line in the list. Capital
letters don't matter.

## In a virtual machine

A virtual machine is a computer inside a window. Its disk is only a large file on yours, and whatever you break stays in it.

1. **Install the program.** VirtualBox on Windows and Linux, UTM on a Mac.
2. **Create a new machine**, and give it the image as its installation disc. If it offers to install the system by itself
   ("unattended"), switch that off, and go through the questions yourself.
3. **Memory: 6 GB**, but never more than half of what the computer has. **Processors: 2** or more. **Disk: 40 GB.** The file starts small
   and grows.
4. **Start it.** Choose `Try or Install Ubuntu`, then follow [the steps below](#install-it). "Erase disk" means only the disk of the
   virtual machine here.
5. When it restarts and the installation begins again, take the image out of the machine's settings.
6. **Take a snapshot** when all is ready. It saves the state of the machine, and you can go back to it after every experiment.

If the machine doesn't start and the message speaks of virtualisation, VT-x or AMD-V, that's switched off in the settings of your computer's
firmware (BIOS or UEFI).

## Write the USB stick

**Everything on the stick is deleted.** Copying the image onto it like a file doesn't work. It takes a program:

| On | Use |
|---|---|
| Windows | Rufus: choose the stick, choose the image, start. When it asks, take the recommended "ISO image mode" |
| Mac | balenaEtcher: the image, the stick, "Flash" |
| Ubuntu | The app Disks: choose the stick, then "Restore disk image" in its menu |

On any Linux, [`dd`](/commands/dd/) does it in the terminal. **It overwrites whatever disk you name, without asking. With the wrong
letter, that's your own disk.** So look first. Plug the stick in, and find it by its size:

```
$ lsblk
NAME    MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
…
sdd       8:48   1  7.5G  0 disk
└─sdd1    8:49   1  7.5G  0 part /media/ada/STICK
vda     253:0    0   10G  0 disk
├─vda1  253:1    0    9G  0 part /
…
```

The stick is `sdd`: about 8 GB, and the 1 under `RM` means that it can be removed. The disk with the `/` is the one your system runs
from. On many laptops it's called `nvme0n1`. **On your computer, the stick can have another letter. Put yours in place of `sdd`** in both
commands. Unmount what is mounted from the stick, here `sdd1`. Then write to the whole stick, so to its name without a number at the end:

```
$ cd ~/Downloads
$ sudo umount /dev/sdd1
$ sudo dd if=ubuntu-26.04.1-desktop-amd64.iso of=/dev/sdd bs=4M status=progress conv=fsync
6482409472 bytes (6.5 GB, 6.0 GiB) copied, 288.296 s, 22.5 MB/s
1545+1 records in
1545+1 records out
6482409472 bytes (6.5 GB, 6.0 GiB) copied, 295.755 s, 21.9 MB/s
```

Pull the stick out only when the prompt is back. If a program then offers to format or to repair the stick, say no.

## Try it from the stick

Restart the computer with the stick in it. If the old system starts, restart again and press the key for the start menu: often F12, also
Esc, F2 or F10. On a Mac with an Intel processor, hold the Option key. (The last of these Macs, with the T2 chip, don't start from a stick
until you allow it: in macOS Recovery, under "Startup Security Utility".) Then:

1. Choose `Try or Install Ubuntu`. If the screen stays black, restart and take `Ubuntu (safe graphics)`.
2. Choose your language and keyboard, and then **Try Ubuntu**.
3. Test what you need: Wi-Fi, sound, camera, the touchpad, the brightness keys, sleep and waking up.

It's slower than an installed system, and it forgets everything when you switch it off. Nothing on your disk has changed. Macs with an M
chip can't start from this stick. Use a virtual machine there.

## Install it

**Copy your files to another disk first**, even if you want to keep them where they are. Then start from the stick as above, and choose
**Install Ubuntu**:

1. **Type of installation:** interactive. **Applications:** the default selection is enough.
2. **Additional software:** tick both, the drivers and the formats for sound and video.
3. **The disk.** Read the table below first. This is the step that can't be undone.
4. **Encryption**, for a laptop that travels: with a passphrase. You type it at every start. If you forget it, your files are lost.
5. **Your name and password.** This user may use [`sudo`](/commands/sudo/).
6. **The summary.** Read it. Only the button "Install" starts the writing. At the end, take the stick out when it says so.

| Choice for the disk | What happens |
|---|---|
| Erase disk and install Ubuntu | **The whole disk is deleted**, with Windows and all files. With several disks, look twice which one is chosen |
| Another choice that begins with "Erase" | The system that it names is deleted, with all its files |
| Install Ubuntu alongside … | The other system stays. See [next to Windows](#next-to-windows) |
| Manual installation | For people who know which partitions they want |

**Secure Boot** lets only signed programs start the computer. Ubuntu is signed, so leave it switched on. Some additional drivers need a key
of their own. When you install one, you're asked for a new password, and at the next start a blue screen speaks of "MOK management". That
isn't an error. Press a key within ten seconds, choose **Enroll MOK**, continue, and type that password.

## Next to Windows

Do these in Windows, in this order:

1. **Copy your files** to a disk that you then unplug.
2. **Find the recovery key of BitLocker** and write it on paper. BitLocker encrypts the Windows disk, on many new laptops without having asked
   you. After a change to the start of the computer, Windows can demand this key, and without it your files are gone. If you use a Microsoft
   account, you find it at aka.ms/myrecoverykey.
3. **Make room.** Open Disk Management, right-click the drive `C:` and choose "Shrink Volume". 50 GB is a good start. Leave the new space
   empty. If Windows offers less than is free, there are files in the way that it can't move.
4. **Restart** (not "Shut down", which on many computers only half closes the disk), and start from the stick.

In the installer, choose **Install Ubuntu alongside …**. Ubuntu goes into the empty space. BitLocker can stay on, but the installer warns
that Windows may ask for the recovery key at its next start.

**If this choice is grey or missing, stop. Don't take "Erase disk" instead.** The installer says what is in the way:

- **BitLocker**, and there isn't enough empty space. Make more room. If Windows doesn't let you, switch the encryption off: under privacy
  and security in the settings of Windows 11 ("Device encryption"), or in the control panel (BitLocker). Wait until Windows has
  decrypted the disk. Some versions of Windows don't let you switch it on again.
- **Intel RST**, a special mode for disks. The installer shows the address of the instructions for changing it.

From then on, a menu at every start asks which system you want. If Windows shows the wrong time afterwards: Linux keeps the computer's
clock in universal time, Windows in local time. `sudo timedatectl set-local-rtc 1` in Linux makes both agree. `timedatectl` then warns
that the change to summer time can cause trouble, and `set-local-rtc 0` takes it back.

## On a Raspberry Pi

You need no monitor and no keyboard for it, only another computer in the same network.

1. Install **Raspberry Pi Imager** from raspberrypi.com, and put the memory card into your computer.
2. Choose your model, then **Raspberry Pi OS** (the first in the list, a Debian), or its **Lite** version without a desktop. Then choose the
   card. **Everything on it is deleted.** Leave "Exclude system drives" ticked, so that your own disk isn't in the list.
3. Under **Customisation**, set a hostname such as `pi`, a user name and a password, and your Wi-Fi if you don't use a cable. Under
   **Remote access, switch SSH on**, with a password. Don't skip this step: there's no user from the factory, and SSH is off.
4. Write, put the card into the Pi, connect the power. The first start takes a few minutes.

Then log in from your computer's terminal, with the user name and the hostname you chose:

```sh
ssh ada@pi.local
```

The question about the fingerprint comes only the first time: answer `yes`. If `pi.local` isn't found, look in your router's list of
devices for the address of the Pi, and use that: `ssh ada@192.168.1.42`.

Switch it off with [`sudo poweroff`](/commands/shutdown/) before you pull the plug. Otherwise files on the card can be damaged.

## A rented server

Providers call it a VPS, a cloud server or an instance. Choose a small one with 2 GB of memory, and as its image Ubuntu 26.04 LTS. If the
form takes an SSH key, [give it yours](/guides/ssh-keys/): you then log in without a password. Some minutes later you get its address, and the
name to log in with, often `root` or `ubuntu`:

```sh
ssh root@203.0.113.10
```

The server is on the internet from the first minute, and automatic programs soon try passwords on it. So go on with
[your first hour on a server](/guides/first-hour-on-a-server/). At most providers it costs money until you delete it, also while it's
switched off.

## The first ten minutes

On your own computer, open a terminal (Ctrl+Alt+T in Ubuntu):

```sh
sudo apt update && sudo apt upgrade     # all updates since the image was made
sudo reboot                             # so that a new kernel is used too
```

Add a user for everybody who shares the computer: `sudo adduser mia`. Next: [the first ten commands](/guides/first-ten-commands/), and
[how to install programs](/guides/package-managers/).

## When it doesn't work

| What you see | What to do |
|---|---|
| The computer ignores the stick | Try another key for the start menu and another USB port. Then write the stick again |
| `no properly formatted checksum lines found` | You gave the image to `-c`, not the list. Write `sha256sum -c --ignore-missing SHA256SUMS` |
| `sha256sum: SHA256SUMS: no file was verified` | The image isn't in this folder, or its name was changed |
| Black screen after the menu | Take `Ubuntu (safe graphics)`, and tick the additional drivers during the installation |
| The computer starts Windows as before | Look in the firmware settings (BIOS or UEFI) for the order of starting, and put `ubuntu` first |
| No Wi-Fi | Use a cable, or your phone with USB sharing, for the updates. Often the driver comes with them |
| `ssh: Could not resolve hostname pi.local` | Is the Pi on, and in the same network? Not in a guest Wi-Fi? Try [its address](#on-a-raspberry-pi) |
