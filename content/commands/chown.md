---
title: chown
description: Changes which user and which group a file or folder belongs to.
category: Permissions and users
keywords: [change owner, change ownership, take ownership, file belongs to root, change user and group, change owner of a directory, recursively, file owner, chmod vs chown, chown vs chmod]
usage: chown [OPTION]... [OWNER][:GROUP] FILE...
options:
  - flags: ["-R", "--recursive"]
    text: Change folders and everything inside them.
  - flags: ["-v", "--verbose"]
    text: Say for every file whose it was and whose it is now.
  - flags: ["-c", "--changes"]
    text: Say what happened only for the files whose owner or group really changed.
  - flags: ["-h", "--no-dereference"]
    text: Change a symbolic link itself instead of the file it points to.
  - flags: ["--from"]
    arg: OWNER:GROUP
    text: Change only files that belong to this owner and group at the moment.
  - flags: ["--reference"]
    arg: FILE
    text: Give the files the same owner and group as this file.
related: [commands/chgrp, commands/chmod, commands/sudo, guides/permissions, errors/operation-not-permitted]
exercises: [change-the-owner, shared-project, who-owns-what]
setup: |
  allow_sudo
  groupadd shopteam
  useradd -m -s /bin/bash ada
  mkdir -p uploads/2025
  echo 'price list' > prices.txt
  echo 'lamp' > uploads/2025/lamp.txt
  echo 'desk' > uploads/desk.txt
  touch -d '2025-03-02 09:00' prices.txt uploads/desk.txt uploads/2025/lamp.txt
---

## Give a file to another user

Only root can give files away, so `chown` nearly always needs `sudo`:

```run
ls -l prices.txt
sudo chown ada prices.txt
ls -l prices.txt
```

```output
-rw-r--r-- 1 learner learner 11 Mar  2  2025 prices.txt
-rw-r--r-- 1 ada learner 11 Mar  2  2025 prices.txt
```

The two names in `ls -l` are the owner and the group. The group stayed the same.

## Owner and group together

Put a colon between them, without spaces:

```run
sudo chown ada:shopteam prices.txt
stat -c '%U %G %n' prices.txt
```

```output
ada shopteam prices.txt
```

| Written | Changes |
|---|---|
| `ada` | the owner |
| `ada:shopteam` | the owner and the group |
| `ada:` | the owner, and the group to Ada's own main group |
| `:shopteam` | the group only, like `chgrp` |

## A folder and everything in it

`-R` works through the whole folder. Add `-c` to see what changed:

```run
sudo chown -Rc ada:shopteam uploads/2025
```

```output
changed ownership of 'uploads/2025/lamp.txt' from learner:learner to ada:shopteam
changed ownership of 'uploads/2025' from learner:learner to ada:shopteam
```

A mistake here is hard to undo: nothing remembers who owned what. Look first, especially with
variables or `*` in the command:

```run
find uploads -printf '%u:%g %p\n' | sort
```

```output
ada:shopteam uploads/2025
ada:shopteam uploads/2025/lamp.txt
learner:learner uploads
learner:learner uploads/desk.txt
```

## The usual reason: files that belong to root

A file created with `sudo` belongs to root, and afterwards you can't change it without `sudo`. Take
it back:

```run
sudo touch report.txt
echo "sales" >> report.txt
sudo chown "$USER": report.txt
echo "sales" >> report.txt
```

```output
-bash: report.txt: Permission denied
```

The second `echo` works. A web server has the same need: it must be able to read its files, and to
write only where uploads go. Its user is called `www-data` on Debian and Ubuntu, and `nginx` or
`apache` on Fedora and Red Hat.

## Usual mistakes

- **"Operation not permitted"**: `sudo` is missing. Being the owner isn't enough to give a file away.
- **`sudo chown -R … /`** or on `/usr`, `/etc` or `/var` breaks a system: many programs only work
  when their files belong to the right user. Only change your own files and your application's.
- **"invalid user"**: the name is misspelt, or that user doesn't exist on this machine. `id ada` checks.
- **`chown ada shopteam file`** treats `shopteam` as a file. Owner and group are one word:
  `ada:shopteam`.
- **The owner is right and it's still refused.** Then the permissions are missing: see `chmod`. `chown` changes *who* the file belongs to, `chmod`
  *what* the owner, the group and everybody else may do with it.
