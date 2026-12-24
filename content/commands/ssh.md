---
title: ssh
description: Logs in to another machine over an encrypted connection, or runs a command there.
category: Network
keywords: [connect to server, remote login, remote shell, run command on server, log in to server, port 22, ssh tunnel, port forwarding, ssh port forwarding, ssh run command, ssh tutorial]
usage: ssh [OPTION]... [USER@]HOST [COMMAND]
options:
  - flags: ["-p"]
    arg: PORT
    text: Connect to this port instead of 22.
  - flags: ["-i"]
    arg: KEYFILE
    text: Log in with this private key.
  - flags: ["-v"]
    text: Show what happens during the connection, to find out why it fails.
  - flags: ["-L"]
    arg: PORT:HOST:PORT
    text: Forward a port of your machine to a place that the server can reach.
  - flags: ["-N"]
    text: Run no command, only forward ports.
  - flags: ["-R"]
    arg: PORT:HOST:PORT
    text: Forward a port of the server to a place that your machine can reach.
  - flags: ["-D"]
    arg: PORT
    text: Make this port of your machine a SOCKS proxy, so that a browser can go through the server.
  - flags: ["-f"]
    text: Go to the background once you're logged in.
  - flags: ["-J"]
    arg: HOST
    text: Connect through this machine first (a jump host).
  - flags: ["-t"]
    text: Give the command a real terminal, for programs such as top, nano or sudo.
  - flags: ["-T"]
    text: Ask for no terminal; used to test a Git server.
  - flags: ["-n"]
    text: Read nothing from the input, for ssh in a loop or in the background.
  - flags: ["-A"]
    text: Let the server use the keys of your own machine. Only do this on servers you trust.
  - flags: ["-o"]
    arg: OPTION
    text: Set any option of the settings file, such as ConnectTimeout=5.
  - flags: ["-l"]
    arg: USER
    text: Log in as this user, like USER@HOST.
  - flags: ["-q"]
    text: Show no warnings and hardly any messages.
  - flags: ["-X"]
    text: Show windows of programs on the server on your own screen (X11).
related: [commands/ssh-keygen, commands/scp, commands/rsync, guides/ssh-keys, errors/permission-denied-publickey, howto/use-a-proxy]
exercises: [log-in-with-a-key, a-name-for-the-server]
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh
  ssh-keygen -q -t ed25519 -N '' -C learner -f .ssh/id_ed25519
  cp .ssh/id_ed25519.pub .ssh/authorized_keys
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/*
  echo '1001 lamp' > orders.txt
---

## Log in

```sh
ssh ada@web01.example.com
```

Now everything you type runs on that machine; the prompt shows its name. `exit` or Ctrl+D brings you
back. Without `ada@`, your own user name is used.

The first time, `ssh` asks whether you know this machine:

```
The authenticity of host 'web01.example.com (203.0.113.10)' can't be established.
ED25519 key fingerprint is SHA256:Qm5kd0…
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

Compare the fingerprint with one from your provider or colleague if you can, then type `yes`. The
machine is remembered in `~/.ssh/known_hosts`. Servers usually let you in with a key instead of a
password; `ssh-keygen` makes one.

## Run one command

Put it after the machine's name. The output appears here, and you stay where you are:

```run
ssh web01 'cat /etc/hostname; pwd'
```

```output
learnbash
/home/learner
```

`web01` is this practice machine under a second name, so you can try `ssh` without another computer.

Quote the command. Without quotes, your own shell takes `;`, `>`, `*` and `$` for itself before `ssh`
sees them. Input and output can be connected to your side:

```run
ssh web01 cat orders.txt | wc -l
echo '1002 desk' | ssh web01 'cat >> orders.txt'
cat orders.txt
```

```output
1
1001 lamp
1002 desk
```

The exit status is the one of the command on the other machine, or 255 if the connection failed.

## Give the server a short name

In `~/.ssh/config` you save the address, user and key once:

```
Host shop
    HostName web01.example.com
    User ada
    Port 2222
    IdentityFile ~/.ssh/id_ed25519
```

Then `ssh shop` is enough, and `scp`, `sftp` and `rsync` know the name too.

## Reach something behind the server

A database often only accepts connections from the server itself. `-L` brings its port to you:

```sh
ssh -N -L 5433:localhost:5432 ada@web01.example.com
```

While that runs, port 5433 on your machine leads to port 5432 on the server. `localhost` is meant from
the server's point of view. Ctrl+C ends it. If you need this all the time, look at [WireGuard](/guides/wireguard/).

## Keep work running

When the connection breaks, programs you started usually end. For long tasks, start [`tmux`](/commands/tmux/) on the server
first; `tmux attach` brings you back to it.

## Usual mistakes

- **"Permission denied (publickey)"**: the server doesn't know your key, or the user name is wrong.
  `ssh -v` shows which keys are tried.
- **"UNPROTECTED PRIVATE KEY FILE"**: others can read your key. `chmod 600 ~/.ssh/id_ed25519`.
- **"REMOTE HOST IDENTIFICATION HAS CHANGED"**: this isn't the machine you know. After a reinstallation
  that's expected; otherwise ask first. `ssh-keygen -R NAME` forgets the old entry.
- **"Connection refused" or "Connection timed out"**: no SSH server listens there, or a firewall is in the
  way. Is it the right address, and the right port (`-p`)?
- **The terminal is frozen** after a lost connection. Press Enter, then `~` and `.` to end `ssh`.
- **A loop over servers ends after the first one.** `ssh` reads the rest of the list as its input. Add
  `-n` or `< /dev/null`.
