---
title: scp
description: Copies files between your machine and another one over SSH.
category: Network
keywords: [copy file to server, copy from server, upload file, download from server, transfer files, secure copy, copy files over ssh, copy file over ssh, copy files ssh, scp port, ssh copy file, rsync vs scp, scp vs rsync]
usage: scp [OPTION]... SOURCE... DESTINATION
options:
  - flags: ["-r"]
    text: Copy folders with everything in them.
  - flags: ["-P"]
    arg: PORT
    text: Connect to this port instead of 22; a capital P, unlike ssh.
  - flags: ["-i"]
    arg: KEYFILE
    text: Log in with this private key.
  - flags: ["-p"]
    text: Keep the files' times and permissions.
  - flags: ["-C"]
    text: Compress the data on its way, for slow connections.
  - flags: ["-q"]
    text: Show no progress.
  - flags: ["-l"]
    arg: LIMIT
    text: Use at most this many kilobits per second.
  - flags: ["-J"]
    arg: HOST
    text: Connect through this machine first (a jump host).
  - flags: ["-o"]
    arg: OPTION
    text: Set any option of the SSH settings file, such as ConnectTimeout=5.
  - flags: ["-O"]
    text: Use the old scp protocol, for servers and devices without SFTP.
  - flags: ["-v"]
    text: Show what happens during the connection, to find out why it fails.
related: [commands/ssh, commands/rsync, commands/sftp, commands/cp, guides/ssh-keys]
exercises: [copy-across]
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh /tmp/web /srv/reports
  ssh-keygen -q -t ed25519 -N '' -C learner -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/*
  mkdir -p site/css
  echo '<h1>Shop</h1>' > site/index.html
  echo 'h1 { color: navy }' > site/css/main.css
  echo '3 orders' > /srv/reports/today.txt
  chown learner: /tmp/web
---

## To the server

It works like `cp`, with a machine's name and a **colon** in front of a path:

```run
scp -q site/index.html web01:/tmp/web/
ls /tmp/web
```

```output
index.html
```

`web01` is this practice machine under a second name, so the copy can be seen with `ls`. With a real
server you'd write `scp index.html ada@web01.example.com:/srv/www/`. Without `-q`, `scp` shows the
progress of each file.

A path without a leading slash starts in your home folder there. After the colon alone, the file goes
right into it:

```sh
scp notes.txt ada@web01.example.com:
```

## From the server

The other way round: the server is the source, and `.` means "here".

```run
scp -q web01:/srv/reports/today.txt .
cat today.txt
```

```output
3 orders
```

## Whole folders

```run
scp -qr site web01:/tmp/web/
find /tmp/web -type f | sort
```

```output
/tmp/web/index.html
/tmp/web/site/css/main.css
/tmp/web/site/index.html
```

For folders `rsync` is usually better. It copies only what has changed, can continue after a broken
connection, and can show beforehand what it would do. `scp` copies everything each time.

## Where you may not write

You can only copy to places your user may write to on the server:

```run
scp -q site/index.html web01:/etc/
```

```output
scp: dest open "/etc/index.html": Permission denied
scp: failed to upload file site/index.html to /etc/
```

Copy to your home folder or `/tmp` first, then move it there with `sudo`:

```sh
scp shop.conf ada@web01.example.com:/tmp/
ssh -t ada@web01.example.com sudo mv /tmp/shop.conf /etc/shop/
```

After that the file still belongs to Ada. If that matters, change it with `chown`.

## Usual mistakes

- **A forgotten colon.** `scp report.txt web01` makes a local copy called `web01`, without an error.
- **`-p` instead of `-P`** for the port. In `ssh` it's a small letter, in `scp` a capital one.
- **"not a regular file"**: that's a folder. Add `-r`.
- **Existing files are replaced** without a question, on both sides.
- **`*` in a remote path.** Quote it, so that the server expands it and not your shell:
  `scp 'web01:/var/log/shop/*.log' .`
- **"Permission denied (publickey)"** is about logging in, not about the file. Try `ssh` to the same
  machine first.
