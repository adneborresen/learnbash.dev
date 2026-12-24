---
title: "version `GLIBC_2.…' not found"
description: "The program was built on a newer Linux than yours. How to find out which version it needs, four ways out, and why not to replace libc.so.6."
category: Running commands
keywords: ["libc.so.6: version", "libm.so.6: version", "libstdc++.so.6: version", "GLIBC_2.28 GLIBC_2.29 GLIBC_2.32 GLIBC_2.33 GLIBC_2.34", "GLIBC_2.35 GLIBC_2.36 GLIBC_2.38 GLIBC_2.39", "GLIBCXX_3.4.29 GLIBCXX_3.4.30 GLIBCXX_3.4.32", "GLIBCXX not found", "glibc not found", "update glibc", "glibc on alpine", "musl instead of glibc"]
related: [errors/loading-shared-libraries, commands/ldd, errors/bad-interpreter, errors/unmet-dependencies, howto/which-linux-is-this]
exercises: []
---

## What it means

```
$ ./shopctl
./shopctl: /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.38' not found (required by ./shopctl)
```

glibc is a library that nearly every program on Linux needs: the file `libc.so.6`. You have this file, but it's too old. The program was built
on a system with glibc 2.38 or newer, and asks for something that came with this version.

It works only in one direction. Programs that were built on an old system run on newer ones. The other way round, you see this message.

## Compare the versions

```
$ ldd --version | head -n 1
ldd (Ubuntu GLIBC 2.35-0ubuntu3.19) 2.35
```

This Ubuntu 22.04 has 2.35, the program needs 2.38. If the message has several lines, the highest number counts. You can also ask the program
itself, with `objdump` from the package `binutils`:

```sh
objdump -T ./shopctl | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -n 1
```

Each release of a system keeps the version that it was made with:

| System | glibc |
|---|---|
| Red Hat 8, Rocky 8, Alma 8 | 2.28 |
| Debian 11, Ubuntu 20.04 | 2.31 |
| Red Hat 9, Amazon Linux 2023 | 2.34 |
| Ubuntu 22.04 | 2.35 |
| Debian 12 | 2.36 |
| Ubuntu 24.04, Red Hat 10 | 2.39 |
| Debian 13 | 2.41 |
| Ubuntu 26.04 | 2.43 |

## Four ways out

**1. Get a build for your system.** Look first whether your package manager has the program. That one always fits. On a download page, take the file
for your release, or one with `static` or `musl` in its name. Those usually bring everything along and run with any glibc.

**2. Run it in a container** of a newer system. Yours stays as it is:

```sh
docker run --rm -it -v "$PWD":/work -w /work ubuntu:24.04 ./shopctl
```

**3. Build it on the older system**, if it's your own program or you have the source. Not on your new laptop, but where it will run, or in a
container of the oldest system that it should run on:

```sh
docker run --rm -it -v "$PWD":/src -w /src ubuntu:22.04 bash
# in the container:
apt-get update && apt-get install -y build-essential && make
```

In a Dockerfile with two stages, both need the same base. Building in an image with Debian 13 and copying the result into one with Debian 12
gives exactly this message.

**4. Upgrade the system.** With Debian 11 and Ubuntu 20.04, that's due in any case: they no longer get the usual updates.

## Don't replace libc.so.6

Don't copy a newer `libc.so.6` over yours, and don't install the package `libc6` of a newer release. `ls`, `cp`, `sudo`, `bash` and the login
use this file too. If it doesn't fit the rest of the system, none of them starts any more, and you have no command left to undo it. The way back
is a rescue disk.

No update brings a newer version either. `sudo apt upgrade` repairs mistakes in your glibc, but the version stays the same for the whole life
of a release.

## GLIBCXX: the same for C++

```
./ninja: /lib/x86_64-linux-gnu/libstdc++.so.6: version `GLIBCXX_3.4.32' not found (required by ./ninja)
```

This is the library of C++ programs. It has its own numbers, and the same ways out. Look at the path in the message. If it isn't in `/lib`
or `/usr/lib`, but in a folder of Conda or of another program, an old copy there is used instead of the one of your system. Update it there.

## On Alpine Linux

Alpine has no glibc at all, but another library, musl. This practice machine is one:

```run
ldd --version 2>&1 | head -n 2
```

```output
musl libc (i386)
Version 1.2.5
```

A program made for Ubuntu or Debian doesn't complain about a version there. It isn't found, although the file is there. The first
line is from `sh`, the second from Bash, the third from Docker when a container should start with this program:

```
/bin/sh: ./shopctl: not found
bash: ./shopctl: cannot execute: required file not found
exec /usr/local/bin/shopctl: no such file or directory
```

The missing file is the loader of glibc, see [bad interpreter](/errors/bad-interpreter/). Use Alpine's own package, or a build for musl. In a
Dockerfile, an image based on Debian is often the shortest way, such as `node:24-slim` instead of `node:24-alpine`. For small programs,
`apk add gcompat` can be enough: it imitates the most common parts of glibc.

## Usual mistakes

- **Copying `node_modules` or a Python `venv`** from a new machine to an old one. Some packages in them contain programs that were built for the first.
  Run `npm ci` or `pip install` on the machine itself.
- **Building on `ubuntu-latest`** in GitHub Actions for an older server. The name moves on to a new release every two years. Let the
  job run in a container of the release that you need: `container: ubuntu:22.04`.
- **`LD_LIBRARY_PATH` with a folder that contains another `libc.so.6`.** Then every command in this terminal takes it, and most of them crash.
