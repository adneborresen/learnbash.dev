---
title: How do I list all installed packages?
description: "List the installed packages with apt, dnf, apk, pacman or brew, find those you chose yourself, and compare two servers."
category: Programs and the machine
keywords: [installed programs linux, list installed software, apt list installed, dpkg -l, rpm -qa, is package installed, which version is installed, manually installed packages, compare packages of two servers, largest packages]
related: [guides/package-managers, commands/apt, commands/dpkg, howto/is-a-command-installed, commands/comm]
exercises: []
setup: |
  printf '%s\n' bash certbot curl git nginx php8.3-fpm rsync > web01.txt
  printf '%s\n' apache2 bash curl git nginx rsync > web02.txt
---

```sh
apt list --installed       # Debian, Ubuntu
dnf list --installed       # Fedora, Red Hat
apk info                   # Alpine
pacman -Q                  # Arch
brew list                  # a Mac with Homebrew
```

The list has hundreds of lines, one per package, so send it through `less`, or through `grep` to look for something. This
practice machine has no package manager, so the output on this page comes from an Ubuntu:

```sh
apt list --installed 2> /dev/null | grep '^git'
```

```
git-man/noble-updates,noble-security,now 1:2.43.0-1ubuntu7.5 all [installed,automatic]
git/noble-updates,noble-security,now 1:2.43.0-1ubuntu7.5 amd64 [installed]
```

`2> /dev/null` hides a warning that `apt` prints when its output goes into a pipe.

## Only those somebody chose

Most packages came along because another one needs them, like `git-man` above, which is marked `automatic`. This lists the
others:

| System | Command |
|---|---|
| Debian, Ubuntu | `apt-mark showmanual` |
| Fedora, Red Hat | `dnf repoquery --userinstalled` |
| Alpine | `cat /etc/apk/world` |
| Arch | `pacman -Qe` |
| Mac | `brew leaves` |

What the installer of the system chose is in there as well. Use this list to set up a second server like the first. On
Debian and Ubuntu:

```sh
apt-mark showmanual > packages.txt
xargs -a packages.txt sudo apt install       # on the other server
```

Read the file before you use it. Kernels and drivers belong to the machine they came from.

## Is this one installed, and which version?

```sh
dpkg-query -W tree         # Debian, Ubuntu
rpm -q tree                # Fedora, Red Hat
apk info -e -v tree        # Alpine
pacman -Q tree             # Arch
```

```
tree	2.1.1-2ubuntu3.24.04.2
```

If it isn't, the command fails, so `if` can use it. There's one exception: `dpkg-query -W` also finds a package that was
removed but whose settings are still there. `dpkg-query -W -f='${db:Status-Status}\n' tree` only says `installed` if it is.

A script that needs a program should rather ask [whether the command is there](/howto/is-a-command-installed/): that works
on every system.

## Compare two servers

Something works on `web01` and not on `web02`? Save both lists, only the names and sorted:

```sh
ssh web01 apt list --installed | cut -d / -f 1 | sort > web01.txt
ssh web02 apt list --installed | cut -d / -f 1 | sort > web02.txt
```

`comm -23` shows what's only in the first, `comm -13` what's only in the second:

```run
comm -23 web01.txt web02.txt
comm -13 web01.txt web02.txt
```

```output
certbot
php8.3-fpm
apache2
```

## The largest ones

```sh
dpkg-query -W -f='${Installed-Size}\t${Package}\n' | sort -rn | head -n 3
```

```
35920	libicu74
13429	libc6
9037	libpython3.12-stdlib
```

The size is in kilobytes. On Fedora and Red Hat it's `rpm -qa --qf '%{SIZE}\t%{NAME}\n'`, in bytes.

## Usual mistakes

- **It isn't in the list, but it runs.** Then it came another way: `snap list`, `flatpak list`, `pipx list`, `docker ps`, or
  by hand into `/usr/local/bin` or `/opt`.
- **Counting the lines of `dpkg -l`.** It also has the packages that were removed but left their settings. Those lines begin
  with `rc`, and the installed ones with `ii`.
- **When was it installed?** On Debian and Ubuntu, `grep ' install ' /var/log/dpkg.log` says it, on Fedora
  `rpm -qa --last`.
