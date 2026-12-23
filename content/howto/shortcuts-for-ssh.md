---
title: How do I make a shortcut for an SSH server?
description: "Give servers short names in ~/.ssh/config, with user, port and key, so that ssh shop is enough, also for scp, rsync and Git."
category: Network
keywords: [ssh config file, ssh alias, ~/.ssh/config, ssh without typing user and port, identityfile, proxyjump, jump host, bastion, serveraliveinterval, ssh keeps disconnecting, two github accounts, ssh -G]
related: [guides/ssh-keys, commands/ssh, commands/scp, commands/rsync, errors/permission-denied-publickey]
exercises: [a-name-for-the-server]
setup: |
  host_names web01.example.com
  mkdir -p -m 700 .ssh
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f .ssh/shop
  cp .ssh/shop.pub .ssh/authorized_keys
  chmod 600 .ssh/authorized_keys
  start_ssh_server
  sleep 1
  sed 's/^/web01.example.com /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  printf '1001,lamp\n1002,desk\n' > orders.csv
---

Put the server into the file `~/.ssh/config` on your own computer:

```run
cat >> ~/.ssh/config <<'END'
Host shop
  HostName web01.example.com
  User learner
  Port 22
  IdentityFile ~/.ssh/shop
END
chmod 600 ~/.ssh/config
```

If there's no folder `~/.ssh` yet, create it first: `mkdir -m 700 ~/.ssh`.

From now on, two words are enough instead of `ssh -i ~/.ssh/shop -p 22 learner@web01.example.com`:

```run
ssh shop hostname
```

```output
learnbash
```

`Host` is the name you want to type, and the lines below are for this name only. Leave out what's normal anyway: `Port` if
it's 22, `User` if you're called the same there. On this page, the server is another name for the practice machine.

If you don't have a key yet, first [create one](/guides/ssh-keys/). The file never contains a password.

## It works for other programs too

`scp`, `sftp`, `rsync` and Git all use `ssh`, so they know the name as well:

```run
scp -q orders.csv shop:copy.csv
rsync -a orders.csv shop:backup/
ls
```

```output
backup  copy.csv  orders.csv
```

## Useful lines

A complete file, with a server you can only reach through another one:

```
Host shop
  HostName web01.example.com
  User ada
  IdentityFile ~/.ssh/shop

Host db
  HostName 10.0.0.5
  User ada
  IdentityFile ~/.ssh/shop
  ProxyJump shop

Host *
  ServerAliveInterval 60
```

- **`ProxyJump`** connects to `shop` first and goes on from there. You type `ssh db`, and your key stays on your computer.
- **`ServerAliveInterval 60`** sends a sign of life every minute, so that a router doesn't cut a quiet connection.
- **`Host *`** is for all servers. Put it at the end: for each setting, the first value found counts. Only `IdentityFile`
  adds up, and all the keys are tried. Patterns such as `Host *.example.com` work too.
- **`IdentitiesOnly yes`** offers only the key you've named. It helps against
  [`Too many authentication failures`](/errors/too-many-authentication-failures/).

## Two accounts at GitHub

Invent a second name for the same server, with another key:

```
Host github-work
  HostName github.com
  User git
  IdentityFile ~/.ssh/work
  IdentitiesOnly yes
```

Then use it in the address: `git clone git@github-work:shop/website.git`.

## What applies in the end?

`ssh -G` connects to nothing. It prints all settings for a name, also those you didn't write down:

```run
ssh -G shop | grep -E '^(hostname|user|port|identityfile) '
```

```output
user learner
hostname web01.example.com
port 22
identityfile ~/.ssh/shop
```

If a line isn't what you expect, an earlier entry in the file has set it, or the name in `Host` is spelled differently.

## Usual mistakes

- **`Bad owner or permissions on ~/.ssh/config`**: others can write to the file, and `ssh` refuses to use it.
  `chmod 600` repairs it:

```run
chmod 666 ~/.ssh/config
ssh shop hostname
chmod 600 ~/.ssh/config
```

```output
Bad owner or permissions on /home/learner/.ssh/config
```

- **`Could not resolve hostname shop`**: there's a typing error in the `Host` line, or you're another user, for example with
  `sudo`. `sudo ssh shop` reads the file of root.
- **`ping shop`** doesn't know the name. The file is only for `ssh` and the programs that use it. For everything else
  there's `/etc/hosts`.
- **On Windows**, Notepad likes to save the file as `config.txt`, and then `ssh` doesn't find it.
