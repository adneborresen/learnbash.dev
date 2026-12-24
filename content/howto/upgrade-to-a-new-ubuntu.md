---
title: How do I upgrade to a new version of Ubuntu?
description: "From Ubuntu 24.04 to 26.04 with do-release-upgrade: what to check first, what it asks on the way, how to stay safe over SSH, and what to look at afterwards."
category: Programs and the machine
keywords: [do-release-upgrade, upgrade ubuntu 24.04 to 26.04, ubuntu release upgrade, upgrade ubuntu server, "No new release found", "Please install all available updates for your release before upgrading", dpkg-dist, port 1022, upgrade debian 12 to 13, lts upgrade, ubuntu 26.04 upgrade]
related: [guides/ubuntu-26-04, howto/which-linux-is-this, howto/install-updates-automatically, commands/apt, guides/backups, guides/disk-full, commands/systemctl, howto/forgotten-password]
exercises: []
---

Make a [backup](/guides/backups/) first. Then bring the old version up to date, restart, and start the upgrade:

```sh
sudo apt update && sudo apt full-upgrade
sudo reboot
sudo do-release-upgrade
```

To look only, add `-c`. This changes nothing:

```
$ sudo do-release-upgrade -c
Checking for a new Ubuntu release
New release '26.04.1 LTS' available.
Run 'do-release-upgrade' to upgrade to it.
```

Plan some hours, in which the services stop and start again. **There's no way back**, except the backup. On a desktop, the window
"Software Updater" offers the new version too.

(This practice machine has no `apt`. We upgraded test machines from 24.04 to 26.04, and the output comes from them. The slowest one, an
emulated server, took two and a half hours.)

## Which version you get

A version with long support (LTS) appears every two years: 22.04, 24.04, 26.04. An LTS only offers the next LTS, and only some months
after it has appeared, when its first collection of corrections is out (26.04.1). For 24.04, that has been the case since the end of
September 2026. You can't leave one out: from 22.04, you go to 24.04 first. The versions in between, such as 25.10, get corrections for
nine months only.

`-d` takes a version that isn't finished yet. Don't use it on a machine that you need.

## Before you begin

- **A backup that isn't on this machine**, and that you've tried to read. For a virtual machine, take a snapshot of the whole disk too.
- **A second way in.** If SSH doesn't come back, you need the console in the control panel of your provider. Open it once now, and see
  whether you know a password that works there. ([How to set one](/howto/forgotten-password/).)
- **Space.** `df -h / /boot` shows it. Our small server needed about 3 GB, and 90 MB in `/boot`. If it isn't enough, the upgrade says so
  and stops. [Make room](/guides/disk-full/).
- **Programs from other sources.** `ls /etc/apt/sources.list.d` shows them. The upgrade switches them off. Look on their websites whether
  they have packages for the new version.
- **Your own services.** The new version brings new versions of everything. 26.04 has PHP 8.5, Python 3.14, PostgreSQL 18 and MySQL 8.4,
  for example. Read the release notes for the programs that you use.
- **Try it on a copy**, if other people depend on the machine. Start a second one from the snapshot, and upgrade that one first.

## What it asks

`Continue [yN]` means: type `y` and Enter to go on. Enter alone means no, and stops. The first of these questions comes after a long text
about the new version.

Over SSH, it warns you, and starts a second SSH server on port 1022. **A firewall keeps that port closed.** With `ufw`, open it in a
second window: `sudo ufw allow 1022/tcp`. The upgrade runs inside `screen`, a program that keeps a terminal alive when the connection
breaks. We broke it on purpose during the download, logged in again through port 1022, and got the same screen back:

```sh
ssh -p 1022 ada@web01
sudo screen -d -r
```

Don't start `do-release-upgrade` a second time for that: it only says `Please install all available updates`.

**Don't rely on port 1022 alone.** The SSH server itself is replaced too. On our slow test machine, both ports refused every new login for
17 minutes. Later, port 22 worked again, and port 1022 stopped for good. For a while, `sudo` was missing. Connections that were already
open went on working. So keep a second one open with a root shell (`sudo -i`), and have the console at hand.

Then it calculates, and asks for the last time:

```
4 packages are going to be removed. 113 new packages are going to be
installed. 641 packages are going to be upgraded.
…
Installing the upgrade can take several hours. Once the download has
finished, the process cannot be canceled.

 Continue [yN]  Details [d]
```

`d` shows the names, `q` leaves the list. Look at what is removed. With `N`, it stops, and puts everything back.

**Don't walk away after that.** If you've changed a settings file and the new version brings another one, it stops and waits:

```
Configuration file '/etc/nginx/nginx.conf'
 ==> Modified (by you or by a script) since installation.
 ==> Package distributor has shipped an updated version.
…
*** nginx.conf (Y/I/N/O/D/Z) [default=N] ?
```

Press `D` to see the differences. **If in doubt, press Enter: your file stays**, and the new one is put beside it as
`nginx.conf.dpkg-dist`. With `Y`, the new one is used, and yours is kept as `nginx.conf.dpkg-old`. For `sshd_config`, the settings of the
SSH server, a menu asks the same. Take `keep the local version currently installed`, or you may lock yourself out.

At the end, it asks `Remove obsolete packages?`. Look at the list with `d` first: **with `y`, the settings of these programs are deleted
too**. With `N`, they stay. Then it asks for a restart. Before you say yes over SSH, run `sudo sshd -t` in your second window. If it prints
nothing, the settings of the SSH server are fine.

## Afterwards

```sh
lsb_release -d
systemctl --failed
sudo find /etc -name '*.dpkg-*' -o -name '*.ucf-*'
```

1. `systemctl --failed` should end with `0 loaded units listed`. Otherwise, `journalctl -u NAME` says why.
2. `find` shows the settings files that you decided about. Compare each pair with `diff`, and take over what's new.
3. Look at your website and your programs yourself. A service that runs can still give wrong answers.
4. If you use PHP: version 8.5 starts with new settings, and yours are still in `/etc/php/8.3`. In the settings of nginx,
   `php8.3-fpm.sock` has to become `php8.5-fpm.sock`.
5. If you use PostgreSQL: it goes on with the old version, which gets no more corrections. `pg_lsclusters` shows it. After a new backup,
   `sudo pg_upgradecluster 16 main` copies the data to the new version, and starts that one.
6. Switch the other sources on again, one after the other: in `/etc/apt/sources.list.d`, take out `Enabled: no`, and correct the name of
   the version. Then run `sudo apt update`.
7. Close the port again, if you opened it: `sudo ufw delete allow 1022/tcp`.

In 26.04, many commands have [new messages](/guides/ubuntu-26-04/).

## When a new machine is better

For a server that you rent, a second one with the new version is often the calmer way. You set it up, copy the data, try everything, and
then point the name to it. The old one stays as it is until you're sure. This is also the way if you'd have to go through several
versions, or if nobody knows any more what was installed by hand.

## Debian

Debian has no such program. Read the [release notes](https://www.debian.org/releases/stable/release-notes/) first: they describe the way,
and what changes. In short: bring the old version up to date, switch other sources off, and write the new name in the files under
`/etc/apt` (`trixie` in place of `bookworm`). Then `sudo apt update`, `sudo apt upgrade --without-new-pkgs`, `sudo apt full-upgrade`, and
restart. Don't leave out the step in the middle: without it, `full-upgrade` may remove many packages that you want to keep. Here too, you
can't skip a version. (This is from the release notes. We haven't tried it.) On Ubuntu, don't do it this way: `do-release-upgrade` also
takes care of known problems.

## Usual mistakes

- **`Please install all available updates for your release before upgrading.`** Run `sudo apt update && sudo apt full-upgrade`. If it says
  the same again, somebody has put a package on hold. `apt-mark showhold` names it, and `sudo apt-mark unhold NAME` sets it free.
- **`do-release-upgrade: command not found`.** Run `sudo apt install ubuntu-release-upgrader-core`.
- **`You have not rebooted after updating a package which requires a reboot.`** Run `sudo reboot`, then again.
- **`There is no development version of an LTS available.`** There's nothing newer for you yet. If the line above says
  `Failed to connect to https://changelogs.ubuntu.com/meta-release-lts`, the machine only has no connection to it.
- **`Prompt is set to never so upgrading is not possible.`** Somebody switched it off. Write `Prompt=lts` in
  `/etc/update-manager/release-upgrades`.
- **Switching the machine off because nothing moves.** Some steps take many minutes, and a half-done upgrade may not start any more. Look
  for a question on the screen, and look with `top` in a second window.
