---
title: "Operation not permitted"
description: Not a matter of the file's permissions. Only the owner or root may do this, or the system forbids it for everybody.
category: Files and permissions
keywords: ["chown: changing ownership of: Operation not permitted", "chmod: changing permissions of: Operation not permitted", "kill: Operation not permitted", "cannot modify limit", EPERM, "even as root", immutable, chattr, "mac terminal full disk access"]
related: [errors/permission-denied, commands/chown, commands/sudo, commands/kill, guides/permissions]
exercises: [change-the-owner, borrowed-powers]
setup: |
  allow_sudo
  printf 'lamp,2\n' > orders.csv
  printf 'x\n' > /tmp/import.lock
  mkdir -p /srv/shop
  printf 'mode=live\n' > /srv/shop/shop.conf
  chattr +i /srv/shop/shop.conf
---

## What it means

`Permission denied` is about the `rwx` permissions of a file. This message is about who you are: certain
things may only be done by the owner of a file, by root, or at the moment by nobody. Changing the
permissions with `chmod` doesn't help.

```run
chown root orders.csv
kill 1
```

```output
chown: changing ownership of 'orders.csv': Operation not permitted
-bash: kill: (1) - Operation not permitted
```

The file is yours, and still you can't give it away: only root can change an owner. And process 1
belongs to root, so you can't stop it.

## Who is the owner?

Changing permissions is for the owner alone. Being allowed to write to a file isn't enough:

```run
chmod 600 /etc/hosts
stat -c '%U owns %n' /etc/hosts
id -un
```

```output
chmod: changing permissions of '/etc/hosts': Operation not permitted
root owns /etc/hosts
learner
```

For a process, `ps -o user,pid,comm -p PID` shows the owner:

```run
ps -o user,pid,comm -p 1
```

```output
USER       PID COMMAND
root         1 …
```

If it's your job to change it, use `sudo` for that one command:

```run
sudo chown root orders.csv
stat -c '%U owns %n' orders.csv
```

```output
root owns orders.csv
```

## Deleting in /tmp

Everybody may create files in `/tmp`. So that nobody can delete those of others, the folder has a
special permission, the `t` at the end:

```run
ls -ld /tmp
rm -f /tmp/import.lock
```

```output
drwxrwxrwt … /tmp
rm: cannot remove '/tmp/import.lock': Operation not permitted
```

Only the owner of the file, the owner of the folder and root can delete it.

## Even root can't

A file can be marked as unchangeable. Then nobody can write to it, delete it or give it another name:

```run
sudo rm /srv/shop/shop.conf
lsattr /srv/shop/shop.conf
```

```output
rm: cannot remove '/srv/shop/shop.conf': Operation not permitted
----i--------------- /srv/shop/shop.conf
```

The `i` stands for *immutable*. `sudo chattr -i FILE` takes it away. Somebody set it on purpose, so find
out why first.

Other reasons:

- **The disk doesn't know owners.** USB sticks and Windows disks (FAT, exFAT, often NTFS) can't store
  them, so `chown` and often `chmod` fail there. `sudo cp -a` or `rsync -a` to such a disk can show the
  message for every file, although the contents arrive.
- **A container.** In Docker, root has fewer rights than on a real machine. Mounting a disk or changing
  the clock needs an extra permission, given with `--cap-add` when the container is started.
- **A Mac.** The Terminal has no access to some folders, such as those of Mail, until you allow it in
  System Settings, under Privacy & Security, Full Disk Access.

## Other commands that need root

| You try | Instead |
|---|---|
| `dmesg` | `sudo dmesg` |
| `ulimit -n` with a higher number | Change `/etc/security/limits.conf` or the service's settings |
| `date -s` to set the clock | `sudo date -s`, or better: let the machine set it by itself |

## Usual mistakes

- **`chmod -R 777`** as a remedy. It can't help with this message, and it opens the files to everybody.
- **`sudo chown -R "$USER" /`** or on `/etc`, `/usr` or `/var`. Programs there rely on their owners, and
  `sudo` itself stops working. Change only the files you are working on.
