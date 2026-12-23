---
title: How do I check the free disk space in a script?
description: "Stop a script before the disk is full: read the free space with df as a number, compare it, and warn above 80 per cent."
category: Programs and the machine
keywords: [disk space check, df in script, free space as a number, disk usage percent, enough space before copy, disk full warning, monitor disk space]
related: [commands/df, commands/du, guides/disk-full, errors/no-space-left-on-device, howto/send-a-message-when-it-fails, guides/monitor-a-server]
exercises: [disk-alarm, how-full-is-it, compare-numbers]
setup: |
  mkdir -p /srv/shop
  mount -t tmpfs -o size=20M shopdata /srv/shop
  mkdir /srv/shop/photos
  head -c 15M /dev/zero > /srv/shop/photos/all.tar
  chown -R learner: /srv/shop
---

```run
cat > backup.sh <<'END'
#!/bin/bash
free=$(df --output=avail -BM /srv/shop | tail -n 1 | tr -dc '0-9')
if (( free < 500 )); then
  echo "Only $free MB left on /srv/shop, no backup today." >&2
  exit 1
fi
echo "Making the backup."
END
bash backup.sh
```

```output
Only 5 MB left on /srv/shop, no backup today.
```

`--output=avail` prints only the free space, and `-BM` in megabytes. `tail` leaves out the heading, and `tr -dc '0-9'`
removes everything that isn't a digit, so that `(( ))` can compare it. Name a folder, and `df` looks at the disk which that
folder is on.

## Is there room for this folder?

`du -sm` says how large something is, also in megabytes. Leave some room, here 10 per cent:

```run
need=$(du -sm /srv/shop/photos | cut -f 1)
free=$(df --output=avail -BM /srv/shop | tail -n 1 | tr -dc '0-9')
if (( free > need * 110 / 100 )); then
  echo "There's room."
else
  echo "$need MB don't fit into $free MB."
fi
```

```output
15 MB don't fit into 5 MB.
```

## Warn when any disk is nearly full

`pcent` is the used part. `awk` goes through all disks, and `$1 + 0` turns `75%` into the number 75:

```run
df --output=pcent,target |
  awk -v limit=70 'NR > 1 && $1 + 0 >= limit { print $2 " is " $1 " full" }'
```

```output
...
/srv/shop is 75% full
...
```

Run by cron, that can [send you a message](/howto/send-a-message-when-it-fails/). `-x tmpfs` leaves out file systems that live
in memory.

## On a Mac or with BusyBox

There, `df` has no `--output`. `-P` keeps the columns the same everywhere, and the fourth is the free space in kilobytes:

```run
df -Pk /srv/shop | awk 'NR == 2 { print int($4 / 1024) }'
```

```output
5
```

## Usual mistakes

- **Comparing the output of `df -h`.** `1.5G` isn't a number for Bash, and it's less than `900M` when compared as text.
- **The wrong disk.** `/srv/backup` may be a disk of its own. Ask for the folder you write to, not for `/`.
- **There's space, and writing fails all the same.** The disk may have no room for more *files*. `df --output=iavail` shows how
  many are left.
- **Checked once at the start.** Others write to the disk too. Check the exit status of the copy as well.
