---
title: apt
description: Installs, updates and removes programs on Debian, Ubuntu and systems based on them.
category: Disk and system
keywords: [install package, update system, upgrade ubuntu, remove program, apt-get, package manager, install software, update all packages, clean up ubuntu, apt install, apt update, update kernel]
usage: apt [OPTION]... COMMAND [PACKAGE]...
options:
  - flags: ["-y", "--yes"]
    text: Answer yes to all questions, for scripts.
  - flags: ["-s", "--simulate"]
    text: Only show what would happen, without changing anything.
  - flags: ["--no-install-recommends"]
    text: Install only what the package really needs, not what it recommends.
  - flags: ["--purge"]
    text: With remove, delete the program's settings as well.
  - flags: ["-f", "--fix-broken"]
    text: Repair packages that are only half installed or miss something they need.
  - flags: ["--only-upgrade"]
    text: With install, update the package if it is there, but do not install it anew.
  - flags: ["-q", "--quiet"]
    text: Show no progress, for logs; -qq shows nearly nothing.
  - flags: ["--installed"]
    text: With list, show only packages that are installed.
  - flags: ["--upgradable"]
    text: With list, show only packages that have a newer version.
related: [commands/dpkg, howto/install-updates-automatically, errors/failed-to-fetch, errors/unmet-dependencies, errors/command-not-found, guides/first-hour-on-a-server, howto/hold-or-downgrade-a-package, howto/newer-version-of-a-program]
exercises: []
---

`apt` belongs to Debian and Ubuntu. This practice machine runs another Linux and has no internet, so
you can't try these here.

## Install a program

```sh
sudo apt update
sudo apt install tree
```

`apt update` doesn't update your programs. It fetches the current **list** of what is available, and
`install` needs that list. On a new machine, or after a few days, always run it first.

Before it changes anything, `apt` shows what it's going to install and how much space that takes. Read
it, then answer `y`.

## Update everything

```sh
sudo apt update
apt list --upgradable
sudo apt upgrade
```

`upgrade` brings all installed programs to the newest version for your release, and never removes one.
Security updates come this way, so do it regularly. `sudo apt full-upgrade` may also remove packages
when that's necessary.

A new kernel needs a restart. On Ubuntu, the file `/var/run/reboot-required` exists when one is due.

## Find a package

```sh
apt search image resize
apt show imagemagick
```

`search` finds packages whose name or description contains both words. Packages don't always have the
name of the command: `dig` comes from `bind9-dnsutils`. To find out which package an installed file
belongs to, use `dpkg -S /usr/bin/dig`.

## Remove one

```sh
sudo apt remove tree
sudo apt purge nginx
sudo apt autoremove
```

`remove` keeps the settings in `/etc`, in case you install it again. `purge` deletes those too.
`autoremove` removes what was only installed because something else needed it. Read its list before you
answer: it can contain something you use directly.

## In scripts

`apt` is made for people and says so in a warning. Scripts use `apt-get`, whose behaviour doesn't
change:

```sh
# run as root
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends curl jq
```

An update can still stop at a question about a settings file that you've changed. See
[how to answer it in advance](/howto/answer-questions-automatically/#apt-still-asks).

## On other systems

| System | Install a program | Update everything |
|---|---|---|
| Debian, Ubuntu | `sudo apt install tree` | `sudo apt update`, then `sudo apt upgrade` |
| Fedora, Red Hat | `sudo dnf install tree` | `sudo dnf upgrade` |
| Arch | `sudo pacman -S tree` | `sudo pacman -Syu` |
| Alpine | `sudo apk add tree` | `sudo apk update`, then `sudo apk upgrade` |
| macOS with Homebrew | `brew install tree` | `brew upgrade` |

## Usual mistakes

- **"Unable to locate package"**: run `sudo apt update`, then check the spelling with `apt search`. Some
  packages are only in an extra part of the archive, such as `universe` on Ubuntu.
- **"Could not get lock /var/lib/dpkg/lock-frontend"**: another update is running, often the automatic
  one. Wait until it's done. Don't delete the lock file.
- **"are you root?"**: `sudo` is missing.
- **"The following packages have been kept back"**: `apt` leaves them out, because they would need other
  packages installed or removed, or because Ubuntu hands out the update in stages. Wait a few days; if
  they stay, look at what `sudo apt full-upgrade` would do. Or [somebody holds them](/howto/hold-or-downgrade-a-package/).
- **404 errors while downloading**: the list is out of date. Run `sudo apt update` again.
- **Installing `.deb` files from the web with `dpkg -i`** leaves out what they need. Use
  `sudo apt install ./name.deb`; the `./` tells `apt` that it's a file.
