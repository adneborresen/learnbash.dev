---
title: Backups that work
description: "Plan and write a backup with tar or rsync: what to copy, where to, how many to keep, how to check them, and how to practise the restore."
category: Work on servers
keywords: [backup script, tar backup, rsync backup, incremental backup, restore, rotate backups, 3-2-1 rule, database dump, restic, borg, backup to s3, rclone, encrypt backup, backup to external drive, backup to usb]
related: [commands/tar, commands/rsync, guides/cron, commands/sha256sum, guides/script-template, guides/databases-from-the-shell, howto/is-the-disk-failing, guides/raid]
exercises: [trustworthy-backup, an-exact-copy, is-it-intact, rotate-the-backups, backup-is-empty, backup-with-date]
setup: |
  mkdir -p shop/orders shop/cache backup
  printf 'order 1041\n' > shop/orders/1041.txt
  printf 'order 1042\n' > shop/orders/1042.txt
  printf 'port=8080\n' > shop/shop.conf
  printf 'zzz\n' > shop/cache/thumb.jpg
---

A backup has one purpose: to get something back. Everything on this page follows from that. The four
things it protects you from are a disk that breaks, a person who deletes the wrong thing, a program
that damages files without anybody noticing, and somebody who encrypts everything and asks for
money.

## The plan

- **3** copies of what matters, on **2** different systems, **1** of them in another place. It's
  known as the 3-2-1 rule.
- **Several versions.** If a file was damaged a week ago, last night's copy is damaged too.
- **Automatic.** A backup that somebody has to remember will be forgotten in the busiest week.
- **Tested.** Until you've restored something from it, you don't know that you have one.

What belongs in it: data that people made (orders, uploads, databases), the settings (`/etc`), and
the list of installed programs. What doesn't: caches, and the programs themselves, which can be
installed again.

[A RAID](/guides/raid/) isn't a backup. It copies a deletion to both disks in the same second.

## With tar: one file for each day

`tar` packs a folder into one file, with dates and permissions. Two things are worth doing right: go
to the place first with `-C`, so that the paths in the archive are short, and leave out what you
don't need:

```run
tar -czf backup/shop.tar.gz -C ~ --exclude='shop/cache' shop
tar -tzf backup/shop.tar.gz
```

```output
shop/
shop/shop.conf
shop/orders/
shop/orders/…
shop/orders/…
```

`-t` lists what's inside. Do that at least once for each new backup: an archive can be perfectly
fine and contain the wrong folder.

## The script

It needs a name with a date, a complete file or none at all, a check, and a limit for how many are
kept:

```run
cat > backup.sh <<'END'
#!/bin/bash
set -euo pipefail
source=$HOME/shop
target=$HOME/backup
keep=3
name=$(basename "$source")
file=$target/$name-$(date +%F-%H%M%S).tar.gz

trap 'rm -f "$file.part"' EXIT
tar -czf "$file.part" -C "$(dirname "$source")" \
  --exclude="$name/cache" "$name"
tar -tzf "$file.part" > /dev/null
mv -- "$file.part" "$file"

old=("$target/$name"-*.tar.gz)
for (( i = 0; i < ${#old[@]} - keep; i++ )); do
  rm -- "${old[i]}"
done
echo "wrote ${file##*/}, $(du -h "$file" | cut -f1)"
END
rm backup/shop.tar.gz
bash backup.sh
```

```output
wrote shop-….tar.gz, …
```

- The archive is called `.part` until it's complete and can be read. A backup that was interrupted
  never looks like a good one.
- The names contain the date in the order year, month, day, so a wildcard lists the oldest first.
  The loop deletes all but the last three.
- If `tar` fails, `set -e` stops the script before it deletes anything old.

Run it a few times and count:

```run
for i in 1 2 3 4; do sleep 1; bash backup.sh > /dev/null; done
ls backup | wc -l
```

```output
3
```

On a server, [cron](/guides/cron/) starts it at night. This line goes into your own crontab, with `crontab -e`:

```
0 2 * * * /usr/local/bin/backup.sh >> $HOME/backup.log 2>&1
```

A log in `/var/log` works only in the crontab of root. In yours, the shell may not write there, and then it doesn't
start the script at all.

## With rsync: a folder that is always up to date

`rsync` copies only what changed since the last time. For large folders that's much faster, and the
copy can be opened like any folder:

```run
rsync -a --delete --exclude=cache shop/ mirror/
ls mirror
```

```output
orders  shop.conf
```

`-a` keeps dates and permissions. The slash after `shop/` means "the contents of". `--delete`
removes from the copy what is gone from the original, so try it with `-n` first: it only shows what
would happen.

```run
rm shop/orders/1041.txt
rsync -a -n -v --delete --exclude=cache shop/ mirror/ | grep deleting
```

```output
deleting orders/1041.txt
```

This is also the weakness of a mirror: a mistake is copied the next night. Keep older versions as
well. `--link-dest` makes a complete folder for each day, in which unchanged files take no extra
space:

```run
mkdir -p daily
rsync -a shop/ daily/monday/
rsync -a --link-dest=../monday shop/ daily/tuesday/
ls -i daily/*/shop.conf | cut -d' ' -f1 | uniq | wc -l
```

```output
1
```

Both days show the file, and it has one and the same number: it exists only once on the disk. If you
delete `daily/monday`, `tuesday` stays complete.

## To a USB disk

For the computer at home, an external disk is the simplest. Most desktops mount it when you plug it in, under `/media/ada/` and its name. Otherwise
[mount it yourself](/guides/add-a-disk/). The script has to make sure that it's there. If it isn't, the folder is an empty one on your own disk, and
the backup would land right next to the original:

```sh
#!/bin/bash
set -euo pipefail
disk=/media/ada/BACKUP

if ! mountpoint -q "$disk"; then
  echo "The backup disk isn't there." >&2
  exit 1
fi
rsync -a --delete ~/documents/ "$disk/documents/"
sync
echo "Done. $(df -h --output=avail "$disk" | tail -n 1 | tr -d ' ') left on the disk."
```

`sync` waits until everything is really written. Then unmount the disk, unplug it and put it away: what isn't connected can't be deleted or encrypted by
anybody. Two disks that take turns are better than one.

Many new disks and sticks are formatted with exFAT, which can't keep permissions and links. For a disk that only sees Linux,
[give it ext4](/commands/mkfs/) first. That deletes what is on it.

## To another machine

```sh
rsync -a --delete /srv/shop/ backup@store01:/backups/shop/
```

It needs an [SSH key](/guides/ssh-keys/) without a passphrase, because nobody is there to type it.

Think about the direction. If the server pushes its backups, somebody who breaks into it can delete
those as well. It's better if the backup machine fetches them, with a key that may only read. Or use
a target that keeps versions and refuses to delete.

## To a cloud storage (S3)

Amazon S3 and many others that speak the same language (Hetzner, Backblaze, Cloudflare R2, your own server) store files for little money. `rclone`
copies to all of them. Set it up once, with the keys and the address from your provider:

```sh
sudo apt install rclone
rclone config
```

It asks for a name, here `cloud`, then for the kind (`s3`), the provider and the keys, and stores all that in `~/.config/rclone/rclone.conf`. Only you can
read this file. Leave it so. Then:

```sh
rclone copy /srv/backups cloud:shop-backups/web01
rclone ls cloud:shop-backups
rclone check --one-way /srv/backups cloud:shop-backups/web01
```

```
    30000 web01/shop-2026-12-22.tar.gz
    30000 web01/shop-2026-12-23.tar.gz
2026/12/23 21:40:57 NOTICE: S3 bucket shop-backups path web01: 0 differences found
2026/12/23 21:40:57 NOTICE: S3 bucket shop-backups path web01: 2 matching files
```

- **`copy`, not `sync`.** `rclone sync` also deletes there what is gone here. After an accident, that would be your backup.
- **Encrypt first** what nobody else should read, for example [with `gpg`](/commands/gpg/), or let `restic` do it (see [below](#ready-made-tools)).
- **Whoever breaks into the server has the keys too.** Give them the rights to list, read and write, but not to delete. `rclone copy` needs these
  three. Writing can still overwrite an old backup, so also switch on versions or a lock in the control panel of the provider.
- To get a file back: `rclone copy cloud:shop-backups/web01/shop-2026-12-22.tar.gz .`

We tried this on Ubuntu 24.04 with an S3 server of our own, not with one of these companies.

## Databases

Don't copy the files of a running database: they change while you copy, and the copy may be useless.
Ask the database for an export:

```sh
sudo mysqldump --single-transaction shop | gzip > shop-$(date +%F).sql.gz
sudo -u postgres pg_dump -Fc shop > shop-$(date +%F).dump
```

Without `sudo`, a database on Debian or Ubuntu doesn't let you in, as long as nobody has created a user for you:
`Access denied for user 'ada'@'localhost'`, or `role "ada" does not exist`.

Put `set -o pipefail` in the script. Otherwise a failed `mysqldump` leaves you with a tidy `.gz` file without your data, and exit status 0.
A complete one ends with the line `-- Dump completed on` and the date.

How to put such a file back, and how to get in without a password in the script:
[databases from the shell](/guides/databases-from-the-shell/).

## Restore, before you have to

Unpack into an empty folder, never over the original, and compare:

```run
mkdir restore
archives=(backup/shop-*.tar.gz)
latest=${archives[-1]}
tar -xzf "$latest" -C restore
diff -r --exclude=cache shop restore/shop
```

```output
Only in restore/shop/orders: 1041.txt
```

There's the order that was deleted a moment ago. One single file comes out like this:

```run
tar -xzf "$latest" -C ~ shop/orders/1041.txt
cat shop/orders/1041.txt
```

```output
order 1041
```

Do this twice a year with the real thing, on another machine, with a watch. You'll learn how long it
takes, and what is missing: a password, a setting, a program.

## Know when it stops working

Backups usually fail quietly: the disk is full, the key has expired, the folder was renamed. Check
the result, not the script:

```run
recent=$(find backup -name 'shop-*.tar.gz' -mtime -1 -size +100c)
if [[ $recent ]]; then echo "there is a recent backup"; fi
```

```output
there is a recent backup
```

`-size +100c` leaves out archives that are suspiciously small. In real life, turn the test around
and let it send you a message when `$recent` is empty, best from another machine.

## Ready-made tools

When you need encryption, a history over months or many machines, look at
[restic](https://restic.net) or [BorgBackup](https://www.borgbackup.org). They store each piece of
data only once, encrypt it, and can check themselves. `restic` also writes to S3 directly. The rules on this page stay the same: several
versions, another place, and a restore you've tried.
