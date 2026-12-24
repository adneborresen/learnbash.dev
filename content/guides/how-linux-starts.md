---
title: "How Linux starts: from the power button to the login"
description: "The boot process of Linux step by step: firmware, boot loader, kernel, systemd and its services. Where to look when it hangs, and how to leave emergency mode."
category: Work on servers
keywords: [linux boot process, grub, initramfs, pid 1, init system, emergency mode, server does not boot, slow boot, kernel panic, "a start job is running", uefi, stuck at boot]
related: [commands/systemctl, commands/journalctl, guides/run-a-script-as-a-service, guides/add-a-disk, howto/run-at-startup, howto/forgotten-password, commands/chroot]
exercises: [what-is-running, keep-it-running]
setup: |
  allow_sudo
---

Between the power button and the login, five steps follow each other, and each one knows only the next. If a machine
doesn't start, the first question is how far it got.

| Step | What it does | What you see |
|---|---|---|
| 1. Firmware (UEFI, on old machines BIOS) | Checks the hardware and looks for a disk to start from | The maker's logo |
| 2. Boot loader, usually GRUB | Loads the kernel into memory | Often a menu, for a few seconds |
| 3. Kernel | Finds the hardware, opens the main disk, starts one program | Lines with numbers in brackets, or nothing |
| 4. Init, usually systemd | Mounts the other disks and starts the services | Lines with `[  OK  ]`, or a picture |
| 5. Login | Waits for you, on the screen or over SSH | `login:`, or a window |

## The kernel

The boot loader finds the kernel in the folder `/boot`, together with a small archive, the *initramfs*. In it are the drivers
that the kernel needs to read the real disk. The boot loader also passes on a line of settings, which you can read
afterwards:

```run
cat /proc/cmdline
```

```output
console=ttyS0 quiet …
```

`quiet` is why you see so little. The messages are kept all the same, and `dmesg` shows them. Near the end, the kernel hands
over:

```run
sudo dmesg | grep 'init process'
```

```output
[    …] Run /init as init process
```

The number is the time in seconds since the kernel began.

## Process 1

That program gets the process number 1, and it never ends while the machine runs. It starts everything else, directly or
through its children:

```run
ps -p 1
pstree
```

```output
  PID TTY          TIME CMD
    1 ?        … init
init-+-agent
     `-login---bash---pstree
```

On Ubuntu, Debian, Fedora and most others, you'd see `systemd` there. This small machine has a simpler one, from BusyBox. Its
whole plan is a file of a few lines:

```run
grep ttyS0 /etc/inittab
```

```output
ttyS0::respawn:/usr/local/lib/learnbash/learner-shell
```

`respawn` means: start this, and when it ends, start it again. So if you type `exit` here, you get a new prompt. On a real server
with Alpine, a second program helps this one: OpenRC starts the services.

## Services and targets

systemd reads a file for each service, starts as many as it can at the same time, and waits only where one needs another. A
*target* is a name for a state in which certain things are running:

| Target | Means |
|---|---|
| `multi-user.target` | Everything a server needs: network, services, logins |
| `graphical.target` | The same, and the desktop |
| `rescue.target` | Only the basics, for one administrator |
| `emergency.target` | Even less: a shell for root, and hardly anything else |

```sh
systemctl get-default            # which one this machine goes to
sudo systemctl enable nginx      # start nginx on the way there, at every boot
```

An Ubuntu server answers `graphical.target` to the first, even without a desktop. That's harmless: the target includes
`multi-user.target`, and there's nothing else to start.

`enable` hooks a service up to a target, mostly to `multi-user.target`. It's the line `WantedBy` in [the service's
file](/guides/run-a-script-as-a-service/).

## What happened at the last start?

`uptime -s` says when it was:

```run
uptime -s
```

```output
20…
```

These are for systems with systemd, so they don't run here:

| Command | Shows |
|---|---|
| `systemctl --failed` | Services that didn't start |
| `sudo journalctl -b -p err` | Errors since this start |
| `sudo journalctl -b -1 -e` | The last lines before it, for example before a crash |
| `last reboot`, or `sudo journalctl --list-boots` | When it was restarted before |
| `systemd-analyze` | How long the start took |
| `systemd-analyze blame` | How long each service took, the slowest first |

```sh
systemd-analyze
systemd-analyze blame
```

```
Startup finished in 18.520s (kernel) + 1min 23.590s (userspace) = 1min 42.110s
graphical.target reached after 1min 22.384s in userspace.
30.832s dev-vda1.device
20.612s apparmor.service
16.671s pollinate.service
```

This comes from an Ubuntu server in an emulator, so it's slow. On an ordinary one, all of it takes 10 to 30 seconds.

The slowest service isn't always to blame. If nothing waits for it, it delays nobody. `systemd-analyze
critical-chain` shows only the ones that others had to wait for: here `apparmor`, but not `pollinate`.

## It hangs: how far did it get?

If you only see a logo, press Esc: behind it are the messages. With a rented server, open the console in your provider's web
page. SSH can't help before step 5.

| The last thing you see | Look at |
|---|---|
| `No bootable device`, or only the logo | Firmware: is the disk recognised? Is an old USB stick still plugged in? |
| `grub>` or `grub rescue>` | Boot loader: its files are gone, often after a partition was deleted. Repair it from a live USB stick, with [`chroot`](/commands/chroot/) |
| `Kernel panic … Unable to mount root fs` | Kernel, often after an update. Choose an older one in GRUB's menu, under "Advanced options" |
| `(initramfs)`, `dracut:/#`, or on Ubuntu 26.04 `Press Enter for system maintenance` | The main disk is missing or damaged. The lines above it name the disk [to check with `fsck`](/commands/fsck/#the-start-has-stopped), or say `ALERT! … does not exist` |
| `A start job is running for …`, or `Job … running (45s / 1min 30s)` | systemd waits for a disk or the network. Mostly it goes on when the time is up |
| `You are in emergency mode` | A disk from `/etc/fstab` couldn't be mounted, see below |
| The login works, but the website doesn't | `systemctl --failed`, then the log of that service |

GRUB's menu is hidden on many machines. Right after the logo appears, press Esc, or hold Shift on an old machine with a BIOS. If that
leads to `grub>` instead, you've pressed Esc once too often: restart and try again.

A cloud server often leaves no time for a key at all. If you want the menu there, set it up while the machine still starts. On Ubuntu
and Debian, write these two lines into `/etc/default/grub.d/99-menu.cfg`, and run `sudo update-grub`:

```
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=5
```

## Emergency mode

```
You are in emergency mode. After logging in, type "journalctl -xb" to view
system logs, "systemctl reboot" to reboot, or "exit"
to continue bootup.
Give root password for maintenance
(or press Control-D to continue):
```

The most common reason is a line in `/etc/fstab` with a mistake in it, or for a disk that's no longer there. Without the word
`nofail` in that line, systemd waits 90 seconds for the disk, and then refuses to go on.

Try SSH first. On Ubuntu 24.04, the start often goes on behind this message, up to the normal login, and only the disk is missing.
Then log in as usual, and correct the file with `sudo`. Otherwise there's no SSH in this state, and you need the screen or the
provider's console:

1. Log in with the password of root. (Newer versions ask `Enter root password for system maintenance`.) If root has none, Ubuntu
   says `Press Enter for maintenance` instead, and that's all it takes.
2. Find out which disk it is, and correct the line. Put a `#` in front of it, or add `nofail`:

```sh
journalctl -b | grep -E 'Timed out|Failed to mount|Dependency failed'
mount -o remount,rw /        # in case the main disk can only be read
nano /etc/fstab
exit
```

After `exit`, systemd reads the file again and goes on with the start, up to the login. If it asks for the password again, and says
`default.target is not inactive`, everything else is running already: type `systemctl reboot`. If that leads straight back to emergency
mode, or hangs, although the file is right by now, `systemctl reboot -f` helps.

If root has no password, Debian and Fedora say `Cannot open access to console, the root account is locked`. Then start from a
live USB stick, or the rescue system of your provider, mount the disk there, and correct the file on it.

It's easier to avoid. [Test the file before you restart](/guides/add-a-disk/#test-it-before-you-restart).

## In a container, there's no start

A container shares the kernel of the machine it runs on. Steps 1 to 3 are long over, and there's no init either. Process 1 is
your program:

```sh
docker run --rm ubuntu ps -p 1
```

```
    PID TTY          TIME CMD
      1 ?        00:00:00 ps
```

This explains a few things that surprise people:

- **[`System has not been booted with systemd`](/errors/not-booted-with-systemd/).** There's no systemd in a container, even if the
  command `systemctl` is installed. Start the program itself, and let Docker start it again when it fails: `--restart unless-stopped`.
- **The container ends at once.** It lives as long as process 1. A program that goes to the background, as old services do,
  looks finished.
- **`docker stop` takes ten seconds.** The kernel protects process 1: a signal such as `TERM` does nothing, unless the program has
  code of its own for it. [Scripts in containers](/guides/scripts-in-containers-and-ci/#why-it-takes-ten-seconds-to-stop) shows
  what to do.
- **`uptime` and `dmesg`** tell you about the machine underneath.

## Usual mistakes

- **A service that's gone after the restart.** It was started, but never enabled. `systemctl is-enabled nginx` tells you.
- **A script that needs the network or a database at boot**, and comes too early. [Wait for
  it](/howto/wait-until-a-port-answers/), instead of `sleep 60`.
- **Never restarting.** After a change to `/etc/fstab`, the network or the kernel, restart when it suits you, with the console open.
  Otherwise the mistake shows itself months later, at night.
- **Switching off at the plug.** `sudo reboot` and `sudo poweroff` give the services time to finish, mostly up to 90 seconds, and write
  to the disk what's still in memory.
