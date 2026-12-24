---
title: sftp
description: Opens a session to look around on another machine and copy files in both directions over SSH.
category: Network
keywords: [ftp over ssh, file transfer, upload files, download files, secure ftp, put and get]
usage: sftp [OPTION]... [USER@]HOST[:PATH]
options:
  - flags: ["-P"]
    arg: PORT
    text: Connect to this port instead of 22; a capital P, unlike ssh.
  - flags: ["-i"]
    arg: KEYFILE
    text: Log in with this private key.
  - flags: ["-b"]
    arg: FILE
    text: Run the commands in this file and stop at the first error; - reads them from the input.
  - flags: ["-r"]
    text: Copy folders with everything in them.
  - flags: ["-p"]
    text: Keep the files' times and permissions.
  - flags: ["-C"]
    text: Compress the data on its way, for slow connections.
related: [commands/scp, commands/ssh, commands/rsync, guides/ssh-keys]
exercises: []
setup: |
  start_ssh_server
  host_names files01
  mkdir -p .ssh /srv/exchange
  ssh-keygen -q -t ed25519 -N '' -C learner -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/files01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/*
  echo 'lamp;12' > /srv/exchange/stock.csv
  echo 'lamp;2' > orders.csv
  chown -R learner: /srv/exchange
---

## A session

```sh
sftp ada@files01.example.com
```

```
Connected to files01.example.com.
sftp> cd /srv/exchange
sftp> ls
stock.csv
sftp> get stock.csv
Fetching /srv/exchange/stock.csv to stock.csv
sftp> put orders.csv
Uploading orders.csv to /srv/exchange/orders.csv
sftp> exit
```

The commands work on the other machine. The same ones with an `l` in front work on yours:

| Command | Does |
|---|---|
| `ls`, `cd`, `pwd` | look around over there |
| `lls`, `lcd`, `lpwd` | the same on your own machine |
| `get FILE` | copy a file to you |
| `put FILE` | copy a file over there |
| `get -r FOLDER`, `put -r FOLDER` | whole folders |
| `reget FILE`, `reput FILE` | continue a copy that broke off |
| `mkdir`, `rename`, `rm` | tidy up over there |
| `exit` | end the session |

Tab completes names, on both sides.

## One file, without a session

With a path after the colon, `sftp` copies that file and ends. `files01` is this practice machine under
a second name:

```run
sftp -q files01:/srv/exchange/stock.csv
cat stock.csv
```

```output
...
lamp;12
```

## In scripts

`-b -` reads the commands from the input. It never asks for a password, so it needs a key, and it stops
at the first command that fails:

```run
sftp -b - files01 <<'EOF'
cd /srv/exchange
put orders.csv
ls
EOF
```

```output
sftp> cd /srv/exchange
sftp> put orders.csv
sftp> ls
orders.csv   stock.csv
```

A `-` in front of a command (`-rm old.csv`) means that it may fail.

## sftp, scp or rsync?

Use `sftp` to look around first, or when the other side allows nothing else: some companies give out
accounts that only accept file transfers. For one known file, `scp` is shorter. For folders you copy
again and again, use `rsync`.

`sftp` has nothing to do with the old, unencrypted FTP, except for the names of its commands. It uses
the same server, port 22 and keys as `ssh`.

## Usual mistakes

- **Looking for `cat`, `less` or `find`.** `sftp` has only its own few commands; `help` lists them all.
  Use `ssh` for everything else.
- **The file isn't where you expect it.** `get` saves in the folder where you started `sftp`. `lpwd`
  shows it.
- **`put` replaces files** over there without a question.
- **"Received message too long"**: a line in the server's `.bashrc` prints something. Only print there
  when the shell is interactive.
