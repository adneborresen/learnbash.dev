---
title: "E: Unable to locate package"
description: apt has no package of that name in its list. Fetch a fresh list first, then check the name and where the package comes from.
category: Running commands
keywords: ["apt install unable to locate package", "Couldn't find any package by glob", "has no installation candidate", "Package is not available, but is referred to by another package", "docker apt-get unable to locate package", "ubuntu universe repository", "apt package not found", ppa, add-apt-repository]
related: [commands/apt, guides/package-managers, errors/could-not-get-lock, errors/command-not-found, howto/which-linux-is-this, howto/newer-version-of-a-program]
exercises: []
---

## What it means

```
$ sudo apt install htop
Reading package lists... Done
Building dependency tree... Done
E: Unable to locate package htop
```

`apt` doesn't search the internet when you install something. It looks into a list that it fetched earlier, and `htop`
isn't in it. (This practice machine isn't a Debian or Ubuntu and has no `apt`, so the examples can't be run here.)

## Fetch the list first

On a new machine or in a container, there is no list yet. Later, it can be out of date:

```sh
sudo apt update
sudo apt install htop
```

In most cases, that's all. Read what `apt update` prints. If there are lines with `Err:` or `Failed to fetch`, the list is
incomplete, and that has to be repaired first. Often the network is missing: [Could not resolve
host](/errors/could-not-resolve-host/).

In a Dockerfile, put both into the same `RUN`, or Docker may use an old list from its cache:

```
RUN apt-get update && apt-get install -y htop
```

## Is it the right name?

Capital letters count, and package names have none. Search for the word, and look at the names at the start of the lines:

```sh
apt search --names-only htop
```

A package often has another name than its command:

| Command | Package |
|---|---|
| `dig`, `nslookup` | `bind9-dnsutils` |
| `ifconfig`, `netstat` | `net-tools` |
| `ip`, `ss` | `iproute2` |
| `ps`, `free`, `top` | `procps` |
| `killall`, `pstree`, `fuser` | `psmisc` |
| `nc` | `netcat-openbsd` |
| `pip` | `python3-pip` |
| `node` | `nodejs` |
| `java` | `default-jre` |
| `gcc`, `make` | `build-essential` |
| `rg`, `fd`, `bat` | `ripgrep`, `fd-find`, `bat` ([more of these](/guides/modern-tools/)) |

For any other command, `apt-file` finds the package that contains it:

```sh
sudo apt install apt-file
sudo apt-file update
apt-file search bin/dig
```

## Is it a file that you've downloaded?

Without a path, `apt` takes the name of the file for the name of a package:

```
$ sudo apt install backup-tool.deb
E: Unable to locate package backup-tool.deb
E: Couldn't find any package by glob 'backup-tool.deb'
```

Put `./` in front: `sudo apt install ./backup-tool.deb`.

## Is it in another part of the archive?

Ubuntu and Debian divide their archive, and not every machine uses all parts. On a minimal Ubuntu, `universe` can be
missing, which has most of the packages:

```sh
sudo add-apt-repository universe
sudo apt update
```

If `add-apt-repository` isn't there, it's in the package `software-properties-common`. On Debian, programs that aren't
free software are in `non-free`, and those that need one of them in `contrib`.

Some instructions begin with a PPA, such as `sudo add-apt-repository ppa:NAME/ARCHIVE`. That's an archive of one person or project on
Ubuntu's website for developers. Without that line, `apt` doesn't find its packages. It works on Ubuntu, not on Debian, and
[you have to trust whoever runs it](/guides/package-managers/#what-a-repository-is). The same line with `--remove` takes it out again.

To see from where a package would come, and in which version:

```sh
apt policy htop
```

If this prints nothing, `apt` doesn't know the name at all.

## Does your release have it?

A package can be too new for your release, or have been removed from it. Find out which one you have:

```sh
. /etc/os-release
echo "$PRETTY_NAME"
```

Then search for the package on [packages.ubuntu.com](https://packages.ubuntu.com/) or
[packages.debian.org](https://packages.debian.org/). They show in which releases it exists, and for which
processors. Some packages are missing for ARM, as in a Raspberry Pi or in Docker on a new Mac. There,
`dpkg --print-architecture` says `arm64` or `armhf`.

The packages of an Ubuntu version between two LTS versions, such as 24.10, are moved away when its support ends, after nine
months. The same happens to old versions of Debian. `apt update` then says that the repository `does not have a Release
file`, or `404 Not Found`: [what to do](/errors/failed-to-fetch/). No security updates arrive any more either.

## It never was in the archive

Docker's own `docker-ce`, Google Chrome and many others come from their makers. Their websites describe how to add the
source, with a file in `/etc/apt/sources.list.d/` and a key. Then run `sudo apt update` again. Do this only for makers that
you trust: a source can replace any program on your machine.

Ubuntu's archive has its own version of some of them, such as `docker.io` for Docker.

Libraries for Python or Node have their own tools: `pip install` and `npm install`.

## has no installation candidate

```
E: Package 'python' has no installation candidate
```

Here `apt` knows the name, because other packages mention it, but there is nothing to install. The lines above this one
often name a replacement. For `python`, install `python3`. The package `python-is-python3` makes the command `python`
start it.

## Usual mistakes

- **Copying commands for another release.** A line in `sources.list.d` that names `jammy` belongs to Ubuntu 22.04 and is
  wrong on 24.04, `noble`.
- **`apt` on a system without it.** Fedora has `dnf`, Alpine `apk`, macOS Homebrew. [Package
  managers](/guides/package-managers/) compares them.
