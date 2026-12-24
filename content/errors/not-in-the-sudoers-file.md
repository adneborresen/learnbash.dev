---
title: "is not in the sudoers file"
description: Your user isn't allowed to use sudo on this machine. An administrator has to add it to the right group.
category: Files and permissions
keywords: ["This incident will be reported", "This incident has been reported to the administrator", "user is not in the sudoers file", "is not allowed to execute", "add user to sudo", "wheel group", "visudo", "usermod: command not found", "I'm sorry. I'm afraid I can't do that"]
related: [commands/sudo, commands/usermod, commands/su, commands/id]
exercises: [borrowed-powers, a-new-colleague]
---

## What it means

```run
sudo ls /root
```

```output
learner is not in the sudoers file.
This incident has been reported to the administrator.
```

`sudo` runs a command with the rights of root, but only for users who are listed in the file
`/etc/sudoers`, by name or through a group. Yours isn't one of them. Elsewhere, `sudo` asks for your
password first, and it was right: otherwise you would see `Sorry, try again.`

The "incident" is a line in a log file or a mail to root. Older versions say
`This incident will be reported.` On your own machine, nobody else ever sees it.

Ubuntu 26.04 has a [new version of `sudo`](/guides/ubuntu-26-04/), which says the same in other words:

```
sudo: I'm sorry ada. I'm afraid I can't do that
```

`Sorry, user ada is not allowed to execute … as root` is different: this user may use `sudo`, but only
for certain commands. `sudo -l` lists them.

## Look at your groups

On most systems, `sudo` is allowed for everybody in one group: `sudo` on Debian and Ubuntu, `wheel` on
Fedora and Red Hat, `admin` on a Mac. On Arch and Alpine it's also `wheel`, but only after you remove the
`#` in front of the `%wheel` line with `visudo`.

```run
id
```

```output
uid=1000(learner) gid=1000(learner) groups=1000(learner)
```

Neither group is there. `sudo` itself has to be installed, too, which it isn't on every small system.

## On a machine that isn't yours

Ask the administrator, and say what you need to do. Often there is a smaller solution than full rights:
membership of a group, or permission for a single command.

## On your own machine

You need root once, to give your user the right. Then log out and in again: a new group only counts for
new logins.

**You know the password of root.** This is the usual case after installing Debian, when you gave root a
password:

```sh
su -
usermod -aG sudo ada      # Debian, Ubuntu
usermod -aG wheel ada     # Fedora, Red Hat, Arch
exit
```

Both dashes matter. Without the `-` after `su`, Debian answers `usermod: command not found`. Without
`-a`, `usermod -G` removes the user from all other groups.

**Another user may use sudo.** Log in as that user and run `sudo usermod -aG sudo ada`.

**Nobody can.** This happens when the last administrator was taken out of the group by mistake. Start
the machine [in recovery mode](/howto/forgotten-password/), which gives you a root shell, and run the `usermod` command there. In a
cloud, use the provider's web console.

Check the result after the new login:

```sh
sudo -l
```

```
User ada may run the following commands on laptop:
    (ALL : ALL) ALL
```

## Allow only one command

The group gives all rights. For a colleague who only has to restart the web server, an entry of its own
is safer. Edit it with `visudo`, which checks the file before it saves:

```sh
sudo visudo -f /etc/sudoers.d/webteam
```

```
%webteam ALL=(root) /usr/bin/systemctl restart nginx
```

`%` stands for a group. Now everybody in `webteam` can run exactly this command.

## Usual mistakes

- **Editing `/etc/sudoers` with an ordinary editor.** After a typing mistake, the rule doesn't work, and
  versions of `sudo` before 1.9.3 then refuse to work for everybody, also for you. `visudo` prevents that.
- **`sudo` for your own files.** In your home folder you don't need it. If something there says
  `Permission denied`, see [that page](/errors/permission-denied/).
- **Trying it again with `sudo su`.** It needs the same right. `su -` alone asks for the password of
  root instead.
