---
title: "No space left on device"
description: The disk is full, or it has run out of room for more files. How to see which, and what takes the space.
category: Files and permissions
keywords: ["disk full", ENOSPC, "write error: No space left", "disk quota exceeded", "df shows free space", inodes, "deleted file still uses space"]
related: [guides/disk-full, commands/df, commands/du, commands/lsof, commands/find]
exercises: [how-full-is-it, what-takes-the-space, disk-full, deleted-but-full, disk-is-full]
setup: |
  mkdir -p /srv/shop /srv/mails
  mount -t tmpfs -o size=1m,mode=755 shopdisk /srv/shop
  mount -t tmpfs -o size=1m,nr_inodes=30,mode=755 maildisk /srv/mails
  mkdir -p /srv/shop/logs /srv/shop/photos
  head -c 700000 /dev/zero | tr '\0' 'x' > /srv/shop/logs/debug.log
  head -c 200000 /dev/zero | tr '\0' 'x' > /srv/shop/photos/lamp.jpg
  seq -f '/srv/mails/%03g.eml' 29 | xargs touch
  chown -R learner:learner /srv/shop /srv/mails
---

## What it means

"Device" is the disk, or the part of it, on which the file should be stored. This page's machine has a
very small one at `/srv/shop`:

```run
seq 100000 > /srv/shop/export.csv
```

```output
seq: write error: No space left on device
```

The file was created, but only part of the data fits. Don't mistake such a half file for a complete one:
delete it.

```run
rm /srv/shop/export.csv
```

## Which disk is full?

A machine can have several. `df -h` with the folder's name shows the one that counts:

```run
df -h /srv/shop
```

```output
Filesystem      Size  Used Avail Use% Mounted on
shopdisk        1.0M  880K  144K  86% /srv/shop
```

`df -h` without a name lists all of them. Look at `/`, `/var`, `/home`, `/tmp` and `/boot`.

## What takes the space?

`du -h` adds up each folder, and `sort -h` puts the largest last:

```run
du -h /srv/shop | sort -h | tail -n 5
```

```output
196K	/srv/shop/photos
684K	/srv/shop/logs
880K	/srv/shop
```

On a real server, start at the top with `sudo du -xh -d 1 / | sort -h`, then do the same in the largest
folder. `-x` stays on the one disk. Logs in `/var/log`, old packages, Docker images and forgotten
backups are the usual ones. How to free each of them is in [the disk is full: what to
do](/guides/disk-full/).

## Deleted, but still not free

A deleted file takes space as long as a program has it open. Here, `tail` is that program:

```run
tail -f /srv/shop/logs/debug.log > /dev/null &
sleep 2
rm /srv/shop/logs/debug.log
df -h /srv/shop
```

```output
[1] …
Filesystem      Size  Used Avail Use% Mounted on
shopdisk        1.0M  880K  144K  86% /srv/shop
```

`lsof +L1` lists open files that have been deleted (use `sudo` to see those of all users):

```run
lsof +L1 /srv/shop
```

```output
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NLINK NODE NAME
tail    … learner … /srv/shop/logs/debug.log (deleted)
```

Restart that program, or stop it, and the space is free:

```run
kill %1
sleep 1
df -h /srv/shop
```

```output
...
shopdisk        1.0M  196K  828K  20% /srv/shop
...
```

To avoid this, empty a log that's in use instead of deleting it: `: > debug.log`.

## Free space, and still the message

A disk also has room for only a certain number of files, whatever their size. On this one, it's used up:

```run
touch /srv/mails/new.eml
df -h /srv/mails
df -i /srv/mails
```

```output
touch: cannot touch '/srv/mails/new.eml': No space left on device
Filesystem      Size  Used Avail Use% Mounted on
maildisk        1.0M     0  1.0M   0% /srv/mails
Filesystem     Inodes IUsed IFree IUse% Mounted on
maildisk           30    30     0  100% /srv/mails
```

Every file needs an *inode*, and `IFree` is 0. Look for a folder with an enormous number of small files,
such as sessions, caches or mail. `sudo du --inodes -x / | sort -n | tail` finds it.

## Other causes

- **A quota.** `Disk quota exceeded` means that your own share is used up, not the disk. `quota` shows
  it.
- **Reserved space.** Many Linux disks keep 5% for root. Then `df` shows 0 available, although `Used` is
  less than `Size`, and only root can still write.
- **Too many watched files.** Editors and development servers that watch a project for changes can fail
  with this message although the disk has room. Then the setting `fs.inotify.max_user_watches` is too
  low.

## Usual mistakes

- **Deleting whatever is large.** Files under `/var/lib` can be a database. Find out what it is first.
- **Making room once.** If a log filled the disk, it will again. Let [`logrotate`](/commands/logrotate/) cut it regularly.
