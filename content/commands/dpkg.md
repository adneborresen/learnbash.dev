---
title: dpkg
description: "Shows which package a file belongs to and what is installed on Debian and Ubuntu, and repairs interrupted installations."
category: Disk and system
keywords: [which package owns this file, list files of a package, is package installed, install deb file, dpkg was interrupted, dpkg --configure -a, broken packages, dpkg-query, unmet dependencies, list installed packages]
usage: dpkg [OPTION]... ACTION [PACKAGE|FILE]...
options:
  - flags: ["-S", "--search"]
    arg: FILE
    text: Show which package this file belongs to.
  - flags: ["-L", "--listfiles"]
    arg: PACKAGE
    text: List the files that this package has installed.
  - flags: ["-l", "--list"]
    arg: PATTERN
    text: List packages with their state and version, all of them or those that match a pattern.
  - flags: ["-s", "--status"]
    arg: PACKAGE
    text: "Show the details of a package: its state, its version, and what it needs."
  - flags: ["-i", "--install"]
    arg: FILE
    text: Install a .deb file, but not the other packages that it needs.
  - flags: ["-r", "--remove"]
    arg: PACKAGE
    text: Remove a package and keep its settings.
  - flags: ["-P", "--purge"]
    arg: PACKAGE
    text: Remove a package together with its settings.
  - flags: ["-I", "--info"]
    arg: FILE
    text: Show the description of a .deb file and what it needs, without installing it.
  - flags: ["-c", "--contents"]
    arg: FILE
    text: List the files inside a .deb file, without installing it.
  - flags: ["--configure"]
    arg: PACKAGE
    text: Finish the installation of a package that is only half installed. With -a, do this for all of them.
  - flags: ["-a", "--pending"]
    text: With --configure, take all packages that aren't finished yet.
  - flags: ["-C", "--audit"]
    text: List packages that are only half installed.
  - flags: ["-V", "--verify"]
    arg: PACKAGE
    text: Show which files of a package were changed since it was installed.
  - flags: ["--print-architecture"]
    text: Show for which kind of processor this system installs packages, such as amd64 or arm64.
related: [commands/apt, guides/package-managers, howto/list-installed-packages, errors/could-not-get-lock, errors/unable-to-locate-package]
exercises: []
---

`dpkg` does the actual work when `apt` installs something on Debian or Ubuntu. For installing and removing, use
[`apt`](/commands/apt/): it also fetches what a package needs. `dpkg` is for questions and repairs. This practice machine
runs another Linux, so the output here comes from an Ubuntu 24.04.

## Which package does this file belong to?

```sh
dpkg -S /usr/bin/ssh
```

```
openssh-client: /usr/bin/ssh
```

If you know only the name of a command, `dpkg -S "$(which ssh)"` finds the path first. A part of the path is enough, but then
everything that contains it is listed.

`no path found matching pattern` means that no package has installed this file under this path. There are three usual reasons:

- Somebody put it there by hand, as with most things in `/usr/local`, or a program created it.
- It's a link: `/usr/bin/awk` belongs to nobody, but `dpkg -S "$(readlink -f /usr/bin/awk)"` finds `mawk`.
- The path starts with `/bin`, which is only a link to `/usr/bin` today. Try both: `dpkg -S /bin/ls` finds nothing on Ubuntu 24.04,
  `dpkg -S /usr/bin/ls` does.

`dpkg` knows only installed packages. For the others, use [`apt-file`](/errors/unable-to-locate-package/#is-it-the-right-name).

## What has this package installed?

```sh
dpkg -L tree
```

```
/.
/usr
/usr/bin
/usr/bin/tree
/usr/share
…
/usr/share/man/man1/tree.1.gz
```

Folders are listed too. To find the commands of a package, or its settings:

```sh
dpkg -L openssh-client | grep /bin/
dpkg -L nginx-common | grep ^/etc/
```

## Is it installed?

```sh
dpkg -l tree nginx-common
```

```
Desired=Unknown/Install/Remove/Purge/Hold
| Status=Not/Inst/Conf-files/Unpacked/halF-conf/Half-inst/trig-aWait/Trig-pend
|/ Err?=(none)/Reinst-required (Status,Err: uppercase=bad)
||/ Name           Version                Architecture Description
+++-==============-======================-============-==========================================================
rc  nginx-common   1.24.0-2ubuntu7.23     all          small, powerful, scalable web/proxy server - common files
ii  tree           2.1.1-2ubuntu3.24.04.2 amd64        displays an indented directory tree, in color
```

The first two letters are the state:

| Letters | Meaning |
|---|---|
| `ii` | installed |
| `rc` | removed, but its settings are still there |
| `iU` | unpacked, but not set up yet, often because something it needs is missing |
| `iF` | setting it up failed |
| `hi` | installed, and held back: `apt upgrade` leaves it alone |

`dpkg -s tree` shows everything about one package.

## In a script

`dpkg -s` also succeeds for a package in the state `rc`, which isn't installed any more. So ask for the state itself:

```sh
is_installed() {
  [[ $(dpkg-query -W -f '${db:Status-Status}' "$1" 2> /dev/null) == installed ]]
}
if ! is_installed nginx; then
  echo "nginx is missing"
fi
```

Single quotes are needed: `${…}` is for `dpkg-query`, not for Bash. With `-f '${Version}\n'` you get the version.

If your script only needs the program, whoever installed it, test for [the command](/howto/is-a-command-installed/) instead.

## Install a `.deb` file

Let `apt` do it, with `./` in front of the name:

```sh
sudo apt install ./stock-report_1.4_all.deb
```

A package can change everything on your system. Before you install one from a website, look at what it is and what's in it:

```sh
dpkg -I stock-report_1.4_all.deb
dpkg -c stock-report_1.4_all.deb
```

`dpkg -i` doesn't fetch what the package needs, and leaves it half installed:

```
$ sudo dpkg -i stock-report_1.4_all.deb
…
dpkg: dependency problems prevent configuration of stock-report:
 stock-report depends on jq; however:
  Package jq is not installed.
```

From then on, `apt` refuses to install anything else and says `Unmet dependencies`. This fetches the missing packages and
finishes the job:

```sh
sudo apt --fix-broken install
```

## "dpkg was interrupted"

```
E: dpkg was interrupted, you must manually run 'sudo dpkg --configure -a' to correct the problem.
```

The last installation was cut off: the connection was lost, somebody pressed Ctrl+C, or the machine was switched off. Do what the message
says. It finishes what was begun:

```sh
sudo dpkg --configure -a
sudo apt --fix-broken install
```

For long updates over SSH, use [`tmux`](/commands/tmux/), and a lost connection does no harm. If the message is `Could not get
lock` instead, [another installation is still running](/errors/could-not-get-lock/).

## One package fails again and again

```
Setting up label-printer (2.0) ...
/var/lib/dpkg/info/label-printer.postinst: 3: lpstat: not found
dpkg: error processing package label-printer (--configure):
 installed label-printer package post-installation script subprocess returned error exit status 127
Errors were encountered while processing:
 label-printer
E: Sub-process /usr/bin/dpkg returned an error code (1)
```

The last lines say only *that* it failed. The reason is above them: here, the package's own script needs a command that doesn't
exist. For a service, it's often a mistake in its settings, or a port that's in use; `journalctl -u NAME` tells. Repair that, then
run `sudo dpkg --configure -a` again.

If you don't need the package, `sudo apt remove label-printer` ends the matter. `sudo dpkg --audit` lists everything that is still
unfinished; no output is good.

## Usual mistakes

- **`requested operation requires superuser privilege`**: `sudo` is missing. Questions such as `-S` and `-l` don't need it.
- **`package architecture (arm64) does not match system (amd64)`**: the file is for another kind of processor.
  `dpkg --print-architecture` shows yours.
- **`is not a Debian format archive`**: the download is something else, mostly a web page with an error. Look with `head FILE`.
- **`--force-all`, or editing `/var/lib/dpkg/status`**, as some pages on the web advise. That silences the message and leaves a system
  that can't be updated. Find the first error instead.
- **Deleting files that `dpkg -L` lists.** The package still counts as installed. Remove it with `apt`; a missing file comes back with
  `sudo apt install --reinstall NAME`.
