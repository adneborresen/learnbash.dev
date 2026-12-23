---
title: apk
description: Installs, updates and removes programs on Alpine Linux, above all in Docker images based on it.
category: Disk and system
keywords: [alpine install package, dockerfile alpine, apk add, no-cache, "unable to select packages", apk del, virtual packages, build-deps, bash in alpine, package manager]
usage: apk [OPTION]... COMMAND [PACKAGE]...
options:
  - flags: ["--no-cache"]
    text: Fetch a fresh list of packages and do not store it, so that an image stays small.
  - flags: ["-t", "--virtual"]
    arg: NAME
    text: With add, put the packages into a group with this name, so that one apk del removes them all.
  - flags: ["-s", "--simulate"]
    text: Only show what would happen, without changing anything.
  - flags: ["-U", "--update-cache"]
    text: Fetch a fresh list of packages first, as in apk -U upgrade.
  - flags: ["-u", "--upgrade"]
    text: With add, bring the packages and what they need to the newest version as well.
  - flags: ["-X", "--repository"]
    arg: URL
    text: Use this repository too, for this one command.
  - flags: ["-d", "--description"]
    text: With search, look in the descriptions as well; with info, show the description.
  - flags: ["-e"]
    text: With info, only check whether a package is installed; with search, match only the whole name.
  - flags: ["-L", "--contents"]
    text: With info, list the files of a package.
  - flags: ["-W", "--who-owns"]
    arg: FILE
    text: With info, show which package a file belongs to.
  - flags: ["-r", "--rdepends"]
    text: With info, show which packages need this one; with del, remove those too.
  - flags: ["-I", "--installed"]
    text: With list, show only packages that are installed.
  - flags: ["-v", "--verbose"]
    text: Show more, such as the descriptions with search.
  - flags: ["-q", "--quiet"]
    text: Show less, for scripts and logs.
related: [guides/package-managers, guides/scripts-in-containers-and-ci, commands/apt, commands/dnf, errors/bad-interpreter, howto/hold-or-downgrade-a-package]
exercises: []
---

`apk` belongs to Alpine Linux, the small system that many Docker images are based on. This practice
machine is an Alpine too, but without `apk` and without internet, so you can't try these here.

## In a Dockerfile

```dockerfile
FROM alpine:3.25
RUN apk add --no-cache bash curl jq
```

`--no-cache` fetches the current list of packages, uses it and doesn't keep it. That's why there's no
`apk update` before it, and nothing to clean up after it. It asks no questions, so it needs no `-y`.

## Install a program

On a real machine, `apk` works with a stored list, so fetch a fresh one first. In a container you're
usually root already. Elsewhere, put `sudo` or `doas` in front:

```sh
apk update
apk add jq
```

```
(1/2) Installing oniguruma (6.9.10-r0)
(2/2) Installing jq (1.8.2-r0)
Executing busybox-1.38.0-r9.trigger
OK: 9135 KiB in 18 packages
```

`jq` needs `oniguruma`, so that came along. `apk` starts at once, without showing a plan. To see the
plan first, use `apk add --simulate jq`.

## Find a package

```sh
apk search ripgrep              # names that contain it
apk search -v -d json           # descriptions too, and show them
```

Packages often have other names than on Debian. If you know the command, ask for the package with it:

```sh
apk search -e cmd:dig
```

```
bind-tools-9.20.30-r1
```

Without `-e`, commands that only contain the word are found too, such as `digikam`. Some common names:

| Debian, Ubuntu | Alpine |
|---|---|
| `build-essential` | `build-base` |
| `bind9-dnsutils` | `bind-tools` |
| `libssl-dev` | `openssl-dev` |
| `python3-pip` | `py3-pip` |
| `xz-utils` | `xz` |

Manual pages are in packages of their own, such as `jq-doc`. To search without installing anything,
use [pkgs.alpinelinux.org](https://pkgs.alpinelinux.org/packages).

## Compilers only while you build

Some programs have to be compiled during the build. `gcc` and what it needs take about 190 MB, and the
finished image has no use for them. `--virtual` (`-t`) gives a group of packages one name, so that you can
remove them together:

```dockerfile
FROM python:3.14-alpine
COPY requirements.txt .
RUN apk add --no-cache --virtual .build-deps gcc musl-dev \
    && pip install --no-cache-dir -r requirements.txt \
    && apk del .build-deps
```

The name is up to you. The dot makes sure that it isn't the name of a real package.

All three steps must be in **one** `RUN`. Each `RUN` adds a layer to the image, and deleting something in
a later layer doesn't make the earlier one smaller. If your Dockerfile has several stages, compile in the
first one and copy only the result with `COPY --from`. Then there's nothing to delete.

## Remove and update

```sh
apk del jq
```

```
(1/2) Purging jq (1.8.2-r0)
(2/2) Purging oniguruma (6.9.10-r0)
Executing busybox-1.38.0-r9.trigger
OK: 8244 KiB in 16 packages
```

`del` also removes what only this package needed. It doesn't ask either.

```sh
apk -U upgrade
```

This fetches the list and updates everything within your release of Alpine. The next release is another set
of addresses in `/etc/apk/repositories`.

## Ask about what's installed

```sh
apk info                        # the names of all installed packages
apk info -L jq                  # its files
apk info -W /usr/bin/jq         # whose file is this?
apk info -r oniguruma           # who needs it?
```

In a script, `apk info -e jq` prints the name and succeeds if the package is installed; otherwise it
prints nothing and fails.

What you asked for yourself is in `/etc/apk/world`, one name per line. All the rest is there because
something in this file needs it.

## Usual mistakes

- **"unable to select packages: … (no such package)"**: the name is different on Alpine, or the list is
  missing. Search for it, and use `--no-cache` or `apk update`. On an installed system, the line that
  ends in `community` may also be switched off with a `#` in `/etc/apk/repositories`.
- **"bash: not found"**, or `exec: "bash": executable file not found in $PATH` from Docker: Alpine has only
  BusyBox's `sh`. To look into a container, use `docker exec -it NAME sh`. For your scripts, install `bash`,
  or [write them for `sh`](/guides/scripts-in-containers-and-ci/).
- **An option of `grep`, `sed` or `date` doesn't exist**: these are BusyBox's short versions as well.
  `apk add grep sed coreutils` installs the usual ones.
- **A downloaded program is there, but "not found".** It was built for glibc, and Alpine uses musl. Look
  for an Alpine package or a download with `musl` in its name. `gcompat` helps in some cases.
- **A build that worked last month fails with "breaks: world[jq=1.8.1-r0]".** Your Dockerfile asks for
  exactly this version, but Alpine keeps only the newest one of each package in a release. Write `jq~1.8`,
  or fix only the release, as in `FROM alpine:3.25`.
- **`rm -rf /var/cache/apk/*`** in old Dockerfiles: unnecessary with `--no-cache`.
