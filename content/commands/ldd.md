---
title: ldd
description: "Lists the shared libraries a program needs, and shows which of them are missing on this machine."
category: Disk and system
keywords: [shared library, missing library, "error while loading shared libraries", cannot open shared object file, "so file not found", dependencies of a program, GLIBC not found, musl, no such file or directory but file exists, required file not found]
usage: ldd [OPTION]... FILE...
options:
  - flags: ["-v", "--verbose"]
    text: "Also show which versions of each library are needed. This is an option of Debian, Ubuntu and Fedora; Alpine's version doesn't have it."
related: [errors/loading-shared-libraries, errors/glibc-not-found, errors/bad-interpreter, errors/cannot-execute-binary-file, commands/file, commands/chroot]
exercises: []
setup: |
  sed 's|libonig.so.5|libonig.so.4|g' /usr/bin/jq > stock-report
  sed 's|/lib/ld-musl-i386.so.1|/lib/ld-linux.so.2\x00\x00\x00\x00|g' /usr/bin/jq > price-check
  chmod +x stock-report price-check
---

## Which libraries does a program need?

Most programs don't contain everything they need. They share code with others, in files such as `libssl.so.3`,
called *shared libraries*. `ldd` lists them, and where each was found:

```run
ldd /usr/bin/jq
```

```output
...
	libjq.so.1 => /usr/lib/libjq.so.1 (0x…)
	libonig.so.5 => /usr/lib/libonig.so.5 (0x…)
...
```

The name before the arrow is what the program asks for, the path after it is what it gets. The numbers in
brackets are places in memory, and you can ignore them. `ldd` wants the path of a file: `ldd jq` says that there's
no such file. If you know only the command, write `ldd "$(which jq)"`.

## A library is missing

```run
./stock-report prices.json
```

```output
Error loading shared library libonig.so.4: No such file or directory (needed by ./stock-report)
```

On Debian, Ubuntu and Fedora, [the same problem](/errors/loading-shared-libraries/) looks like this:

```
./print-label: error while loading shared libraries: liblabel.so.2: cannot open shared object file: No such file or directory
```

There, only the first library that can't be found is named. `ldd` shows all of them at once:

```sh
ldd ./print-label | grep 'not found'
```

```
	liblabel.so.2 => not found
```

What to do depends on why it's missing:

- **It was never installed.** Find the package that contains it: `apt-file search libonig.so.5` on Debian and
  Ubuntu, `dnf provides '*/libonig.so.5'` on Fedora, `apk search -e so:libonig.so.5` on Alpine.
- **There's another version.** The number at the end counts: `libonig.so.5` can't replace `libonig.so.4`. The
  program was made for an older or a newer system. Install it from your own system's packages, or get a build
  for your release. Don't make a link from one name to the other: the program may crash later, or calculate
  something wrong.
- **It's there, but in an unusual folder.** Try it with `LD_LIBRARY_PATH=/opt/labels/lib ./print-label`.

The page about [the message](/errors/loading-shared-libraries/) goes through these step by step.

## "No such file or directory", but the file is there

```run
ls price-check
./price-check
```

```output
price-check
-bash: ./price-check: cannot execute: required file not found
```

Before version 5.2, Bash says `No such file or directory` here, for example on Ubuntu 22.04. `sh` says `not found`.
What's missing isn't the program, but a second one that starts it and loads its libraries, the *loader*. Its path
is inside the file:

```run
grep -a -o '/lib[a-z0-9/]*/ld-[a-z0-9._-]*' price-check /usr/bin/jq
```

```output
price-check:/lib/ld-linux.so.2
/usr/bin/jq:/lib/ld-musl-i386.so.1
```

If that file doesn't exist on your machine, the program was made for another system:

| Loader | Made for |
|---|---|
| `/lib64/ld-linux-x86-64.so.2` | most Linux systems, 64-bit |
| `/lib/ld-linux-aarch64.so.1` | the same on ARM |
| `/lib/ld-linux.so.2` | the same, 32-bit |
| `/lib/ld-musl-x86_64.so.1` | Alpine Linux and others with the C library musl |

The most common case is a program for Debian or Ubuntu in a container with Alpine. Get the version for Alpine or
`musl`, or use an image based on Debian. For a 32-bit program on a 64-bit Ubuntu, install `libc6-i386`.

`ldd` uses the loader of your own system instead, so its answer is misleading. On Ubuntu, it says
`libc.musl-x86_64.so.1 => not found` for a program made for Alpine. On Alpine, a program made for Ubuntu gives many
lines with `symbol not found`. [`file price-check`](/commands/file/) prints the right loader too, after the word
`interpreter`.

If the file is for another kind of processor, the message is usually
[`cannot execute binary file: Exec format error`](/errors/cannot-execute-binary-file/).

## The library is there, but too old

```
./tar: /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.43' not found (required by ./tar)
```

The program was built on a newer system than yours. Here, one from Ubuntu 26.04 was started on 24.04, which has
version 2.39. `ldd --version` shows yours. Don't try to replace this library: nearly every program on the
machine uses it. [What to do instead](/errors/glibc-not-found/).

## Not a dynamic executable

```run
ldd /usr/bin/ldd
```

```output
/lib/ld-musl-i386.so.1: /usr/bin/ldd: Not a valid dynamic program
```

Debian, Ubuntu and Fedora say `not a dynamic executable`. The file is a script, as here, or it's for another kind
of processor. Or the program is *static* (then `ldd` may also say `statically linked`): it brings everything along
and needs no libraries, like many written in Go.

## Usual mistakes

- **`ldd` on a file that you don't trust.** Some versions start the program in order to look at it. To only read
  the file, use `objdump -p FILE | grep NEEDED`, from the package `binutils`. It shows the names, but not whether
  they're there.
- **`ldd` finds everything, but the service doesn't start.** The service may run with other settings, for
  example without your `LD_LIBRARY_PATH`.
- **Copying only the program into a container.** Its libraries stay behind. Run `ldd` inside the container to
  see what's missing.
- **A Mac has no `ldd`.** Use `otool -L FILE`.
