---
title: "cannot execute binary file"
description: The program was made for another kind of computer, or a program was given to Bash as if it were a script.
category: Scripts
keywords: ["Exec format error", ENOEXEC, "wrong architecture", "arm64 x86_64", "exec user process caused: exec format error", "zsh: exec format error", "bad CPU type in executable", "/bin/bash: /bin/bash: cannot execute binary file"]
related: [commands/uname, commands/head, syntax/shebang, errors/bad-interpreter, errors/permission-denied]
exercises: [which-one-runs, save-your-commands]
setup: |
  printf '\177ELF\2\1\1\0\0\0\0\0\0\0\0\0\2\0\267\0\1\0\0\0' > shoptool
  head -c 4000 /dev/zero >> shoptool
  printf '<!DOCTYPE html>\n<title>Not found</title>\n' > installer
  printf 'echo "ready"\n' > start.sh
  chmod +x shoptool installer
---

## What it means

A binary file contains instructions for a processor instead of text. The system refused this one:

```run
./shoptool
```

```output
-bash: ./shoptool: cannot execute binary file: Exec format error
```

"Exec format error" means that it isn't a program in a form that this machine can run. Nearly always it
was made for another kind of processor or another operating system. On a Mac, the message is
`exec format error` or `bad CPU type in executable`.

## Compare the file with your machine

```run
uname -m
```

```output
i686
```

The common answers:

| `uname -m` | Downloads are called |
|---|---|
| `x86_64` | amd64, x64, x86-64 |
| `aarch64` or `arm64` | arm64, aarch64 |
| `armv7l` | armv7, armhf |
| `i686` | i386, x86, 32-bit |

`file` tells what a program was made for. (It isn't installed on this page's machine.)

```
$ file shoptool
shoptool: ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), statically linked
```

`ELF` is a program for Linux. `Mach-O` is one for a Mac, `PE32` one for Windows. Here the machine is an
`i686`, and the program is for ARM. Download the version for your machine. A Mac with an M processor, a
Raspberry Pi and some cloud servers are ARM, most other computers `x86_64`.

In a container, the message is often `exec user process caused: exec format error`: the image was built
on another kind of computer. Build it for the right one, for example with
`docker build --platform linux/amd64`.

## You gave a program to Bash

`bash FILE` reads the file as a script. A program isn't one:

```run
bash /bin/date +%Y
```

```output
/bin/date: /bin/date: cannot execute binary file
```

Leave out `bash`: a program is started by its name alone. The same goes for `source` and `.`:

```run
/bin/date +%Y
```

```output
20…
```

The same happens with `ssh server 'bash /usr/bin/uptime'`. In a container that already starts `bash` by
itself, one more `bash` gives `/bin/bash: /bin/bash: cannot execute binary file`: leave it out in
`docker run IMAGE bash`, or start with `docker run -it --entrypoint bash IMAGE`.

## The download is broken

Look at the size and at the beginning of the file. A program starts with `ELF` after one invisible
character:

```run
ls -l shoptool | cut -d ' ' -f 5
head -c 4 shoptool | cat -v
echo
```

```output
4024
^?ELF
```

A size of 0 or a few bytes, or a text at the beginning, shows that something else was downloaded. If the
start is a web page, Bash even tries to run it as a script:

```run
./installer
```

```output
./installer: line 1: syntax error near unexpected token `newline'
./installer: line 1: `<!DOCTYPE html>'
```

If the project publishes checksums, compare them with `sha256sum FILE`.

An archive isn't a program either. Files ending in `.tar.gz` or `.zip` have to be unpacked first.

## Usual mistakes

- **`chmod +x` as a remedy.** It only helps with `Permission denied`. It doesn't turn a file into a
  program.
- **Compiled on another computer.** A program that you built on your laptop may not run on the server.
  Build it there, or for its processor.
