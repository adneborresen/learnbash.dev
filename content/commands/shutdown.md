---
title: shutdown
description: "Switches a machine off or restarts it, now or later, with a warning to everybody who is logged in."
category: Disk and system
keywords: [reboot, restart server, poweroff, turn off computer, halt, restart linux, schedule reboot, cancel shutdown, reboot required, system restart required]
usage: shutdown [OPTION]... [TIME] [MESSAGE]
options:
  - flags: ["-r", "--reboot"]
    text: Restart the machine instead of switching it off.
  - flags: ["-P", "--poweroff"]
    text: Switch the machine off. This is what happens without an option.
  - flags: ["-h"]
    text: Switch the machine off, like -P; many older instructions use it.
  - flags: ["-H", "--halt"]
    text: Stop the system, but leave the power on.
  - flags: ["-c"]
    text: Cancel a planned shutdown or restart.
  - flags: ["--show"]
    text: Show what is planned, and for when.
  - flags: ["-k"]
    text: Only send the warning to everybody, without switching anything off.
  - flags: ["--no-wall"]
    text: Don't tell the people who are logged in.
related: [commands/systemctl, commands/uptime, commands/last, guides/how-linux-starts, guides/first-hour-on-a-server]
exercises: []
setup: |
  echo '*** System restart required ***' > /var/run/reboot-required
  printf '%s\n' linux-image-6.8.0-55-generic linux-base libc6 linux-base > /var/run/reboot-required.pkgs
---

`shutdown` is part of systemd, which this practice machine doesn't have. The output here comes from an Ubuntu server, unless
there's a Run button.

## Restart, or switch off

```sh
sudo reboot
sudo poweroff
```

These two do it at once, without a question. On a server, first run `hostname`, to be sure that you're on the right one. If
it's in a data centre, a machine that you switched off can only be started from the provider's web page.

Your SSH connection ends with `Connection to web01 closed by remote host.` A virtual server is often back within a minute, a
physical one can take ten.

Both end all programs first and give them time to save their data. `shutdown` does the same, and can wait:

| Command | What it does |
|---|---|
| `sudo shutdown -r now` | restart at once, like `reboot` |
| `sudo shutdown now` | switch off at once, like `poweroff` |
| `sudo shutdown -r +10` | restart in 10 minutes |
| `sudo shutdown -r 23:30` | restart at half past eleven |
| `sudo shutdown -c` | cancel what's planned |

Without a time, `shutdown` waits for one minute.

## Restart later, with a warning

The text after the time is sent to everybody who is logged in:

```sh
sudo shutdown -r +15 "Restart for updates, back in 5 minutes."
```

```
Reboot scheduled for Wed 2026-12-23 10:41:55 UTC, use 'shutdown -c' to cancel.
```

This appears in the terminals of the others, and again as the time comes closer:

```
Broadcast message from root@web01 (Wed 2026-12-23 10:26:55 UTC):

Restart for updates, back in 5 minutes.
The system will reboot at Wed 2026-12-23 10:41:55 UTC!
```

In the last five minutes, only root can still log in. Look at what's planned, or cancel it:

```sh
sudo shutdown --show
sudo shutdown -c
```

`shutdown -c` prints nothing itself, but everybody gets the message `System shutdown has been cancelled`.

## Is a restart needed?

A new kernel is only used after a restart. Ubuntu leaves a file when one is due. Debian does so if the package
`unattended-upgrades` is installed.

```run
cat /var/run/reboot-required
sort -u /var/run/reboot-required.pkgs
```

```output
*** System restart required ***
libc6
linux-base
linux-image-6.8.0-55-generic
```

The second file names the packages that asked for it. If there's no such file, no package has. In a script:

```run
if [[ -e /var/run/reboot-required ]]; then
  echo "$(hostname): please restart"
fi
```

```output
learnbash: please restart
```

On Fedora and Red Hat, `sudo dnf needs-restarting -r` answers the question.

## Before you restart a server

- Is somebody else working on it? [`w`](/commands/w/) shows who is logged in.
- Do your services start by themselves? `systemctl is-enabled nginx` must say `enabled`.
- Did you change `/etc/fstab`? [Test it first](/guides/add-a-disk/#test-it-before-you-restart). A mistake there can stop the
  machine from starting.
- Can you open the console on your provider's web page, in case SSH doesn't come back?

## Afterwards

```sh
uptime -s
systemctl --failed
last reboot
```

`uptime -s` says since when it has been running, `systemctl --failed` which services didn't start. [`last
reboot`](/commands/last/) lists the earlier restarts.

## Usual mistakes

- **`shutdown -r 5m`** gives `Failed to parse time specification: 5m`. Write `+5`: the number is always in minutes.
- **The wrong time zone.** `23:30` is the time of the server, which often runs on UTC. Check with `date`. If the time is over for
  today, it means tomorrow.
- **`halt`** stops the system, but on many machines the power stays on. Use `poweroff`.
- **`shutdown -r "back soon"`** takes the message for a time, and fails. Put the time first.
- **"System has not been booted with systemd as init system"**: you're probably in a container. Restart that from the outside, for
  example with `docker restart NAME`. For WSL on Windows, it's `wsl --shutdown` in PowerShell.
- **`shutdown: command not found`** on Alpine Linux: there, you only have `reboot` and `poweroff`.
- **It seems to hang** at `A stop job is running for …`. A service doesn't end, and systemd waits, normally for 90 seconds. Let it.
