---
title: dnf
description: Installs, updates and removes programs on Fedora, Red Hat, Rocky and AlmaLinux. It replaces yum.
category: Disk and system
keywords: [yum, fedora install package, red hat, rhel, centos, rocky linux, almalinux, rpm, update system, "no match for argument", epel, package manager]
usage: dnf [OPTION]... COMMAND [PACKAGE]...
options:
  - flags: ["-y", "--assumeyes"]
    text: Answer yes to all questions, for scripts.
  - flags: ["--assumeno"]
    text: Answer no to all questions, which shows the plan and changes nothing.
  - flags: ["--refresh"]
    text: Fetch the lists of packages again, even if the stored ones are still recent.
  - flags: ["--security"]
    text: With upgrade, install only updates that close security holes.
  - flags: ["--enablerepo", "--enable-repo"]
    arg: NAME
    text: Use this repository too, for this one command; dnf 4 knows only the spelling --enablerepo.
  - flags: ["--disablerepo", "--disable-repo"]
    arg: NAME
    text: Leave out this repository, for this one command; dnf 4 knows only the spelling --disablerepo.
  - flags: ["-x", "--exclude"]
    arg: PACKAGE
    text: Leave out this package, for example from an upgrade.
  - flags: ["--allowerasing"]
    text: Allow it to remove installed packages that stand in the way.
  - flags: ["--downloadonly"]
    text: Only download the packages, without installing them.
  - flags: ["--setopt"]
    arg: NAME=VALUE
    text: Change a setting for this one command, such as install_weak_deps=False.
  - flags: ["--installed"]
    text: With list, show only packages that are installed.
  - flags: ["-q", "--quiet"]
    text: Show only the result, without messages about what it is doing.
related: [guides/package-managers, howto/install-updates-automatically, commands/apt, commands/apk, commands/sudo, guides/first-hour-on-a-server, howto/hold-or-downgrade-a-package]
exercises: []
---

`dnf` belongs to Fedora, Red Hat Enterprise Linux and the systems that follow it, such as Rocky and
AlmaLinux. This practice machine runs another Linux, so you can't try these here.

`yum` is the old name. On current systems `yum` starts `dnf`, and instructions written for `yum` still
work: `yum install` is `dnf install`.

The output below is from `dnf` 5, on Fedora. Red Hat 10 and the systems that follow it have `dnf` 4. The
commands on this page are the same there, and the tables look a little different.

## Install a program

```sh
sudo dnf install tree
```

```
Package Arch   Version      Repository      Size
Installing:
 tree   x86_64 2.2.1-4.fc45 fedora     112.1 KiB

Transaction Summary:
 Installing:         1 package

Total size of inbound packages is 61 KiB. Need to download 61 KiB.
After this operation, 112 KiB extra will be used (install 112 KiB, remove 0 B).
Is this ok [y/N]:
```

Read the plan, then answer `y`. Enter alone means no. You don't need an update command before it: `dnf`
fetches the lists of packages by itself when the stored ones are too old. `--refresh` makes it do so
now.

## Update everything

```sh
dnf check-upgrade
sudo dnf upgrade
```

The first only shows what's new. `upgrade` installs it, including a new kernel, which needs a restart.
`sudo dnf upgrade --security` takes only the updates that close security holes.

## Find a package

```sh
dnf search image resize
dnf info ImageMagick
dnf provides '*/bin/dig'
```

`provides` answers the question that comes up most: which package has this command? Here it's
`bind-utils`. If the file is already on your machine, `rpm -qf /usr/bin/dig` is quicker.

## Remove one, or take a step back

```sh
sudo dnf remove tree
```

This also removes packages that were only installed because `tree` needed them. The plan lists them under
"Removing unused dependencies". Read it before you answer.

`dnf` remembers everything it did, and can undo it:

```sh
dnf history list
sudo dnf history undo 3
```

```
ID Command line                            Date and time       Action(s) Altered
 3 dnf install httpd                       2026-03-02 09:35:50                12
 2 dnf upgrade                             2026-03-01 06:47:42                48
```

Undoing the installation of one program works well. Undoing a large upgrade often doesn't, because the
repositories no longer have the old versions.

## If you know apt

| `apt` | `dnf` |
|---|---|
| `apt update` | not needed |
| `apt upgrade` | `dnf upgrade` |
| `apt install tree` | `dnf install tree` |
| `apt remove tree` | `dnf remove tree` |
| `apt autoremove` | `dnf autoremove`, rarely needed after `remove` |
| `apt search tree` | `dnf search tree` |
| `apt show tree` | `dnf info tree` |
| `apt list --installed` | `dnf list --installed` |
| `apt install ./name.deb` | `dnf install ./name.rpm` |
| `dpkg -S /usr/bin/tree` | `rpm -qf /usr/bin/tree` |
| `dpkg -L tree` | `rpm -ql tree` |

Some packages have other names: `apache2` is `httpd`, `libssl-dev` is `openssl-devel`, and
`build-essential` is roughly `dnf group install development-tools` on Fedora.

## In a script or a Dockerfile

`-y` answers the questions. The setting is the equivalent of `--no-install-recommends`, and
`dnf clean all` removes the stored lists, so that the image stays small:

```dockerfile
FROM fedora:45
RUN dnf install -y --setopt=install_weak_deps=False jq \
    && dnf clean all
```

`dnf check-upgrade` has an exit status of its own: 100 means that there are updates, 0 that there are
none. In a script with `set -e`, 100 ends the script.

## Usual mistakes

- **"No match for argument: htop"**: the name is wrong, or the package isn't in your repositories. Red
  Hat and its relatives come with far fewer packages than Fedora. Many more are in EPEL, which you add on
  Rocky and AlmaLinux with `sudo dnf install epel-release`.
- **`dnf update`** does the same as `dnf upgrade`. It isn't the harmless `update` of `apt`.
- **Ending it with Ctrl+C, or losing the connection**, in the middle of an upgrade can leave packages
  half installed. On a server, start it inside [`tmux`](/commands/tmux/).
- **Installing `.rpm` files with `rpm -i`** doesn't fetch what they need. Use
  `sudo dnf install ./name.rpm`; the `./` tells `dnf` that it's a file.
- **`dnf` on an old CentOS 7**: there it's still `yum`. That system has had no updates since June 2024
  and should be replaced.
