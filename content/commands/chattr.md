---
title: chattr
description: Protects a file so that nobody can change or delete it, not even root, until the mark is removed. lsattr shows it.
category: Permissions and users
keywords: [immutable file, lsattr, protect file from deletion, make file undeletable, "root cannot delete file", append only, "operation not permitted", lock file, chattr +i]
usage: chattr [-R] +ATTRIBUTES|-ATTRIBUTES FILE...
options:
  - flags: ["+i"]
    text: Protect the file, so that nobody can change, delete or rename it.
  - flags: ["-i"]
    text: Remove this protection again.
  - flags: ["+a"]
    text: Allow only adding lines at the end of the file, as for a log.
  - flags: ["-a"]
    text: Allow all kinds of changes again.
  - flags: ["-R"]
    text: Do the same for folders and everything in them.
related: [errors/operation-not-permitted, commands/chmod, commands/sudo, guides/permissions]
exercises: []
setup: |
  allow_sudo
  mkdir -p /srv/shop
  printf 'desk lamp;24.90\n' > /srv/shop/prices.csv
  printf 'port=8080\n' > /srv/shop/shop.conf
  printf '09:00 door opened\n' > /srv/shop/audit.log
  printf 'mode=live\n' > /srv/shop/.env
  chown -R learner: /srv/shop
---

## Lock a file

```run
cd /srv/shop
sudo chattr +i prices.csv
lsattr prices.csv
```

```output
----i--------------- prices.csv
```

The `i` means *immutable*. From now on, nobody can change, delete or rename the file, whatever its
permissions say. That includes you and root:

```run
echo "floor lamp;39.00" >> prices.csv
sudo rm prices.csv
```

```output
-bash: prices.csv: Operation not permitted
rm: cannot remove 'prices.csv': Operation not permitted
```

Reading still works. `ls -l` doesn't show the mark, only `lsattr` does.

## Unlock it

```run
sudo chattr -i prices.csv
echo "floor lamp;39.00" >> prices.csv
cat prices.csv
```

```output
desk lamp;24.90
floor lamp;39.00
```

Root can always do this. So `chattr` protects against accidents, scripts and programs that overwrite a
file, not against somebody who has taken over the machine.

## Only add, never change

With `+a`, lines can be added at the end, but nothing that's already there can be changed or removed. That
suits a log:

```run
sudo chattr +a audit.log
echo "09:05 till counted" >> audit.log
echo "nothing happened" > audit.log
cat audit.log
```

```output
-bash: audit.log: Operation not permitted
09:00 door opened
09:05 till counted
```

`>` would have emptied the file, so it's refused. `>>` is allowed. The rotation of logs is refused as
well, because it renames them.

```run
sudo chattr -a audit.log
```

## Folders

On a folder, `+i` protects the list of names: no file can be created, deleted or renamed in it. The
contents of the files can still change:

```run
sudo chattr +i /srv/shop
touch new.txt
echo "port=9090" > shop.conf
cat shop.conf
```

```output
touch: cannot touch 'new.txt': Operation not permitted
port=9090
```

`lsattr -d` shows the mark of the folder itself instead of what's in it:

```run
lsattr -d /srv/shop
sudo chattr -i /srv/shop
```

```output
----i--------------- /srv/shop
```

With `-R`, the folder and everything below it is locked: `sudo chattr -R +i /srv/shop`. Never do that with
`/etc` or `/usr`. The next update of the system fails halfway.

## Find locked files

Nobody remembers after a year. This lists all of them below a folder:

```run
sudo chattr +i shop.conf .env
sudo lsattr -Ra /srv 2> /dev/null | grep '^[^/]*i'
```

```output
----i--------------- /srv/shop/.env
----i--------------- /srv/shop/shop.conf
```

`-R` goes through all folders, and `-a` includes names that start with a dot. The pattern looks for an `i`
in front of the first `/`, so begin with a full path.

```run
sudo chattr -i shop.conf .env
```

## On other systems

This machine has the short version from BusyBox. The usual one shows two more dashes, and on ext4 an `e`
for nearly every file:

```
----i---------e------- prices.csv
```

The `e` says how the file is stored. It's normal: leave it as it is.

The marks belong to the file system. ext4, XFS and Btrfs know `i` and `a`, and so do files in memory
(`tmpfs`) on current systems, like here. USB sticks (FAT, exFAT) and network drives usually don't.

macOS has `chflags uchg FILE` instead; `ls -lO` shows it.

## Usual mistakes

- **Trying `chmod` or `chown` on "Operation not permitted"**: both are refused for a locked file. Look
  with `lsattr` first.
- **"Operation not permitted" from `chattr` itself**: `sudo` is missing. In a container, even root may
  usually not do it.
- **Locking `/etc/resolv.conf`** so that nothing overwrites it. It's often only a link, and a link can't
  be locked ("Operation not supported"). Better change the settings of the program that writes the file.
- **An update stops at a file in `/etc`.** Somebody locked it. Unlock it, and run the update again.
- **Expecting the mark on a copy.** `cp` creates an ordinary file, and most backups don't keep the mark.
