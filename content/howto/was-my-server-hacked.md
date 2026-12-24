---
title: Was my server hacked, and what now?
description: "Look for a break-in calmly and in the right order: logins, processes, connections, users, keys, cron, changed files. And what to do if you find one."
category: Programs and the machine
keywords: [server hacked, linux compromised, check server for malware, unknown process high cpu, crypto miner linux, unknown ssh key, suspicious cron job, find backdoor, "dpkg -V", "rpm -Va", incident response linux, abuse mail from provider, rootkit, virus scanner linux, clamav]
related: [commands/last, howto/stop-password-guessing-on-ssh, howto/files-changed-recently, guides/backups, guides/first-hour-on-a-server, howto/install-updates-automatically, guides/monitor-a-server, guides/read-logs]
exercises: [what-is-running, who-has-the-file]
setup: |
  allow_sudo
  useradd -m -u 1001 -s /bin/bash ada
  useradd -r -u 990 -g www-data -s /sbin/nologin www-data
  useradd -M -o -u 0 -g 0 -d /root -s /bin/bash support
  install -d -m 700 -o ada /home/ada/.ssh
  install -d -m 700 /root/.ssh
  own='ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOt7wglO9EUKJUPPu4uEJlVmMSTAgw1oavkHO9dDj+VX ada@laptop'
  other='ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILVaIVWgIm6V/ASGZDt4j0k4IRI1eKIJJz3OOV8VkCeU root@vps4411'
  printf '%s\n' "$own" "$other" > /home/ada/.ssh/authorized_keys
  echo "$other" > /root/.ssh/authorized_keys
  chown ada /home/ada/.ssh/authorized_keys
  install -d -o www-data /tmp/.x
  cp /bin/bash /tmp/.x/kswapd0
  mkfifo /tmp/.x/in
  chown www-data /tmp/.x/*
  su -s /bin/bash www-data -c 'cd /tmp/.x; (exec -a kswapd0 ./kswapd0 <> in > /dev/null 2>&1) &'
  sleep 1
  rm /tmp/.x/kswapd0
  printf '#!/bin/sh\nexit 0\n' > /tmp/.x/update
  : > /var/spool/cron/crontabs/root
  echo '*/10 * * * * /tmp/.x/update > /dev/null 2>&1' > /var/spool/cron/crontabs/www-data
  mkdir -p /srv/shop/photos
  echo '<?php ?>' > /srv/shop/photos/sess.php
  touch -d '2024-01-10 08:00' /srv/shop/photos/sess.php
---

These are good reasons to look: a program you don't know uses all of the processor, there are users or keys that nobody added, files have
changed, visitors land on other websites, or your provider writes that your server attacks others.

**Failed logins alone are no sign.** Every server on the internet gets [thousands of them](/howto/stop-password-guessing-on-ssh/).

Look first, and change nothing yet: don't restart, and don't delete what you find. Log in with `ssh ada@web01 | tee look.txt`, and everything
you see is also written to a file on **your own** computer. If you're sure already, go on to [what to do now](#it-was-hacked).

On this practice machine, we have left harmless traces of a break-in, so you can press Run. The other output comes from an Ubuntu 24.04
server with the same kind of traces.

## 1. Who logged in?

[`w`](/commands/w/) shows who is here now, and [`last -a`](/commands/last/) who was. (On Ubuntu 26.04, don't rely on `who`: it shows nobody,
even if somebody is there. And `last` is missing there and on Debian 13.) The log of SSH says more in any case:

```sh
sudo journalctl -u ssh -o short-iso | grep Accepted        # Fedora, Red Hat: -u sshd
```

```
2026-12-23T20:10:22+00:00 web01 sshd[5148]: Accepted publickey for root from 198.51.100.23 port 49042 ssh2: ED25519 SHA256:7oVF1f7d…
```

Do you know the address? `password` instead of `publickey` means that a password was used, perhaps a guessed one. `SHA256:…` is a short
form of the key, its fingerprint. `sudo ssh-keygen -lf /root/.ssh/authorized_keys` shows it for each key that's allowed.

## 2. What is running?

`ps -eo pid,user,%cpu,start,args --sort=-%cpu | head` shows who uses the processor (`ps` itself is often among the first). But names prove
nothing. A program can call itself what it likes, and `kswapd0` is also the name of a part of the kernel:

```run
pgrep -a kswapd0
sudo ls -l /proc/[0-9]*/exe 2> /dev/null |
  grep -E 'deleted|/tmp/|/dev/shm/'
```

```output
… [kswapd0]
… kswapd0
lrwxrwxrwx 1 www-data www-data 0 … /proc/…/exe -> /tmp/.x/kswapd0 (deleted)
```

The first one is the real one: a part of the kernel stands in brackets and has no file. A program can fake the brackets, but not the missing
file, because `/proc/NUMBER/exe` leads to what is really running. The other one was started from `/tmp`, and its file was deleted afterwards.
`(deleted)` alone can also come from an update; together with `/tmp` or `/dev/shm` it's a bad sign.

## 3. With whom does it talk?

`sudo ss -tunp` lists the open connections:

```
Netid State Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
tcp   ESTAB 0      0      198.51.100.10:56958 203.0.113.66:3333  users:(("kswapd0",pid=5273,fd=3))
```

`Peer Address` is the other side. Visitors come *to* your port 443. A connection *from* your server to an unknown address, made by a program
with a strange name, needs an explanation. [`sudo ss -tulpn`](/commands/ss/) shows who is waiting for connections.

## 4. Users and keys

Only root may have the user number 0. And every key in these files lets somebody in, so ask about each one:

```run
awk -F: '$3 == 0 { print $1 }' /etc/passwd
sudo find /root /home /var /etc -name 'authorized_keys*' \
  -exec grep -H . {} +
```

```output
root
support
/root/.ssh/authorized_keys:ssh-ed25519 … root@vps4411
/home/ada/.ssh/authorized_keys:ssh-ed25519 … ada@laptop
/home/ada/.ssh/authorized_keys:ssh-ed25519 … root@vps4411
```

`support` is a second root, and somebody has added the same key twice. New users stand at the end of the list: `tail -n 5 /etc/passwd`.
Look at who [may use sudo](/howto/list-all-users/#who-may-use-sudo) too.

## 5. What starts again by itself?

```run
sudo grep -r . /var/spool/cron/crontabs/
```

```output
/var/spool/cron/crontabs/www-data:*/10 * * * * /tmp/.x/update > /dev/null 2>&1
```

On Fedora and Red Hat, the folder is `/var/spool/cron`. Read `/etc/crontab` and `/etc/cron.d` too, and look for new services and timers:

```sh
systemctl list-timers --all
sudo find /etc/systemd /usr/lib/systemd /etc/cron* -type f \
  -exec dpkg -S {} + 2>&1 > /dev/null
```

```
dpkg-query: no path found matching pattern /usr/lib/systemd/system/dbus-helper.service
…
```

On Debian and Ubuntu, this names the files that no package has brought (`2>&1 > /dev/null` leaves only the error messages). Somebody made
them, perhaps you. But if `dpkg -S` finds the same file with `/lib` instead of `/usr/lib` in front, it belongs to a package.

## 6. Which files have changed?

```run
sudo find /srv /tmp -type f -newerct '7 days ago' \
  -printf '%CF  %TF  %p\n'
```

```output
…  2024-01-10  /srv/shop/photos/sess.php
…  …  /tmp/.x/update
```

Do the same for `/etc`, `/var/www`, `/usr/local`, `/root` and `/home`. The first date is the one that counts: when the file got here or was
changed. The second one can be set to anything, and here it was. A program (`.php`) in a folder for pictures is a typical way in.

On Debian and Ubuntu, `sudo dpkg -V` compares the files of all packages with the list from their installation. That can take a few minutes:

```
??5?????? c /etc/nginx/nginx.conf
??5??????   /usr/bin/pstree
```

`5` means that the content is different, and `missing` that the file is gone. `c` marks a settings file, which you've probably changed
yourself. A changed **program** is serious. On Fedora and Red Hat, `sudo rpm -Va` does the same.

## Nothing found?

Then it's less likely, but not proven. Somebody who was root can change the logs, the list of `dpkg`, and even `ps` and `ls`. If the signs
don't fit together, trust the signs.

## It was hacked

1. **Cut it off, but leave it running.** In your provider's control panel, let the firewall allow only your own address, in both directions.
   Make a snapshot there (a copy of the whole disk) if you can. Switching off loses what is only in memory. But if you can't cut it off, do
   switch it off: it may be attacking others. If your provider has written to you, answer, or they may switch it off for you.
2. **Save what shows how it happened.** On the server: `umask 077; sudo tar -czf - /etc /var/log > web01.tar.gz`. Then on your computer:
   `scp ada@web01:web01.tar.gz .` The file contains secrets, so keep it private. `sudo cp /proc/NUMBER/exe copy` saves a deleted program that
   is still running. Never start it.
3. **Change passwords and keys, from another machine.** All that were on this server or typed there: the database, mail, API keys,
   [SSH keys](/guides/ssh-keys/), and the same password elsewhere.
4. **Set up a new server.** Install the programs anew, and bring back only your data, from a [backup](/guides/backups/) that is older than
   the break-in. Look into the data too: `sess.php` may be in the backup.
5. **Find the way in before it goes online**, or they're back tomorrow. Usually it's an old web program or plugin, a password that could be
   guessed, or a database open to the world. Look in the [log of the web server](/guides/read-logs/) at the time of the oldest trace.
6. **Tell those who are concerned.** If data about people may have been seen, the law often wants a report. Under the GDPR in the EU, that's
   to the data protection authority, within 72 hours after you've noticed, and sometimes to the people themselves. Ask a lawyer or the
   authority today, not next week.

## Usual mistakes

- **"Clean" it and go on.** You delete what you've found. What you haven't found stays.
- **`killall kswapd0`, and all is well.** Ten minutes later, cron starts it again, and you've lost a trace.
- **Install a virus scanner and believe it.** `rkhunter` or `clamscan` know what others have found before. "Nothing found" isn't a proof here
  either, and both often warn about harmless files.
- **Log in from it to another server.** Somebody may be reading along, and has that password too.
- **Afterwards, everything as before.** Allow [only keys](/howto/stop-password-guessing-on-ssh/), let
  [security updates](/howto/install-updates-automatically/) install themselves, close [the ports](/commands/ufw/) nobody needs, keep a backup
  that the server can't delete, and [let somebody watch](/guides/monitor-a-server/).
