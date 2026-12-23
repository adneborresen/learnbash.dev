---
title: chmod
description: Changes who may read, change or run your files and folders.
category: Permissions and users
keywords: [change permissions, make a script executable, "chmod +x", "chmod 755", "chmod 777", file mode, read only, access rights, remove execute permission, make file read only]
usage: chmod [OPTION]... MODE FILE...
options:
  - flags: ["-R", "--recursive"]
    text: Change folders and everything inside them.
  - flags: ["-v", "--verbose"]
    text: Say for every file what its permissions were and what they are now.
  - flags: ["-c", "--changes"]
    text: Say what happened only for the files whose permissions really changed.
  - flags: ["--reference"]
    arg: FILE
    text: Give the files the same permissions as this file.
related: [commands/chown, commands/umask, commands/ls, guides/permissions, errors/permission-denied, commands/setfacl, guides/your-first-script]
exercises: [permission-denied, permissions-in-numbers, a-locked-folder, the-team-folder, readable-by-everyone]
setup: |
  printf '#!/bin/bash\necho "backup done"\n' > backup.sh
  echo 'db_password=example' > shop.conf
  mkdir -p site/images
  echo '<h1>Shop</h1>' > site/index.html
  echo 'logo' > site/images/logo.svg
  chmod 600 site/index.html site/images/logo.svg
  touch -d '2025-03-02 09:00' backup.sh shop.conf site/index.html site/images/logo.svg
---

## Make a script runnable

A file you just wrote isn't a program yet. `chmod u+x` lets its owner, you, run it:

```run
./backup.sh
chmod u+x backup.sh
./backup.sh
```

```output
-bash: ./backup.sh: Permission denied
backup done
```

Most instructions write `chmod +x backup.sh`. Without the `u`, everybody gets the permission, not only
you.

## Read the permissions

`ls -l` shows them at the start of the line:

```run
ls -l backup.sh
```

```output
-rwxr--r-- 1 learner learner 31 Mar  2  2025 backup.sh
```

After the first character (`-` for a file, `d` for a folder) come three groups of three: what the
owner may do, then the group, then everybody else. Here the owner may read, write and run (`rwx`),
the others only read (`r--`).

| Letter | For a file | For a folder |
|---|---|---|
| `r` | read it | list the names in it |
| `w` | change it | create, rename and delete files in it |
| `x` | run it (a script also needs `r`) | enter it and reach the files inside |

## Add or remove one permission

Say who (`u` owner, `g` group, `o` others, `a` all), then `+` or `-`, then what:

```run
chmod o-r shop.conf
chmod g+w,o-r backup.sh
ls -l shop.conf backup.sh
```

```output
-rwxrw---- 1 learner learner 31 Mar  2  2025 backup.sh
-rw-r----- 1 learner learner 20 Mar  2  2025 shop.conf
```

Everything you don't mention stays as it was. With `=` you set a group's permissions exactly:
`chmod g=r shop.conf`.

## Set all of them with a number

Each digit is a sum of `r` = 4, `w` = 2 and `x` = 1; the three digits are for the owner, the group
and the others. `750` means 4+2+1, 4+1 and nothing, so `rwx`, `r-x`, `---`:

```run
chmod 750 backup.sh
stat -c '%a %A %n' backup.sh shop.conf
```

```output
750 -rwxr-x--- backup.sh
640 -rw-r----- shop.conf
```

`stat -c '%a'` shows the number of any file. The [chmod calculator](/chmod/) turns numbers, letters and words
into each other.

| Mode | Result | Typical use |
|---|---|---|
| `644` | `rw-r--r--` | ordinary files, web pages |
| `755` | `rwxr-xr-x` | programs and folders everybody may use |
| `640` | `rw-r-----` | settings with a password, shared with a group |
| `600` | `rw-------` | private files, SSH keys |
| `700` | `rwx------` | private folders and scripts |

## A whole folder

`-R` changes everything inside too. Folders need `x`, ordinary files usually don't, so one number
for both is wrong. A capital `X` gives `x` only to folders (and to files somebody can already run):

```run
chmod -R u=rwX,go=rX site
find site -printf '%m %p\n' | sort
```

```output
644 site/images/logo.svg
644 site/index.html
755 site
755 site/images
```

## A folder for a team

`g+s` on a folder makes new files in it belong to the folder's group, instead of the main group of
whoever creates them. In the listing it's an `s` in place of the group's `x`:

```run
chmod g+s site
stat -c '%a %A %n' site
```

```output
2755 drwxr-sr-x site
```

As a number it's a fourth digit in front. `/tmp` has another one, `1777`, shown as a `t` at the end:
everybody may create files there, but only delete their own.

## Usual mistakes

- **`chmod 777`** lets every user and every program on the machine change the file. It hides the
  real question: which user needs access? Give the file to that user or group with `chown`, then
  add only what's missing.
- **`chmod -R 644 folder`** removes `x` from the folders, and nobody can get into them any more.
  Repair it with `chmod -R u=rwX,go=rX folder`.
- **"Operation not permitted"**: only the owner of a file (and root) can change its permissions.
  `ls -l` shows whose it is.
- **Only the file, not the way to it.** To read `/srv/shop/shop.conf`, a user also needs `x` on
  `/srv` and `/srv/shop`.
- **"Permission denied" when deleting.** That depends on the folder's `w`, not on the file's.
