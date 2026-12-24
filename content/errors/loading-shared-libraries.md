---
title: "error while loading shared libraries"
description: "The program is there, but a library that it needs isn't. How to find out which package has it, and what to do if none does."
category: Running commands
keywords: ["cannot open shared object file", "error loading shared library", "wrong ELF class", "ImportError: libGL.so.1", "libssl.so.1.1", "library not found linux", "install missing library", "undefined symbol", "Library not loaded", "symbol lookup error", "ldconfig usr local lib"]
related: [commands/ldd, errors/glibc-not-found, errors/unable-to-locate-package, guides/package-managers, syntax/environment-variables]
exercises: []
setup: |
  mkdir -p /opt/onig
  mv /usr/lib/libonig.so.5* /opt/onig/
---

## What it means

```
$ ./shopctl
./shopctl: error while loading shared libraries: libjq.so.1: cannot open shared object file: No such file or directory
```

Programs share a part of their code: it's in libraries, files with `.so` in their names. When a program starts, the system looks for the ones it
needs. Here it didn't find `libjq.so.1`. So "No such file" isn't about `shopctl`. The name of the missing file is after `shared libraries:`.

## Which ones are missing?

The message only names the first. `ldd` lists all of them:

```
$ ldd ./shopctl
	linux-vdso.so.1 (0x00007f2890c5d000)
	libjq.so.1 => not found
	libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007f2890a37000)
	/lib64/ld-linux-x86-64.so.2 (0x00007f2890c5f000)
```

Don't use [`ldd`](/commands/ldd/) for a program that you don't trust: it may run a part of it. `objdump -p ./shopctl | grep NEEDED` only reads
the file.

## Which package has it?

Ask for the name of the file:

```sh
apt-file search libjq.so.1        # Debian, Ubuntu
dnf provides '*/libjq.so.1'       # Fedora, Red Hat
apk search -e so:libjq.so.1       # Alpine
pacman -F libjq.so.1              # Arch
```

`apt-file` has to be installed first, and gets its list with `sudo apt-file update`; for `pacman`, it's `sudo pacman -Fy`. `apt-file` answers
`libjq1: /usr/lib/x86_64-linux-gnu/libjq.so.1`. The package is in front of the colon, so install it with `sudo apt install libjq1`.

On Debian and Ubuntu, you can often guess, because the number comes right after the name. These are often missing on servers and in containers,
for example when a program opens pictures or starts a browser:

| Missing | Package on Ubuntu 24.04 |
|---|---|
| `libGL.so.1` | `libgl1` |
| `libgthread-2.0.so.0` | `libglib2.0-0t64` |
| `libnss3.so` | `libnss3` |
| `libasound.so.2` | `libasound2t64` |
| `libpq.so.5` | `libpq5` |

Older releases don't have the `t64` at the end. If the program came as a `.deb`, install it with `sudo apt install ./NAME.deb` and not with
`dpkg -i`: `apt` fetches the libraries too.

## No package has it

```
./shopctl: error while loading shared libraries: libssl.so.1.1: cannot open shared object file: No such file or directory
```

The number after `.so` is the version. Ubuntu 24.04 has `libssl.so.3`, and `apt-file` finds nothing for 1.1: the program was built for an older
release. Get a newer version of it, or the build for your system. If there's none, run it in a container with the older release:

```sh
docker run --rm -it -v "$PWD":/work -w /work ubuntu:20.04 bash
# in the container:
apt-get update && apt-get install -y libssl1.1
```

Don't make a link with the missing name to the version that you have. Another number means that the two don't fit each other. At best, the
program refuses it:

```
./shopctl: /lib/x86_64-linux-gnu/libssl.so.1.1: version `OPENSSL_1_1_1' not found (required by ./shopctl)
```

At worst, it starts, and crashes later or calculates wrong results.

## A library that you installed by hand

After [`make install`](/guides/build-from-source/), it's usually in `/usr/local/lib`. The system keeps a list of all libraries. Until you renew it, the new one isn't found:

```sh
sudo ldconfig
ldconfig -p | grep libshop
```

The answer is a line such as `libshop.so.1 (libc6,x86-64) => /usr/local/lib/libshop.so.1`. If there's none, `ldconfig` doesn't look in that folder.
Fedora and Red Hat leave out `/usr/local/lib`, and no system knows a folder of your own, such as `/opt/shop/lib`. Add it:

```sh
echo /opt/shop/lib | sudo tee /etc/ld.so.conf.d/shop.conf
sudo ldconfig
```

## Only for a test: LD_LIBRARY_PATH

On this practice machine, `jq` misses a library. It runs Alpine Linux, which says it in other words. First comes the missing file, then what
the program can't do without it:

```run
jq --version
```

```output
Error loading shared library libonig.so.5: No such file or directory (needed by /usr/bin/jq)
...
Error relocating /usr/bin/jq: onig_set_parse_depth_limit: symbol not found
```

Perhaps it's somewhere else on the disk:

```run
find /usr /opt -name libonig.so.5
```

```output
/opt/onig/libonig.so.5
```

The variable `LD_LIBRARY_PATH` names more folders to look in. In front of a command, it counts only for this one:

```run
LD_LIBRARY_PATH=/opt/onig jq --version
```

```output
jq-1…
```

In the long run, install the package or use `ldconfig` as above. Don't put the variable into your `.bashrc`: it counts for all programs then, and
one of them may find a library there that it can't use. It doesn't reach a program that you start with `sudo` either.

## Usual mistakes

- **Downloading a single `.so` file from some website.** You can't know what's in it, and it gets no updates.
- **A 32-bit program on a 64-bit system**, such as an older game. It needs its own libraries: `sudo dpkg --add-architecture i386`, `sudo apt update`,
  then the package with `:i386` at the end, such as `libstdc++6:i386`. `wrong ELF class` means that it found one of the other kind.
- **`symbol lookup error: … undefined symbol`**: the library is there, but in another version than the program needs. `ldd` shows from which folder
  it comes. Often it's an old copy in `/usr/local/lib`, or `LD_LIBRARY_PATH` leads there.
- **A Mac says `Library not loaded`**, mostly after `brew upgrade` has removed an old version. `brew reinstall NAME` repairs the program that
  complains.
