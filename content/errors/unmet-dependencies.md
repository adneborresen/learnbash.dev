---
title: "unmet dependencies"
description: "A package needs another one that apt can't install in the right version. How to read the message, and how to repair it without losing programs."
category: Running commands
keywords: ["is to be installed", "but it is not going to be installed", "but it is not installable", "but it is not installed", "you have held broken packages", "apt --fix-broken install", "dependency problems prevent configuration", "packages have been kept back", "due to phasing", "Unable to satisfy dependencies", "Unsatisfied dependencies", "apt broken packages"]
related: [commands/apt, commands/dpkg, errors/failed-to-fetch, errors/unable-to-locate-package, guides/package-managers, howto/hold-or-downgrade-a-package]
exercises: []
---

## What it means

```
$ sudo apt install ./shopctl_1.4_amd64.deb
The following packages have unmet dependencies:
 shopctl : Depends: libshop1 (>= 1.0) but it is not installable
           Depends: libc6 (>= 2.44) but 2.39-0ubuntu8.13 is to be installed
E: Unable to correct problems, you have held broken packages.
```

Packages need other packages, often in a certain version. Here `shopctl` needs two, and `apt` finds no way to install them. It
stopped before it changed anything. (This practice machine has no `apt`, so the examples can't be run here.)

Read the lines with `Depends:`. The end of each one says what's wrong:

| It says | It means |
|---|---|
| `but 2.39… is to be installed` | The package exists, but only in this version, and that doesn't fit |
| `but it is not installable` | None of your sources has a package of this name |
| `but it is not going to be installed` | It exists, and something else is in its way. Ask for it by name, and `apt` says what: `sudo apt install libjq1` |

"You have held broken packages" is misleading. Usually you hold nothing. It only means that `apt` found no solution. Newer versions
of `apt`, as in Debian 13 and Ubuntu 26.04, say `Unsatisfied dependencies` and `Unable to satisfy dependencies` instead, and list the
steps that contradict each other.

## Begin with a fresh list

Old lists name versions that no longer fit together. Often this is all that's needed:

```sh
sudo apt update
sudo apt install libssl-dev
```

If `apt update` itself shows an error, [repair that first](/errors/failed-to-fetch/).

## Try 'apt --fix-broken install'

```
$ sudo dpkg -i jq_1.7.1-3ubuntu0.24.04.4_amd64.deb
dpkg: dependency problems prevent configuration of jq:
 jq depends on libjq1 (= 1.7.1-3ubuntu0.24.04.4); however:
  Package libjq1 is not installed.
$ sudo apt install tree
You might want to run 'apt --fix-broken install' to correct these.
The following packages have unmet dependencies:
 jq : Depends: libjq1 (= 1.7.1-3ubuntu0.24.04.4) but it is not going to be installed
E: Unmet dependencies. Try 'apt --fix-broken install' with no packages (or specify a solution).
```

`dpkg -i` installs a file and doesn't fetch what it needs. Now `jq` is half installed, and `apt` refuses everything else until that's
repaired. First look at what it would do. `-s` only shows it:

```sh
apt --fix-broken install -s
```

If it says that it will install the missing packages, run it with `sudo` and without `-s`. If the file is for another release, `apt`
can't get what it needs, and wants to remove it instead:

```
The following packages will be REMOVED:
  jq
0 upgraded, 0 newly installed, 1 to remove and 4 not upgraded.
```

Here that's right: it never worked. To avoid all this, install a file with `sudo apt install ./NAME.deb`. That fetches the rest as well,
or stops before it has changed anything.

## Which sources do you have?

If a fresh list didn't help, `apt` probably sees packages that don't belong together:

```
$ sudo apt install libssl-dev
The following packages have unmet dependencies:
 libssl-dev : Depends: libssl3t64 (= 3.0.13-0ubuntu3) but 3.0.13-0ubuntu3.18 is to be installed
$ apt policy libssl3t64
libssl3t64:
  Installed: 3.0.13-0ubuntu3.18
  Candidate: 3.0.13-0ubuntu3.18
  Version table:
 *** 3.0.13-0ubuntu3.18 100
        100 /var/lib/dpkg/status
     3.0.13-0ubuntu3 500
        500 http://archive.ubuntu.com/ubuntu noble/main amd64 Packages
```

The stars mark the installed version. Below it, only `/var/lib/dpkg/status` is named, the list of what's installed on this machine. So
none of the sources has this version now. Look at them all:

```sh
grep -rhE '^(deb|URIs|Suites)' /etc/apt/sources.list /etc/apt/sources.list.d/
```

- **The updates are missing.** In the example, there was only `noble`. `noble-updates` and `noble-security` belong there too. Add them,
  and run `sudo apt update`.
- **Another release is mixed in**, such as `resolute` or `trixie` on a `noble`. Every line has to name your own. Never add a newer
  release to get one newer program: it needs the newer `libc6`, and that pulls half of the system along.
- **A foreign repository** brought its own version of a library. `apt list --installed | grep ',local'` shows such packages, if the
  repository is switched off by now: `[installed,local]` means that none of your sources has this version. `apt policy NAME` shows
  the one of your system. Go back to it with `sudo apt install NAME=VERSION`, or remove the foreign package if you no longer need it.
- **The program is made for another release.** `libc6 (>= 2.44)` in the first example says so: this system has 2.39. Get the version
  for yours, or run it in a container. See [GLIBC not found](/errors/glibc-not-found/).

## The following packages have been kept back

```
The following upgrades have been deferred due to phasing:
  fwupd
The following packages have been kept back:
  shop-libs
0 upgraded, 0 newly installed, 0 to remove and 2 not upgraded.
```

This isn't an error. Ubuntu 26.04 says `Not upgrading`. The usual reasons:

- **Phasing.** Ubuntu gives an update to a few machines first, and to all of them over the next days. Yours comes by itself.
  `apt policy fwupd` shows how far it is: `(phased 20%)`. Ubuntu 22.04 doesn't name this reason and only says `kept back`.
- **The update would remove another package.** `apt upgrade` never does that. `apt install -s shop-libs` shows which one, without
  changing anything.
- **It needs a new package**, and you wrote `apt-get upgrade`. That adds nothing new, so a new kernel stays back each time. `sudo apt upgrade`
  installs it.
- **[Somebody holds it](/howto/hold-or-downgrade-a-package/).** `apt-mark showhold` lists these packages, `sudo apt-mark unhold NAME` lets one go.

## Usual mistakes

- **Answering `y` without reading.** Look at the list under `The following packages will be REMOVED`, or `REMOVING`. If it contains `ubuntu-desktop`,
  `python3` or something else you use, answer `n`. A solution that removes half of the system isn't one.
- **`dpkg --force-depends`, or removing packages one by one** until the message is gone. The package is installed then, and doesn't
  run, because what it needs is still missing.
- **Going on after an interrupted installation.** Complete that first: `sudo dpkg --configure -a`.
