---
title: How do I keep an old version of a package, or go back to it?
description: "Stop apt from updating one package with apt-mark hold, install an older version again, and find versions that Ubuntu no longer lists. With dnf and apk."
category: Programs and the machine
keywords: [apt-mark hold, apt downgrade package, install specific version apt, "--allow-downgrades", apt pinning, dnf versionlock, dnf downgrade, prevent package update, undo apt upgrade, "Version was not found", "Held packages were changed", freeze package version]
related: [commands/apt, howto/install-updates-automatically, commands/dpkg, commands/dnf, commands/apk, howto/compare-versions, errors/unmet-dependencies]
exercises: []
---

To keep the version that is installed now:

```sh
sudo apt-mark hold nginx nginx-common
apt-mark showhold
```

`apt upgrade` then says `The following packages have been kept back` (on Ubuntu 26.04 `Not upgrading`), and updates only the rest. The
automatic updates leave these packages alone too. `sudo apt-mark unhold nginx nginx-common` lets them go again.

**Such a package gets no security updates either**, and nobody reminds you. Write down why you hold it, and look again in a month. If it
can be reached from the internet, don't hold it for longer than you must.

This practice machine has no `apt`. We ran the examples on Ubuntu 24.04, and those for the other systems where it says so.

## Which version did I have before?

Every change is written down, also those that were made automatically at night. `zgrep` reads the packed files of older months too:

```sh
zgrep -h ' upgrade nginx' /var/log/dpkg.log*
```

```
2026-12-23 21:10:04 upgrade nginx:amd64 1.24.0-2ubuntu7.17 1.24.0-2ubuntu7.23
2026-12-23 21:10:04 upgrade nginx-common:all 1.24.0-2ubuntu7.17 1.24.0-2ubuntu7.23
```

The old version stands first, then the new one. `/var/log/apt/history.log` also says which command it was. On Ubuntu 26.04,
`apt history-list` shows that as a table, and `apt history-info 122` one entry of it.

## Go back to an older version

**An older version has the security holes that the updates have closed.** Go back one step and not to the oldest one, if you can, and only
for as long as you need it.

**Think of the data too.** A database that was started once in its new version has perhaps changed its files, and the old one can't read
them. Make a [backup](/guides/backups/) first. The settings in `/etc` stay as they are, so an option that only the new version knows can
keep the old one from starting.

See which versions there are:

```sh
apt list -a nginx
```

```
Listing...
nginx/noble-updates,noble-security,now 1.24.0-2ubuntu7.23 amd64 [installed]
nginx/noble 1.24.0-2ubuntu7 amd64
```

Install one of them with `=`. Copy the whole version, with everything after the dash:

```sh
sudo apt install nginx=1.24.0-2ubuntu7 nginx-common=1.24.0-2ubuntu7
```

```
The following packages will be DOWNGRADED:
  nginx nginx-common
0 upgraded, 0 newly installed, 2 downgraded, 0 to remove and 0 not upgraded.
```

Packages that belong together need the same version. If you name only `nginx`, `apt` refuses, and says which one is missing:
`nginx : Depends: nginx-common (= 1.24.0-2ubuntu7) but 1.24.0-2ubuntu7.23 is to be installed`.

Then hold them, or the next update brings the new version back.

## The version I want isn't in the list

Ubuntu lists only two: the one from the day of the release, and the newest update. Everything in between is missing:
`Version '1.24.0-2ubuntu7.17' for 'nginx' was not found`. But there is an archive with the state of every day since March 2023. Name a time
at which your version was the current one, for example shortly before the update in the log above. `T` stands before the time, `Z` means UTC:

```sh
sudo apt install --update --snapshot 20260901T000000Z nginx=1.24.0-2ubuntu7.17 nginx-common=1.24.0-2ubuntu7.17
```

This needs about 30 MB for the old lists. The date counts only for this one command, so hold the packages here too. It works from Ubuntu 24.04 on, and we also ran it on
26.04. For Debian, there's a website with the old packages, snapshot.debian.org: download the `.deb` file, and install it with
`sudo apt install ./FILE.deb`.

Other sources, such as Docker's own, usually keep many versions. There, `apt list -a docker-ce` is enough.

## A rule instead of a hold

`hold` stops all updates. A *pin* can say "stay with 1.24, but take its updates". It's a file in `/etc/apt/preferences.d/`, for example
`/etc/apt/preferences.d/nginx`:

```
# the shop's module doesn't work with 1.26 yet. Look again in March.
Package: nginx nginx-*
Pin: version 1.24.*
Pin-Priority: 1001
```

A priority above 1000 also allows `apt` to go back to such a version by itself. Look at the result with `apt policy nginx`: `Candidate` is
what would be installed now. A pin is silent. `apt upgrade` doesn't mention that it leaves something out, so write the reason into the file.

## Fedora, Red Hat and Alpine

| | Fedora | Alpine |
|---|---|---|
| Keep the version | `sudo dnf versionlock add nginx` | `apk add 'jq=1.8.2-r0'` |
| Show what is kept | `dnf versionlock list` | `cat /etc/apk/world` |
| Let it go | `sudo dnf versionlock delete nginx` | `apk add jq` |
| Which versions are there? | `dnf list --showduplicates nginx` | `apk policy jq` |
| One version back | `sudo dnf downgrade nginx` | `apk add 'jq=…'`, if it's still there |

On Red Hat, Rocky and AlmaLinux 9, `versionlock` first needs `sudo dnf install 'dnf-command(versionlock)'`.

`apk add 'jq~1.8'` means "any 1.8". That's the better choice, because Alpine deletes an old version as soon as there's a newer one, and
then `=` [can't be installed any more](/commands/apk/#usual-mistakes).

(We tried `versionlock` on Fedora and `=` and `~` on Alpine, without a network. What the table says about going back is from the
documentation.)

## Usual mistakes

- **`Packages were downgraded and -y was used without --allow-downgrades`**, in a script or a Dockerfile. `-y` doesn't answer this question.
  Add `--allow-downgrades`.
- **`Held packages were changed and -y was used without --allow-change-held-packages`**: somebody holds this package. Find out why. The
  option installs the new version and ends the hold as well.
- **`E: Error, pkgProblemResolver::Resolve generated breaks, this may be caused by held packages`**, on Ubuntu 26.04 `Unable to satisfy
  dependencies. Reached two conflicting assignments`: two packages that belong together, and you want to update only one. Release both.
- **A held package after the upgrade to the next Ubuntu.** Release all holds before you start: `apt-mark showhold`.
- **A single file from the internet**, with the old version and an unknown origin. Take it from the archives above.
- **Updating nothing any more** because one program made trouble once. Hold this one, and let the rest go on.
