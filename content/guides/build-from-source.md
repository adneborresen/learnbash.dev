---
title: "Build and install a program from source"
description: "Compile a program yourself with configure, make and make install: what to try first, the packages you need, where the files go, and how to remove them."
category: Work on servers
keywords: [compile from source linux, install from source, configure make make install, install tar.gz linux, build-essential, "no acceptable C compiler found in $PATH", "fatal error: No such file or directory", /usr/local, ldconfig, uninstall make install, cmake install, newer version than apt]
related: [guides/package-managers, commands/make, errors/loading-shared-libraries, commands/tar, commands/sha256sum, guides/where-commands-come-from, commands/apt, commands/ldd]
exercises: [is-it-intact, look-before-you-unpack, find-your-own-commands]
---

Many programs come as source code: text that has to be translated (*compiled*) into a program for your machine. Often it goes like this:

```sh
tar -xzf hello-2.10.tar.gz && cd hello-2.10
./configure --prefix=/usr/local
make
sudo make install
```

This guide does it with GNU hello, a small program made for practising, and shows what to do when a step fails. (The practice machine on this
site has no compiler. We ran everything on Ubuntu 24.04. The commands for Fedora and Alpine come from their documentation.)

## First: is there an easier way?

What you compile yourself gets no updates, not even when a security hole is found. You have to notice and build it again. So look first:

1. **The package manager.** `apt-cache policy hello` on Debian and Ubuntu, `dnf info hello` on Fedora, `apk policy hello` on Alpine. An
   "old" version is often good enough, and has [the security fixes](/guides/package-managers/) of newer ones.
   For Node.js and Python, there are [simpler ways](/howto/newer-version-of-a-program/).
2. **Backports.** Debian and Ubuntu have newer versions of some packages. `apt-cache policy cockpit` lists all of them, and you have to ask for the
   new one: `sudo apt install -t noble-backports cockpit`. On Debian, you first add the address of the backports. Ubuntu's security team
   doesn't look after them, only volunteers do.
3. **The project's own package or finished program**, often on its download page or under "Releases" on GitHub. Take the one for your system and
   processor (`uname -m`), and put a single file into place with `sudo install -m 755 hello /usr/local/bin/`.
4. **A container**, if it's a service: see [Docker](/guides/docker-basics/).

Building it yourself is right if none of these has the version or the option that you need.

## 1. The tools

| System | Compiler and make | Everything a certain program needs |
|---|---|---|
| Debian, Ubuntu | `sudo apt install build-essential` | `sudo apt build-dep tmux` |
| Fedora, Red Hat | `sudo dnf install gcc gcc-c++ make` | `sudo dnf builddep tmux` |
| Alpine | `sudo apk add build-base` | |

The last column helps if your system has the program in an older version: it installs what was needed to build that one. If `apt` answers `You must
put some 'deb-src' URIs in your sources.list`, change `Types: deb` to `Types: deb deb-src` in `/etc/apt/sources.list.d/ubuntu.sources` (on Ubuntu),
and run `sudo apt update`. Red Hat needs `sudo dnf install 'dnf-command(builddep)'` first.

## 2. Download, check, unpack

Take the archive from the project's own website: you're going to run its code, and the last step even runs it as root. Don't build as root.
Your home folder is the right place.

```sh
mkdir -p ~/src && cd ~/src
curl -fLO https://ftp.gnu.org/gnu/hello/hello-2.10.tar.gz
```

The project's page often names a *checksum*, a number calculated from the whole file. Compare it:

```
$ echo '31e066137a962676e89f69d1b65382de95a7ef7d914b8cb956f41ea72e0f516b  hello-2.10.tar.gz' | sha256sum -c
hello-2.10.tar.gz: OK
```

`FAILED` means that you have another file: a broken download, a web page with an error message, or something worse. Don't go on with it. GNU has
signatures (`.sig`) instead of checksums. [`gpg --verify`](/commands/gpg/) checks them. (Our copy came from Ubuntu's servers, which keep the
original archive of each program, and its checksum: `apt-cache showsrc hello`.)

```
$ tar -tzf hello-2.10.tar.gz | head -n 3
hello-2.10/
hello-2.10/COPYING
hello-2.10/tests/
$ tar -xzf hello-2.10.tar.gz
$ cd hello-2.10
```

`-t` only lists what's inside. Everything is in one folder, as it should be. Then read `README` and `INSTALL`: they name what the program needs.

## 3. Where should it go?

`--prefix` is the folder that the files are put into. Decide now, because it's built into the program:

| Prefix | For | Remove it with |
|---|---|---|
| `/usr/local` (the usual one) | all users, needs `sudo` for the last step | `sudo make uninstall`, if the project has it |
| `"$HOME/.local"` | only you, no `sudo` at all | `make uninstall` |
| `/opt/hello-2.10` | all users, everything in one folder | `sudo rm -r /opt/hello-2.10` |

**Never use `--prefix=/usr`.** That's where the package manager has its files. You would overwrite them, and the next update would overwrite yours.

## 4. configure, make, install

```
$ ./configure --prefix=/usr/local
checking for a BSD-compatible install... /usr/bin/install -c
…
config.status: creating Makefile
$ make -j"$(nproc)"
…
$ ./hello
Hello, world!
```

`configure` looks at your system and writes a `Makefile`. `./configure --help` lists what you can switch on and off. `make` compiles, and
`-j"$(nproc)"` uses all processors for it. So far, nothing outside this folder has changed. Many projects have tests: `make check`.

See what would be installed before you do it. `DESTDIR` puts everything into another folder, only to look at. Type this **without `sudo`**: a
project that doesn't know `DESTDIR` ignores it and installs for real. As an ordinary user, you only get `Permission denied` then.

```
$ make DESTDIR=/tmp/look install
$ find /tmp/look -type f | grep -v locale
/tmp/look/usr/local/share/man/man1/hello.1
/tmp/look/usr/local/share/info/hello.info
/tmp/look/usr/local/bin/hello
```

Then the real thing. Only this step needs root:

```
$ sudo make install
$ type -a hello
hello is /usr/local/bin/hello
```

**Keep the folder**, or at least a note of the version and the options for `configure`. You need them to remove the program again.

## If it isn't found, or the wrong one starts

- **`/usr/local/bin` comes before `/usr/bin` in `PATH`**, the list of folders with programs. So your version wins over the one from the package.
  `type -a hello` shows both. If the old one still starts, type `hash -r`: Bash remembers [where a program was](/guides/where-commands-come-from/).
- **Only `sudo hello` isn't found?** On some systems, such as Red Hat 9, `sudo` doesn't look in `/usr/local/bin`. Type the whole path.
- **`~/.local/bin`** isn't always in `PATH`. Ubuntu adds it when you log in, if the folder is there by then. So log out and in again.
- **A program in `/opt`** needs a link: `sudo ln -s /opt/hello-2.10/bin/hello /usr/local/bin/`.
- **A library isn't found.** That's code that several programs share. Some projects put one into `/usr/local/lib`. Here it's GNU recutils:

```
$ recsel --version
recsel: error while loading shared libraries: librec.so.1: cannot open shared object file: No such file or directory
$ sudo ldconfig
$ recsel --version | head -n 1
recsel (GNU recutils) 1.9
```

`ldconfig` renews the system's list of libraries. On Fedora and Red Hat, that isn't enough: they don't look in `/usr/local/lib`. How to add it is
on the page [error while loading shared libraries](/errors/loading-shared-libraries/#a-library-that-you-installed-by-hand).

## Remove it again

```sh
cd ~/src/hello-2.10
sudo make uninstall
```

This only works in the configured folder, and only if the project has thought of it. `No rule to make target 'uninstall'` means that it hasn't. Then
the list from `DESTDIR` above tells you what to delete. In `/opt`, delete the folder and the link.

A new version is built in the same way in its own folder. Remove the old one first, so that no old files stay behind.

## No configure? Other ways to build

| You see | Build and install into `~/.local` | Remove |
|---|---|---|
| `configure` | `./configure --prefix="$HOME/.local" && make && make install` | `make uninstall` |
| `configure.ac`, `autogen.sh` | `./autogen.sh` or `autoreconf -fi` first (packages `autoconf`, `automake`, `libtool`). That makes `configure` | |
| only a `Makefile` | `make`, then often `make install PREFIX="$HOME/.local"`. Read the file first | |
| `CMakeLists.txt` | `cmake -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOME/.local"`, `cmake --build build`, `cmake --install build` | the files in `build/install_manifest.txt` |
| `meson.build` | `meson setup build --buildtype=release --prefix="$HOME/.local"`, `meson compile -C build`, `meson install -C build` | `ninja -C build uninstall` |
| `Cargo.toml` (Rust) | `cargo install --path . --root ~/.local` | `cargo uninstall --root ~/.local NAME` |
| `go.mod` (Go) | `go install .` puts it into `~/go/bin`, which isn't in `PATH` by itself | delete the file |

For all users, leave out the prefix in the lines with `cmake` and `meson`, and put `sudo` in front of the last step.

## When it fails

Read the **first** error, not the last one. After `configure`, the details are in `config.log`.

| Message | What's missing |
|---|---|
| `configure: error: no acceptable C compiler found in $PATH` | The compiler. Install the tools from step 1 |
| `configure: error: C compiler cannot create executables` | Often only `gcc` was installed, without the files of the C library (`cannot find Scrt1.o` in `config.log`). `build-essential` has both |
| `make: command not found` | The same package |
| `./configure: No such file or directory` | You're in the wrong folder, or have the code from Git. See the table above |
| `configure: error: "libevent not found"` | A library with its header files |
| `fatal error: readline/readline.h: No such file or directory` | The same: a *header*, a file that describes a library for the compiler |
| `/usr/bin/mkdir: cannot create directory '/usr/local/share/locale': Permission denied` | `sudo` in front of `make install`, or a prefix in your home folder |

For a missing header or library, the library itself isn't enough. You need its **development package**: `libreadline-dev` on Debian and Ubuntu,
`readline-devel` on Fedora, `readline-dev` on Alpine. Ask for the file if you can't guess the name:

```
$ sudo apt install apt-file && sudo apt-file update
$ apt-file search readline/readline.h
libreadline-dev: /usr/include/readline/readline.h
```

On Fedora, it's `dnf provides '*/readline/readline.h'`. Then start `./configure` again.
