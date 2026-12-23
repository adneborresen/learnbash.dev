---
title: Your first hour on a server
description: "What to look at on a server you've just been given, and what to set up on a new one: updates, users, SSH keys, firewall, backups."
category: Work on servers
keywords: [new server setup, secure linux server, vps setup, server checklist, hardening, inherit a server, ufw firewall, unattended upgrades, what is installed on this server]
related: [guides/ssh-keys, guides/permissions, howto/install-updates-automatically, guides/read-logs, guides/backups, commands/systemctl, howto/stop-password-guessing-on-ssh, howto/was-my-server-hacked]
exercises: [who-am-i, where-things-live, go-live]
setup: |
  allow_sudo
  mkdir -p www
  printf 'shop\n' > www/index.html
  start_web_server "$LEARNER_HOME/www" 8080
  start_cron
---

There are two situations. Somebody gives you a server that has been running for years, or you rent a
new one with nothing on it. On the first you look and change nothing. On the second you set up a few
things before anything else.

Commands for Debian and Ubuntu are shown, with those of Fedora and Red Hat where they differ. This
machine has neither `systemctl` nor `apt`, so only a part of this can be run here.

## A server that somebody else set up

The aim of the first hour is a page of notes: what is this machine for, what runs on it, and what
would be lost if it broke? Every command in this part only reads.

### Where am I, and who?

```run
whoami
hostname
head -n 2 /etc/os-release
uptime
```

```output
learner
learnbash
NAME="Alpine Linux"
ID=alpine
 … up …
```

`sudo -l` shows what you're allowed to do as administrator. An uptime of 900 days sounds good and
isn't: no kernel update has been active for that long.

### What runs here?

```sh
systemctl list-units --type=service --state=running
systemctl --failed
```

More telling is what listens for connections. That's what the machine is for:

```run
sudo ss -ltnp
```

```output
State … Local Address:Port …
LISTEN … 127.0.0.1:8080 … users:(("…",pid=…))
```

An address of `0.0.0.0` or `[::]` is reachable from outside, `127.0.0.1` only from the machine
itself. Do you know what each line is? Then find its configuration, usually in `/etc`, and its data,
usually in `/var/lib` or `/srv`. `docker ps` shows what runs in containers.

### How is it doing?

```run
df -h /
free -h
```

```output
Filesystem      Size  Used Avail Use% Mounted on
rootfs           … /
               total        used        free      shared  buff/cache   available
Mem:            …
Swap:           …
```

A disk above 80 per cent is the most likely next trouble. `sudo journalctl -p err -b` shows the errors
since the last start: some are always there, so note them now, while nothing is wrong.

### What happens by itself?

```sh
systemctl list-timers
ls /etc/cron.d /etc/cron.daily
sudo ls /var/spool/cron/crontabs     # Fedora: /var/spool/cron
```

And the most important question: is there a backup, where does it go, and when did somebody last
restore from it?

### Who has access?

```run
awk -F: '$3 >= 1000 && $7 !~ /nologin/ { print $1, $6, $7 }' /etc/passwd
```

```output
learner /home/learner /bin/bash
```

These are the people. For each of them: do they still work here? Then look at `getent group sudo`
(`wheel` on Fedora), at each `~/.ssh/authorized_keys`, and at `last` for who logged in lately.

### What was changed?

```sh
sudo ls -lt /etc | head
ls -la ~ /root /opt /srv /usr/local/bin
history | tail -n 50
```

`apt-mark showmanual` lists the packages that belong to the basic system or that somebody asked for, without those that only came along (Fedora:
`dnf repoquery --userinstalled`).

`/usr/local/bin` and `/opt` hold what people added by hand, and nobody updates those. Old shell
histories are often the only documentation there is.

Now write the notes. The next person will be glad, and in three months that's you.

## A new server

Keep the first connection open until the end. If you lock yourself out, that window is your way
back.

### 1. Update

```sh
sudo apt update && sudo apt upgrade        # Fedora: sudo dnf upgrade
```

If a new kernel came with it, restart: `sudo reboot`. On Debian and Ubuntu, the file
`/var/run/reboot-required` tells you.

### 2. A user of your own

Don't work as root. One slip there has no limits, and in the logs everybody is the same person.

```sh
adduser ada                                 # Fedora: then also passwd ada
usermod -aG sudo ada                        # Fedora: the group is wheel
```

One user for each person, never a shared one. Test it in a second window: log in as `ada` and try
`sudo whoami`. It should print `root`.

### 3. Keys instead of passwords

From your own computer:

```sh
ssh-copy-id ada@203.0.113.10
```

If it only says `Permission denied (publickey)`, this server accepts no passwords, and you got in as root with
a key. Give the new user the same one. As root:

```sh
install -d -m 700 -o ada -g ada /home/ada/.ssh
install -m 600 -o ada -g ada /root/.ssh/authorized_keys /home/ada/.ssh/
```

When you can log in with the key, switch off passwords and the login of root. The [guide to SSH
keys](/guides/ssh-keys/#6-switch-passwords-off) has the exact lines. This is the one step that stops
nearly all attacks, because nearly all of them guess passwords.

### 4. Close the doors you don't need

A firewall that lets in SSH and the web and nothing else. **Allow SSH before you switch it on**:

```sh
sudo ufw allow OpenSSH
sudo ufw allow 80,443/tcp
sudo ufw enable
sudo ufw status
```

On Fedora it's `firewall-cmd`. Many providers have a firewall in their control panel too.
Afterwards, compare with `sudo ss -ltnp`: a database should listen on `127.0.0.1` in any case.
Containers are a special case: ports that Docker publishes [go past `ufw`](/guides/docker-basics/#open-to-the-whole-world).

### 5. Updates by themselves

Security updates that wait for you will wait too long:

```sh
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
cat /etc/apt/apt.conf.d/20auto-upgrades
```

Ubuntu servers often have it already. It's on when both lines of that file end in `"1";`. [Install
updates automatically](/howto/install-updates-automatically/) shows how to test it and how to restart at night when a new kernel
needs it, also for Fedora and Red Hat.

### 6. Name and time

```sh
sudo hostnamectl set-hostname web01
sudo timedatectl set-timezone Europe/Oslo
timedatectl
```

The last one should say that the clock is synchronised. With a wrong clock, certificates fail and
logs can't be compared. Many people leave servers on UTC. Choose one, for all of them.

### 7. Backup and a warning

Before there's data on it: [backups](/guides/backups/) to another place. And something that tells
you when the machine is gone or the disk is nearly full. A free service that opens your website
every five minutes is a good start.

### 8. Write it down

Put the commands you typed into a script or at least into a file. A server that can be set up again
in half an hour isn't something to be afraid of. Tools such as Ansible do this properly, once
there's more than one.

## Habits for the time after

- **Copy a file before you change it:** `sudo cp -a nginx.conf nginx.conf.2026-03-05`. Better still,
  keep `/etc` in Git with `etckeeper`.
- **Test before you load:** `nginx -t`, `sshd -t`, `visudo`.
- **Look at the prompt** before you press Enter. Is it the right machine?
- **[`tmux`](/commands/tmux/)** for everything that takes longer than a few minutes.
- **One change at a time**, and a look at the log after each.
- **Take away what isn't used**: programs, users, open ports. What isn't there needs no updates.

```run
sudo -k
echo "logged out of administrator mode"
```

```output
logged out of administrator mode
```

`sudo -k` forgets your password at once, instead of after some minutes. It's a good last command
before you leave your desk.
