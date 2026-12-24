---
title: Permissions explained
description: "Who may read, change and run a file on Linux: how to read ls -l, change permissions, share a folder with a team, and find out what blocks you."
category: Work on servers
keywords: [file permissions, chmod explained, rwx, "755", "644", owner group others, setgid, sticky bit, umask, permission denied, "777", setuid, suid, sgid]
related: [commands/chmod, commands/chown, errors/permission-denied, guides/selinux, commands/umask, commands/sudo, commands/setfacl]
exercises: [read-the-permissions, permissions-in-numbers, a-locked-folder, the-team-folder, cannot-write-together, site-says-forbidden]
setup: |
  allow_sudo
  useradd -m noor
  groupadd shop
  usermod -aG shop noor
  mkdir drafts
  printf 'desk lamp 30\n' > prices.txt
  printf 'Ada 4100\n' > salaries.txt
  printf '#!/bin/bash\necho "3 orders today"\n' > orders-today
  printf 'spring sale\n' > drafts/letter.txt
  chmod 644 prices.txt drafts/letter.txt
  chmod 600 salaries.txt
  chmod 755 orders-today drafts
  touch -d '2026-03-02 09:00' prices.txt salaries.txt orders-today drafts/letter.txt drafts
---

Every file belongs to one user and one group, and has nine permissions: three for the user, three
for the group, three for everybody else. That's nearly the whole system.

## Read it

```run
ls -l
```

```output
total 12
drwxr-xr-x 2 learner learner 60 Mar  2  2026 drafts
-rwxr-xr-x 1 learner learner 34 Mar  2  2026 orders-today
-rw-r--r-- 1 learner learner 13 Mar  2  2026 prices.txt
-rw------- 1 learner learner  9 Mar  2  2026 salaries.txt
```

Take the line of `orders-today` apart:

| Part | Means |
|---|---|
| `-` | An ordinary file. `d` is a folder, `l` a link |
| `rwx` | The owner may read, write and execute |
| `r-x` | The group may read and execute |
| `r-x` | All others may read and execute |
| `learner learner` | The owner, then the group |

A dash means "no". So everybody can read `prices.txt`, but only `learner` can change it. Nobody else
can even read `salaries.txt`:

```run
cat salaries.txt
sudo -u noor cat ~/salaries.txt
```

```output
Ada 4100
cat: /home/learner/salaries.txt: Permission denied
```

`sudo -u noor` runs a command as the user `noor`. It's the best way to test what somebody else can
do.

## Which three apply to you?

Exactly one of the three groups of letters applies, the first that fits: are you the owner? If not,
are you in the group? If not, you're one of the others. The rest isn't looked at. So the owner of a
file with `----r--r--` can't read it, although everybody else can.

`id` shows who you are and which groups you're in:

```run
id
id noor
```

```output
uid=1000(learner) gid=1000(learner) groups=1000(learner)
uid=1001(noor) gid=1001(noor) groups=1001(noor),…(shop)
```

root, the administrator, isn't stopped by any of this. Only to run a file, even root needs an `x`
somewhere among the nine letters.

## Change it: chmod

In letters, you say who (`u` user, `g` group, `o` others, `a` all), then `+`, `-` or `=`, then what:

```run
chmod g+w prices.txt
chmod o-r prices.txt
ls -l prices.txt
```

```output
-rw-rw---- 1 learner learner 13 Mar  2  2026 prices.txt
```

In numbers, you say everything at once. Each digit is a sum: read is 4, write is 2, execute is 1.
(The [chmod calculator](/chmod/) adds them up for you.)
The digits are for the owner, the group and the others.

```run
chmod 644 prices.txt
stat -c '%a %A %n' *
```

```output
755 drwxr-xr-x drafts
755 -rwxr-xr-x orders-today
644 -rw-r--r-- prices.txt
600 -rw------- salaries.txt
```

| Number | Letters | Good for |
|---|---|---|
| `644` | `rw-r--r--` | Ordinary files |
| `600` | `rw-------` | Private files, keys, passwords |
| `755` | `rwxr-xr-x` | Programs, scripts, folders |
| `700` | `rwx------` | Private folders |
| `640`, `750` | `rw-r-----`, `rwxr-x---` | Shared with the group, hidden from others |

Only the owner of a file, and root, may change its permissions.

## Folders are different

A folder is a list of names. The letters mean something else for it:

| Letter | For a folder |
|---|---|
| `r` | You may list the names |
| `w` | You may add, rename and delete names |
| `x` | You may go in and reach what's inside |

Without `x`, nothing inside can be reached, whatever the files themselves allow:

```run
chmod u-x drafts
cat drafts/letter.txt
chmod u+x drafts
cat drafts/letter.txt
```

```output
cat: drafts/letter.txt: Permission denied
spring sale
```

Deleting a file changes the folder, not the file. So the folder's `w` decides, and you can delete a
file that you may not write:

```run
chmod 444 drafts/letter.txt
chmod u-w drafts
rm -f drafts/letter.txt
chmod u+w drafts
rm -f drafts/letter.txt
ls drafts
```

```output
rm: cannot remove 'drafts/letter.txt': Permission denied
```

The second `rm` worked, although the file was still read-only.

For a whole tree, use a capital `X`: execute only for folders and for files that already have it.
Otherwise all documents become "programs":

```sh
chmod -R u=rwX,g=rX,o= project
```

## New files: umask

New files don't get all permissions. `umask` says which ones are taken away:

```run
umask
touch new.txt
mkdir new
stat -c '%a %n' new.txt new
```

```output
0022
644 new.txt
755 new
```

022 takes `w` from the group and the others. (Debian and Ubuntu use 002, which leaves the group its `w`: your group contains
only you.) With `umask 077` in your `~/.bashrc`, everything you
create is private. See [umask](/commands/umask/).

## Owner and group: chown

Giving a file away needs `sudo`. Otherwise you could fill somebody else's disk space or leave them
your mistakes:

```run
chown noor prices.txt
sudo chown noor:shop prices.txt
ls -l prices.txt
```

```output
chown: changing ownership of 'prices.txt': Operation not permitted
-rw-r--r-- 1 noor shop 13 Mar  2  2026 prices.txt
```

`-R` does it for a folder and everything in it. A web server needs to read its files, not own them.
Files that `www-data` owns can be changed by anybody who breaks into the website.

## A folder for a team

Several people should work on the same files. A group is made for that. Four commands:

```run
sudo mkdir /srv/catalogue
sudo chgrp shop /srv/catalogue
sudo chmod 2770 /srv/catalogue
ls -ld /srv/catalogue
```

```output
drwxrws--- 2 root shop 40 … /srv/catalogue
```

The 2 in front is the *setgid* bit, shown as `s`. It makes new files in this folder belong to the
group `shop`, and not to the private group of the person who created them:

```run
sudo -u noor touch /srv/catalogue/spring.txt
sudo ls -l /srv/catalogue
```

```output
total 0
-rw-r--r-- 1 noor shop 0 … spring.txt
```

The group is right, but it can't write yet: noor's `umask` took the `w`. A team should use
`umask 002`. Or the folder decides, whatever the `umask` of each person is, with a [default list](/commands/setfacl/#new-files-in-a-folder).
To add somebody to the group, use `sudo usermod -aG shop ada`. She has to log in again before it counts.

## Two more special bits

`/tmp` belongs to everybody. The `t` at the end, the *sticky bit*, makes sure that people can only
delete their own files in it:

```run
stat -c '%a %A %n' /tmp
```

```output
1777 drwxrwxrwt /tmp
```

An `s` in the place of the owner's `x` is the *setuid* bit: the program runs with the rights of its
owner. That's how `passwd` can change a file that only root may write. It does nothing for scripts.
Don't set it yourself.

## "Permission denied": find the cause

1. **Who am I?** `id`. For a service: which user does it run as? `ps -o user= -C nginx`.
2. **What's asked for?** Reading needs `r`, running `x`, creating and deleting `w` on the folder.
3. **Is it the path?** Every folder on the way needs `x`. `namei -l` lists them all:

```run
namei -l ~/salaries.txt
```

```output
f: /home/learner/salaries.txt
drwxr-xr-x root    root    /
drwxr-xr-x root    root    home
drwxr-xr-x learner learner learner
-rw------- learner learner salaries.txt
```

4. **Is there more?** A `+` at the end of the letters in `ls -l` means extra rules: [`getfacl FILE`](/commands/setfacl/)
   shows them. On Fedora and Red Hat, [SELinux](/guides/selinux/) can say no as well: `ls -Z`, `sudo ausearch -m avc`.
   And a disk can be attached read-only: `mount`.

## Never 777

`chmod 777` makes the message go away, and lets every user and every program on the machine change
the file. If you find it as advice, look for the missing permission instead. It's nearly always one
letter for one group, or the wrong owner.
