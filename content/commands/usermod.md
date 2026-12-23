---
title: usermod
description: Changes an existing user account, most often to add a user to a group.
category: Permissions and users
keywords: [add user to group, change shell, rename user, lock account, "usermod -aG", change home directory, add user with sudo rights, "user is currently used by process"]
usage: usermod [OPTION]... USER
options:
  - flags: ["-a", "--append"]
    text: Keep the groups the user already has; always use it together with -G.
  - flags: ["-G", "--groups"]
    arg: GROUPS
    text: Set the user's extra groups, separated by commas. Without -a, all others are removed.
  - flags: ["-r", "--remove"]
    text: Take the user out of the groups given with -G and keep the others.
  - flags: ["-g", "--gid"]
    arg: GROUP
    text: Change the user's main group.
  - flags: ["-s", "--shell"]
    arg: SHELL
    text: Change the shell the user gets at login.
  - flags: ["-L", "--lock"]
    text: Lock the user's password, so that nobody can log in with it.
  - flags: ["-U", "--unlock"]
    text: Unlock the user's password again.
  - flags: ["-e", "--expiredate"]
    arg: DATE
    text: Close the account on this day; 1 closes it at once, and an empty text removes the date.
  - flags: ["-l", "--login"]
    arg: NAME
    text: Rename the user.
  - flags: ["-d", "--home"]
    arg: FOLDER
    text: Change the user's home folder; add -m to move the files there too.
  - flags: ["-m", "--move-home"]
    text: Move the contents of the home folder to the new place given with -d.
  - flags: ["-c", "--comment"]
    arg: TEXT
    text: Change the person's full name or the note.
  - flags: ["-u", "--uid"]
    arg: NUMBER
    text: Change the user's number; files outside the home folder keep the old one.
related: [commands/groups, commands/useradd, commands/passwd, commands/groupadd, guides/permissions]
exercises: [a-new-colleague]
setup: |
  allow_sudo
  groupadd shopteam
  groupadd accounts
  useradd -m -s /bin/bash -G shopteam ada
---

## Add a user to a group

```run
sudo usermod -aG accounts ada
id -Gn ada
```

```output
ada shopteam accounts
```

`-G` gives the groups and `-a` (append) keeps the ones the user already has. Always type them
together: `-aG`. Several groups are separated by commas, without spaces.

If Ada is logged in, she has to log out and in again before the new group counts.

The same command gives somebody the right to use `sudo`: the group is called `sudo` on Debian and Ubuntu,
`wheel` on Fedora and Red Hat. Such a user can do everything root can.

## What happens without -a

```run
sudo usermod -G users ada
id -Gn ada
```

```output
ada users
```

`shopteam` and `accounts` are gone: `-G` alone means "exactly these". On a server, that way people
remove themselves from the `sudo` group and lock themselves out. Look with `id` before and after.

To take somebody out of one group on purpose, use `-rG`. Older systems don't have it; there,
`sudo gpasswd -d ada users` does the same.

```run
sudo usermod -rG users ada
id -Gn ada
```

```output
ada
```

## Change the shell

```run
sudo usermod -s /bin/sh ada
getent passwd ada
```

```output
ada:x:1001:1003::/home/ada:/bin/sh
```

It applies from the next login on. Users can change their own shell with `chsh`.

## Close an account for now

```run
sudo usermod -L ada
sudo passwd -S ada
```

```output
ada L …
```

The `L` says the password is locked. A login with an **SSH key usually still works**. To close the
account completely, let it expire: `sudo usermod -e 1 ada`. `usermod -U` and `usermod -e '' ada` open it
again.

## Rename a user

The name, the home folder and the user's own group are three separate things:

```sh
sudo usermod -l adam ada
sudo usermod -d /home/adam -m adam
sudo groupmod -n adam ada
```

## Usual mistakes

- **`-G` without `-a`**, as above.
- **"group 'accounts' does not exist"**: create it first with `groupadd`, or check the spelling with
  `getent group`.
- **"user ada is currently used by process …"**: Ada is still logged in, or a program runs as her.
  Changing the name, the number or the home folder has to wait until that ends.
- **Changing the number with `-u`.** Files outside the home folder keep the old number and then
  belong to nobody. Find them with `sudo find / -xdev -nouser`.
