---
title: "Permission denied"
description: Your user may not read, write, open or run this file or folder. Find out who may, then choose the smallest change.
category: Files and permissions
keywords: ["bash: ./script.sh: Permission denied", "cannot open directory: Permission denied", "cannot create regular file: Permission denied", "access denied", EACCES, "126", "sudo echo permission denied", permission denied when cd, cannot cd into a folder]
related: [commands/chmod, commands/sudo, guides/permissions, guides/selinux, errors/operation-not-permitted, commands/chown, howto/use-port-80-without-root]
exercises: [permission-denied, a-locked-folder, borrowed-powers, script-wont-start]
setup: |
  allow_sudo
  mkdir -p /srv/shop private
  printf 'lamp,29.90\n' > /srv/shop/prices.csv
  printf 'old notes\n' > private/notes.txt
  printf '#!/bin/bash\necho "3 orders today"\n' > report.sh
  chmod 644 report.sh
  chmod 600 private
---

## What it means

The file or folder exists, but you aren't allowed to do this with it. The message says what refused:

```run
./report.sh
cat /etc/shadow
echo 'desk,99.00' >> /srv/shop/prices.csv
```

```output
-bash: ./report.sh: Permission denied
cat: /etc/shadow: Permission denied
-bash: /srv/shop/prices.csv: Permission denied
```

These are three different problems: running, reading and writing. The next steps show which one you
have.

## Your own script

A file that you want to start with `./` needs the permission to be run, `x`. New files don't have it:

```run
ls -l report.sh
```

```output
-rw-r--r-- 1 learner learner … report.sh
```

There is no `x` in the first column. Add it:

```run
chmod +x report.sh
./report.sh
```

```output
3 orders today
```

The exit status of this error is 126. Some programs show only this number.

`bash report.sh` works without `x`, because then Bash only reads the file. If the message stays although
`x` is there, the file may be on a disk that is mounted with `noexec`, as `/tmp` or a USB stick is on
some systems. `bash report.sh` works there too.

## A file that belongs to somebody else

`ls -l` shows the owner and the group after the permissions, `id` who you are:

```run
ls -l /srv/shop/prices.csv
id
```

```output
-rw-r--r-- 1 root root … /srv/shop/prices.csv
uid=1000(learner) gid=1000(learner) groups=1000(learner)
```

Read the first column in groups of three: the owner (`rw-`), the group (`r--`) and everybody else
(`r--`). Only the first group that fits you counts. Here you are "everybody else", and may only read.

If it's your job to change this file, use `sudo` for that one command. If you'll do it often, it's better
to have the right for good: the administrator can give the file to a group that may write to it, and add
you to that group.

## sudo with > doesn't help

```run
sudo echo 'desk,99.00' >> /srv/shop/prices.csv
```

```output
-bash: /srv/shop/prices.csv: Permission denied
```

Your own shell opens the file, before `sudo` starts. Let a program that runs with `sudo` write it:

```run
echo 'desk,99.00' | sudo tee -a /srv/shop/prices.csv
```

```output
desk,99.00
```

`-a` appends. Without it, `tee` replaces the contents.

## The folder is the problem

To reach a file, you need `x` on every folder on the way. To create, rename or delete one, you need `w`
and `x` on the folder it's in: the permissions of the file itself don't matter for that.

```run
cat private/notes.txt
ls -ld private
```

```output
cat: private/notes.txt: Permission denied
drw------- 2 learner learner … private
```

The folder has no `x`. `namei -l` shows all folders of a path at once, which saves looking at each:

```run
namei -l private/notes.txt
```

```output
f: private/notes.txt
drw------- learner learner private
                            notes.txt - Permission denied
```

```run
chmod u+x private
cat private/notes.txt
```

```output
old notes
```

`cd private` fails for the same reason: to go into a folder, you need its `x`. `cd` into somebody else's home folder therefore ends with
`Permission denied`, and `sudo cd` can't help, because `cd` isn't a program. `sudo ls /home/ada` shows what is in there.

A folder like that is often the reason why a web server answers "403 Forbidden" for a website in your home folder. On Debian and
Ubuntu, home folders are closed to all other users, also to the web server's. Don't open yours. Put the website into a folder that's meant
for it, such as `/var/www`.

## Usual mistakes

- **`chmod 777`.** It lets every user and every program change the file. On a web server, that's an open
  door. Add only what's missing, for the one who needs it.
- **`sudo` for everything.** Files that you create with `sudo` belong to root, and cause the next
  `Permission denied`. Give them back with `sudo chown "$USER" FILE`.
- **A new group doesn't work yet.** After you've been added to a group, log out and in again. `id` shows
  the groups that count now.
- **The permissions look right, and it's still refused.** On Fedora and Red Hat, [SELinux](/guides/selinux/)
  has rules of its own: `sudo ausearch -m avc -ts recent` shows what it refused. A `+` at the end of the permissions in
  `ls -l` means that there are more rules, which [`getfacl FILE`](/commands/setfacl/) lists.
- **`Permission denied, please try again.`** from `ssh` is about the password. For
  `Permission denied (publickey)`, see [its own page](/errors/permission-denied-publickey/).
