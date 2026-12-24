---
title: install
description: Copies files and sets their permissions and owner in the same step, as Makefiles and Dockerfiles do.
category: Files and folders
keywords: [copy with permissions, copy and chmod, set owner while copying, install script in /usr/local/bin, create folder with owner, make install, cp chown chmod in one command]
usage: install [OPTION]... SOURCE... DEST
options:
  - flags: ["-m", "--mode"]
    arg: MODE
    text: Give the copy these permissions, as in chmod. Without it, it gets 755.
  - flags: ["-o", "--owner"]
    arg: USER
    text: Make this user the owner of the copy. Only root can do that.
  - flags: ["-g", "--group"]
    arg: GROUP
    text: Give the copy to this group.
  - flags: ["-d", "--directory"]
    text: Create folders with these names, and all missing folders above them, instead of copying.
  - flags: ["-D"]
    text: Create the missing folders of the destination before copying.
  - flags: ["-t", "--target-directory"]
    arg: DIR
    text: Copy all files into this folder.
  - flags: ["-T", "--no-target-directory"]
    text: Take the destination as the copy's exact name, even if a folder with that name exists.
  - flags: ["-C", "--compare"]
    text: Do nothing if the destination already has the same contents, owner and permissions.
  - flags: ["-p", "--preserve-timestamps"]
    text: Keep the dates of the original.
  - flags: ["-b"]
    text: Keep an existing file by renaming it with a ~ at the end before it is replaced.
  - flags: ["-s", "--strip"]
    text: Remove the debugging information from a compiled program, which makes it smaller.
  - flags: ["-v", "--verbose"]
    text: Print the name of each file and folder that is created.
related: [commands/cp, commands/chmod, commands/chown, commands/mkdir, howto/write-a-file-with-sudo]
exercises: [permissions-in-numbers, change-the-owner, find-your-own-commands]
setup: |
  allow_sudo
  groupadd shop
  useradd -g shop -M -s /sbin/nologin shop
  printf '#!/bin/bash\necho "3 folders saved"\n' > backup.sh
  printf 'PORT=8080\n' > shop.conf
  printf 'DB_PASSWORD=example\n' > shop.env
---

## Put a script where everybody can run it

```run
ls -l backup.sh
sudo install backup.sh /usr/local/bin/backup
ls -l /usr/local/bin/backup
backup
```

```output
-rw-r--r-- 1 learner learner 35 … backup.sh
-rwxr-xr-x 1 root root 35 … /usr/local/bin/backup
3 folders saved
```

The original wasn't executable, the copy is, and it belongs to root because `sudo` made it. `install` doesn't look at the
permissions of the original. Every copy gets `755` (`rwxr-xr-x`), unless you say otherwise.

`install` copies files. It has nothing to do with installing packages. For those, use the
[package manager](/guides/package-managers/), for example `sudo apt install nginx`.

## Say who may read it

`-m` sets the permissions, `-o` the owner, `-g` the group:

```run
sudo install -m 640 -o root -g shop shop.env /etc/shop.env
ls -l /etc/shop.env
```

```output
-rw-r----- 1 root shop 20 … /etc/shop.env
```

With `cp`, `chown` and `chmod` that takes three commands, and for a moment everybody could read the password. `install` creates the
copy so that only its owner can read it, and opens it up at the end.

For a setting, a web page or any other file that isn't a program, always add `-m 644`.

## Create folders for a service

`-d` makes folders, with owner and permissions:

```run
sudo install -d -o shop -g shop -m 750 /srv/shop /srv/shop/uploads
sudo ls -ld /srv/shop /srv/shop/uploads
```

```output
drwxr-x--- 3 shop shop … /srv/shop
drwxr-x--- 2 shop shop … /srv/shop/uploads
```

Name every folder that needs the owner. Folders above that are missing are created as well, but they belong to root and get `755`.

`-D` creates the folders on the way to a file, like `mkdir -p` before `cp`:

```run
sudo install -v -D -m 644 shop.conf /etc/shop/conf.d/shop.conf
```

```output
install: creating directory '/etc/shop'
install: creating directory '/etc/shop/conf.d'
'shop.conf' -> '/etc/shop/conf.d/shop.conf'
```

## In a Makefile or a Dockerfile

`make install` usually runs lines like these. `DESTDIR` lets others put everything into another folder first, to build a package
from it:

```
PREFIX ?= /usr/local

install:
	install -D -m 755 backup.sh $(DESTDIR)$(PREFIX)/bin/backup
	install -D -m 644 backup.1 $(DESTDIR)$(PREFIX)/share/man/man1/backup.1
```

In a Dockerfile, one line prepares the folder that the program writes to:

```
RUN install -d -o app -g app -m 750 /data
```

For files from your project, `COPY --chown=app:app --chmod=640 shop.env /app/` does what `install` does.

## An empty file with the right owner

A program that isn't allowed to create files in `/var/log` needs its log prepared. `/dev/null` is the empty original:

```run
sudo install -m 640 -o shop -g shop /dev/null /var/log/shop.log
sudo ls -l /var/log/shop.log
```

```output
-rw-r----- 1 shop shop 0 … /var/log/shop.log
```

Do this only once. If the log exists already, this line replaces it with an empty one.

## Replace what is there

`install` overwrites without asking. `-b` keeps the old file:

```run
echo 'PORT=9090' > shop.conf
sudo install -b -m 644 shop.conf /etc/shop/conf.d/shop.conf
ls /etc/shop/conf.d
```

```output
shop.conf  shop.conf~
```

It removes the old file and writes a new one, so it also works for a program that is running at the moment. `cp` reports
[`Text file busy`](/errors/text-file-busy/) there. For the same reason, a symbolic link with this name is replaced by a file.

## Usual mistakes

- **Settings that are executable.** `-m` was missing, so the file got `755`.
- **`cannot change ownership of …: Operation not permitted`.** `-o` needs `sudo`. The copy is there all the same, but it's yours, and only
  you can read it.
- **`missing destination file operand after 'nginx'`.** You wanted the package manager: `sudo apt install nginx`.
- **`omitting directory 'reports'`.** `install` copies only files. For a folder with everything in it, use `cp -r` or `rsync`.
- **`cannot create regular file …: No such file or directory`.** The folder doesn't exist. Add `-D`.
- **`cannot create regular file 'conf.d/': Not a directory`** although you used `-D`. It takes the last part for the name of the file.
  Write that too, or name the folder with `-t`: `install -D -m 644 -t conf.d shop.conf`.
- **`install -d` on a folder that exists** changes its permissions too: without `-m` it becomes `755`, even if it was private.
- **On a Mac**, `-D` means something else. Create the folder with `install -d` first.
