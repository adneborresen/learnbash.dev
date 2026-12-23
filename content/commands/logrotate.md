---
title: logrotate
description: Keeps log files small. It starts a new file every day or week, compresses the old ones and deletes the oldest.
category: Disk and system
keywords: [log rotation, rotate logs, log file too big, logrotate.d, logrotate.conf, delete old logs automatically, copytruncate, postrotate, delaycompress, insecure permissions, force logrotate, logrotate example]
usage: logrotate [OPTION]... FILE...
options:
  - flags: ["-d", "--debug"]
    text: Only say what would be done, and change nothing.
  - flags: ["-f", "--force"]
    text: Rotate now, even if it isn't time yet.
  - flags: ["-v", "--verbose"]
    text: Say what is done while doing it.
  - flags: ["-s", "--state"]
    arg: FILE
    text: Remember the last rotations in this file instead of /var/lib/logrotate/status.
related: [guides/read-logs, howto/write-a-log, guides/disk-full, commands/journalctl, guides/systemd-timers, commands/gzip, commands/truncate, commands/kill]
exercises: [log-rotation-broke, squeeze-the-logs, deleted-but-full]
---

A log grows with every line, until the disk is full. `logrotate` renames `orders.log` to `orders.log.1`, starts a new file, and deletes the
oldest. This is called rotation. Most Linux servers do it once a day. The output here comes from an Ubuntu 24.04 server, because
`logrotate` isn't on this practice machine.

## For the log of your own program

Each program has a small file in `/etc/logrotate.d`. Packages such as nginx bring their own. For yours, write `/etc/logrotate.d/shop`:

```
/var/log/shop/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
    create 640 shop adm
    sharedscripts
    postrotate
        systemctl reload shop
    endscript
}
```

| Line | What it means |
|---|---|
| `daily` | Once a day. Also `weekly` and `monthly` |
| `rotate 14` | Keep 14 old files, and delete what is older |
| `compress` | Pack the old files with `gzip` |
| `delaycompress` | But not the newest of them, because a program may still be writing to it |
| `missingok` | It's not an error if there is no log |
| `notifempty` | Leave an empty log alone |
| `create 640 shop adm` | Make the new file with these permissions, for the user `shop` and the group `adm` |
| `postrotate` … `endscript` | Commands that run after the rotation, here so that the program opens the new file |
| `sharedscripts` | Run them once, and not for every file that fits `*.log` |

What you leave out comes from `/etc/logrotate.conf`. On Ubuntu that's `weekly`, `rotate 4` and `create`. On Fedora and Red Hat there's also
`dateext`: the old files get a date instead of a number, such as `orders.log-20261223`.

## The program must open the new file

An open file isn't tied to its name. After the renaming, the program goes on writing to `orders.log.1`, and `orders.log` stays empty.

**Tell the program**, in `postrotate`. Many services open their logs again when they get the [signal](/guides/processes-and-signals/) `HUP`.
`systemctl reload` works if the settings of the service have a line for it, such as `ExecReload=/bin/kill -HUP $MAINPID`. Otherwise it says
`Job type reload is not applicable for unit shop.service`. Look in the manual of the program for its own way. `nginx -s reopen` is one.

**`HUP` ends a program that doesn't know this signal.** Then your service would stop every night, without an error, and even
`Restart=on-failure` doesn't start it again. So try it by day: `sudo systemctl reload shop`, and then `systemctl status shop`.

**Copy and empty**, if the program can't do that. Write `copytruncate` in place of `create`, `sharedscripts` and `postrotate` … `endscript`.
`logrotate` then copies the log and empties the original, which stays the same file. Lines that are written between the two steps are lost.
And the program must *append* to its log, in a script with `>>`. After `>`, it goes on at its old position, and the file begins with
thousands of zero bytes.

## Try it

`-d` reads the settings and changes nothing. Look for `error`, and for what it says about your file. This is the answer on the second day:

```sh
sudo logrotate -d /etc/logrotate.conf 2>&1 | grep -A 4 'considering log /var/log/shop/'
```

```
considering log /var/log/shop/orders.log
  Now: 2026-12-23 16:50
  Last rotated at 2026-12-22 00:00
  log needs rotating
rotating log /var/log/shop/orders.log, log->rotateCount is 14
```

On the first day it says `log does not need rotating`. When `logrotate` sees a log for the first time, it only notes the date.

`-f` rotates now. Give it your own file, because with `/etc/logrotate.conf` it would rotate every log of the machine. Don't repeat it without a
reason: each time, every old file moves on by one number, and what is beyond `rotate` is deleted.

```sh
sudo logrotate -f /etc/logrotate.d/shop
sudo ls -l /var/log/shop
```

This is what it looks like after the second time. `zless` and `zgrep` [read the packed files](/guides/read-logs/#older-logs).

```
total 12
-rw-r----- 1 shop adm  144 Dec 23 16:50 orders.log
-rw-r----- 1 shop adm  252 Dec 23 16:50 orders.log.1
-rw-r--r-- 1 shop shop 183 Dec 23 16:50 orders.log.2.gz
```

## By size

With the line `maxsize 100M` below `daily`, the log is also rotated earlier if it's larger than 100 MB. (`size` doesn't go together with
`daily`: the last of the two counts.) But `logrotate` only looks when it runs, and that's once a day. If a log fills the disk faster, run it
every hour. `sudo systemctl edit logrotate.timer` opens a file. Write these lines between the two comments at the top:

```
[Timer]
OnCalendar=
OnCalendar=hourly
AccuracySec=1m
RandomizedDelaySec=0
```

## Who starts it, and did it run?

On Ubuntu a [timer of systemd](/guides/systemd-timers/) does, in the hour after midnight. Without systemd it's `/etc/cron.daily/logrotate`.

```sh
systemctl list-timers logrotate.timer
systemctl status logrotate.service
sudo grep shop /var/lib/logrotate/status
```

The last file is where `logrotate` remembers when it rotated each log: `"/var/log/shop/orders.log" 2026-12-23-16:50:55`.

It doesn't touch the journal of systemd, which has [its own limit](/guides/disk-full/): `SystemMaxUse=` in `/etc/systemd/journald.conf`.

## Usual mistakes

- **`error: skipping "…" because parent directory has insecure permissions`.** Everybody, or a group other than `root`, may write in the
  folder of the log, and could trick `logrotate`. Take that away with `sudo chmod go-w /var/log/shop`. If the group needs it, add the line
  `su shop adm` with a user and a group that may write there. On Ubuntu, the message only appears when you try a single file: for the nightly
  run, `/etc/logrotate.conf` has the line `su root adm`.
- **`/var/log/shop/*` without `.log`.** It also finds the rotated files and rotates them again: `orders.log.1.1`, `orders.log.1.1.1` and so on.
- **`error: shop2:1 duplicate log entry for /var/log/shop/orders.log`.** Two files name the same log. The second file is ignored.
- **`error: Ignoring shop because it is writable by group or others.`** Only root may change the settings: `sudo chmod 644 /etc/logrotate.d/shop`.
- **`error running shared postrotate script`.** The service isn't running, or it has no `ExecReload=`. Or there is `pkill -HUP -f` in the
  script: it also finds the shell that runs this very line, and ends it. `pkill -HUP -x order-service` finds only the program.
- **Deleting a large log by hand.** While the program has it open, the space stays taken. Empty it instead: `sudo truncate -s 0 orders.log`.
