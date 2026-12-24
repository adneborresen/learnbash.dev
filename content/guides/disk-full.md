---
title: "The disk is full: what to do"
description: "No space left on device: find what takes the space, free some safely, and make sure it doesn't happen again. A checklist in the right order."
category: Work on servers
keywords: [no space left on device, disk full, free up space, large files, du df, deleted file still using space, inodes full, clean up server, docker prune, remove old kernels, delete large log files, big log file]
related: [commands/df, commands/du, errors/no-space-left-on-device, commands/find, commands/lsof]
exercises: [disk-full, how-full-is-it, what-takes-the-space, big-and-old, deleted-but-full, disk-is-full]
setup: |
  mkdir -p shop/logs shop/cache/thumbs shop/invoices
  awk 'BEGIN { for (i = 0; i < 20000; i++) print "09:00 DEBUG nothing happened in worker " i % 7 }' > shop/logs/debug.log
  awk 'BEGIN { for (i = 0; i < 3000; i++) print "old line " i }' > shop/logs/shop.log.1
  printf 'ok\n' > shop/logs/shop.log
  for i in 1 2 3 4 5 6 7 8; do printf 'x' > "shop/cache/thumbs/$i.jpg"; done
  printf 'invoice 1041\n' > shop/invoices/1041.txt
  touch -d '40 days ago' shop/logs/shop.log.1
---

A full disk shows itself in odd ways: a service doesn't start, a website answers with errors, a
database refuses to write, files that you save or copy end up empty. The message is
`No space left on device`. Work through these steps in order. Don't delete anything before step 4.

## 1. Which disk?

```run
df -h
```

```output
Filesystem      Size  Used Avail Use% Mounted on
...
```

Look for `100%`, or close to it, in the column `Use%`. The last column says which part of the folder
tree is affected. If `/var` is a disk of its own, cleaning up in `/home` helps nothing.

`df -h /srv/shop` shows only the disk that this folder is on. Often `Avail` is already 0 while `Used`
is smaller than `Size`: ext4 keeps 5% back for root.

## 2. Is it space, or the number of files?

There can be room left and still no new files, because a file system can run out of *inodes*, one of
which is needed for each file:

```run
df -i /
```

```output
Filesystem     Inodes IUsed IFree IUse% Mounted on
rootfs           … /
```

If `IUse%` is 100, you're looking for a folder with a huge number of tiny files, not for large ones:
[step 6](#6-very-many-small-files).

## 3. What takes the space?

Go down from the top, one level at a time. `-x` stays on this disk, `sort -h` understands `K`, `M`
and `G`:

```sh
sudo du -xh --max-depth=1 / | sort -h | tail
sudo du -xh --max-depth=1 /var | sort -h | tail
```

In the shop's folder:

```run
du -h --max-depth=1 shop | sort -h
```

```output
4.0K	shop/invoices
32K	shop/cache
…	shop/logs
…	shop
```

Take the largest and repeat it there. After three or four rounds you know the place.

Or ask for single large files directly:

```run
find shop -type f -size +500k -exec ls -lh {} +
```

```output
-rw-r--r-- 1 learner learner … shop/logs/debug.log
```

On a whole server that's `sudo find / -xdev -type f -size +500M -exec ls -lh {} +`. If [`ncdu`](/guides/modern-tools/#what-fills-the-disk-ncdu) is
installed, `sudo ncdu -x /` does all of this in one comfortable screen.

## 4. The usual suspects

| Where | What it is | Free it with |
|---|---|---|
| `/var/log` | Logs that grew | Step 5 |
| `/var/log/journal` | The journal of systemd | `sudo journalctl --vacuum-size=200M` |
| `/var/cache/apt` | Downloaded packages | `sudo apt clean` |
| `/var/lib/docker` | Old images and containers | `docker system df`, then `docker system prune` |
| `/boot` | Old kernels | `sudo apt autoremove` |
| `/tmp`, `/var/tmp` | Forgotten temporary files | Look at the dates, then `rm` |
| `/home` | Downloads, copies of databases | Ask the person |
| Backups on the same disk | Too many kept | Delete the oldest, see [backups](/guides/backups/) |

The journal, `apt clean` and old kernels are the safe ones: nobody misses them. They often give you
enough room to work on the rest calmly.

Read before you confirm with `docker system prune`: all stopped containers are removed. With
`--volumes`, volumes without a name that no container uses go too, and those may contain data.

Don't delete in `/var/lib/mysql`, `/var/lib/postgresql` or `/usr`. A file there that you don't know
is needed.

## 5. A large log

Look at it before you remove it. It grew for a reason, and that reason is still there:

```run
tail -n 2 shop/logs/debug.log
```

```output
09:00 DEBUG nothing happened in worker 6
09:00 DEBUG nothing happened in worker 0
```

Somebody left the debug messages on. Switch that off first.

**If a program is still writing to the file, don't use `rm`. Empty it:**

```run
truncate -s 0 shop/logs/debug.log
ls -l shop/logs/debug.log
```

```output
-rw-r--r-- 1 learner learner 0 … shop/logs/debug.log
```

Why not `rm`? A deleted file keeps its space as long as a program has it open. The next section is
about people who did.

If you need the contents, compress them: `gzip` makes a log about ten times smaller. It needs some
free space for the new file, though.

Old, rotated logs that nobody writes to can be deleted. Look at the list, then replace `-print` by
`-delete`:

```run
find shop/logs -name '*.log.*' -mtime +30 -print
```

```output
shop/logs/shop.log.1
```

### `du` finds less than `df` says

Then a deleted file is still open somewhere. Here a shell plays the program that keeps writing:

```run
exec 7>> shop/logs/lost.log
rm shop/logs/lost.log
lsof +L1
```

```output
COMMAND …
bash … /home/learner/shop/logs/lost.log (deleted)
```

`sudo lsof +L1` lists open files that have no name any more, with their size. Restart the program in
the first column, and the space is free. (In this example, `exec 7>&-` closes the file.)

## 6. Very many small files

This counts the files in each folder and shows the largest numbers:

```run
find shop -xdev -type f -printf '%h\n' |
  sort | uniq -c | sort -rn | head -n 3
```

```output
      8 shop/cache/thumbs
      3 shop/logs
      1 shop/invoices
```

Usual finds are sessions, thumbnails, caches and mail that couldn't be delivered. `rm *` fails with
very many files ([argument list too long](/errors/argument-list-too-long/)). `find` doesn't. Look at
what it finds before you add `-delete`:

```sh
find shop/cache/thumbs -type f -mtime +7 | head
find shop/cache/thumbs -type f -mtime +7 -delete
```

## 7. Check that everything works again

- `df -h`: is there room?
- `systemctl --failed`: services that gave up don't come back by themselves. Restart them.
- Files that were being written at that moment may be cut off. Look at the last backup, and at the
  settings you edited.

## 8. So that it doesn't happen again

- **Logs:** a file in `/etc/logrotate.d/` for each application, see [`logrotate`](/commands/logrotate/). For the journal, `SystemMaxUse=500M`
  in `/etc/systemd/journald.conf`.
- **Backups and temporary files:** the script that creates them also deletes the old ones.
- **A warning at 80 per cent**, from your monitoring or from a small script that
  [cron](/guides/cron/) starts:

```run
cat > disk-check.sh <<'END'
#!/bin/bash
used=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if (( used >= ${1:-80} )); then
  echo "$(hostname): / is ${used}% full"
fi
END
bash disk-check.sh 1
```

```output
learnbash: / is …% full
```
