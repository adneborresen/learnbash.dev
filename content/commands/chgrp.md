---
title: chgrp
description: Changes which group a file or folder belongs to, so that a team can share it.
category: Permissions and users
keywords: [change group, share files with a group, group ownership, team folder]
usage: chgrp [OPTION]... GROUP FILE...
options:
  - flags: ["-R", "--recursive"]
    text: Change folders and everything inside them.
  - flags: ["-v", "--verbose"]
    text: Say for every file which group it had and which it has now.
  - flags: ["-c", "--changes"]
    text: Say what happened only for the files whose group really changed.
  - flags: ["-h", "--no-dereference"]
    text: Change a symbolic link itself instead of the file it points to.
  - flags: ["--reference"]
    arg: FILE
    text: Give the files the same group as this file.
related: [commands/chown, commands/chmod, commands/groups, commands/usermod, guides/permissions]
exercises: [the-team-folder, shared-project, cannot-write-together]
setup: |
  allow_sudo
  groupadd shopteam
  groupadd accounts
  usermod -aG shopteam learner
  mkdir -p catalogue
  echo 'lamp 29' > catalogue/lamps.txt
  echo 'desk 199' > catalogue/desks.txt
  echo 'rota' > rota.txt
  chmod 640 rota.txt catalogue/*.txt
  touch -d '2025-03-02 09:00' rota.txt catalogue/lamps.txt catalogue/desks.txt
---

## Hand a file to a group

Every file belongs to one user and to one group. `chgrp` changes the group:

```run
sudo chgrp shopteam rota.txt
ls -l rota.txt
```

```output
-rw-r----- 1 learner shopteam 5 Mar  2  2025 rota.txt
```

Now every member of `shopteam` may read `rota.txt`: the middle three letters, `r--`, are the
group's permissions. `chgrp` doesn't change those. If the team should also edit the file, add
`chmod g+w rota.txt`.

`chown :shopteam rota.txt` does exactly the same as `chgrp shopteam rota.txt`.

## With or without sudo

You may change the group of your own files, but only to a group you're a member of. For any other
group you need `sudo`:

```run
chgrp accounts rota.txt
```

```output
chgrp: changing group of 'rota.txt': Operation not permitted
```

`groups` shows which groups you are in. If you were added to one a moment ago, it only counts after
your next login.

## A folder a team works in

`-R` changes the files that are there now:

```run
sudo chgrp -R shopteam catalogue
sudo chmod -R g+rwX catalogue
find catalogue -printf '%M %g %p\n' | sort -k 3
```

```output
drwxrwxr-x shopteam catalogue
-rw-rw---- shopteam catalogue/desks.txt
-rw-rw---- shopteam catalogue/lamps.txt
```

New files still get the main group of whoever creates them. `chmod g+s` on the folder (the "setgid bit")
makes them inherit the folder's group:

```run
echo 'chair 89' > catalogue/before.txt
sudo chmod g+s catalogue
echo 'chair 89' > catalogue/after.txt
stat -c '%G %n' catalogue/before.txt catalogue/after.txt
```

```output
learner catalogue/before.txt
shopteam catalogue/after.txt
```

## Usual mistakes

- **The group is right, but members still can't write.** The group needs `w`: `chmod g+w`. New files
  usually don't have it; `umask 002` changes that for the files you create.
- **Members can't reach the file.** They also need `x` on every folder on the way to it.
- **"invalid group"**: there is no such group. `getent group` lists those that exist, `groupadd`
  creates one.
