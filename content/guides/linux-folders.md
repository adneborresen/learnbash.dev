---
title: "The folders of Linux: what is where"
description: What /etc, /var, /usr, /tmp and the other folders of a Linux system are for, and where to look for settings, logs and programs.
category: Start here
keywords: [filesystem hierarchy, directory structure, root directory, /etc, /var/log, /opt, where are config files, where are programs installed, linux file system explained, home directory, "/proc", "/usr/bin vs /bin", "/dev"]
related: [commands/ls, commands/cd, guides/where-commands-come-from, commands/df]
exercises: [where-things-live, back-on-track]
setup: |
  mkdir -p notes
  printf 'call the printer\n' > notes/today.txt
---

Linux has no drive letters. There's one tree of folders, and it starts at `/`, called the *root*.
Every disk, USB stick and network drive appears somewhere inside that tree.

```run
ls /
```

```output
bin  etc   init  media  opt   root  sbin  sys  usr
dev  home  lib   mnt    proc  run   srv   tmp  var
```

All Linux systems share this plan, so you can find your way on a machine you've never seen. Only
details differ: this small one has a file `init`, which starts everything else, and no `/boot`.

## The ones you'll use

| Folder | What's in it |
|---|---|
| `/home` | One folder for each person: `/home/ada` |
| `/etc` | The settings of the system and its services, as text files |
| `/var` | What changes while the system runs: logs, mail, databases, caches |
| `/usr` | The installed programs and their files |
| `/tmp` | Files for the moment. Everybody may write here |
| `/root` | The home folder of the administrator. Not the same as `/` |

## Your own files: `/home`

Your home folder is the one place where you may do anything. The shell writes it as `~`:

```run
echo ~
ls -a ~
```

```output
/home/learner
.  ..  .bash_profile  .bashrc  notes
```

Names that start with a dot are hidden from a plain `ls`. In your home folder those are mostly the
settings of your programs, such as `.bashrc` for Bash. Newer programs keep theirs together in
`~/.config`.

## Settings: `/etc`

Everything about the machine itself is here, in text files. Nearly all of them can be read with `cat`
or `less`:

```run
cat /etc/hostname
ls -d /etc/ssh /etc/hosts
```

```output
learnbash
/etc/hosts  /etc/ssh
```

| File | Says |
|---|---|
| `/etc/hostname` | The name of the machine |
| `/etc/os-release` | Which Linux this is, and which version |
| `/etc/hosts` | Names for addresses, asked before the network is |
| `/etc/passwd`, `/etc/group` | The users and groups |
| `/etc/fstab` | Which disks are attached, and where |
| `/etc/ssh/sshd_config` | How people may log in |

Services have a folder of their own: `/etc/nginx`, `/etc/mysql`. Many also read all files from a
folder that ends in `.d`, so you can add a file instead of changing one that an update may replace.

Only the administrator can change things here. Make a copy first, for example
`sudo cp /etc/hosts /etc/hosts.bak`.

## What grows: `/var`

`/var/log` holds the logs, and it's the first place to look when something doesn't work. Which files
are there depends on the system: `syslog` or `messages` for the system, `auth.log` or `secure` for
logins, and a folder for each service, such as `nginx`. On systems with systemd, much of it is in
the journal instead. [Read logs](/guides/read-logs/) shows how to use both.

Websites are often in `/var/www`, databases in `/var/lib`. Because this folder grows, it's also the
usual reason for a [full disk](/guides/disk-full/).

## Programs: `/usr`, `/bin`, `/opt`

| Folder | Holds |
|---|---|
| `/usr/bin` | Nearly all commands |
| `/usr/sbin` | Commands for administrators |
| `/usr/local/bin` | Commands installed by hand. Updates leave them alone, so put your own scripts for everybody here |
| `/usr/lib`, `/usr/share` | Libraries, and shared files such as manual pages |
| `/opt` | Large programs that keep everything together in one folder |
| `~/bin` or `~/.local/bin` | Your own commands, for you alone |

`/bin`, `/sbin` and `/lib` used to be separate from their namesakes in `/usr`. On current Debian,
Ubuntu, Fedora and Arch, they are links to those. You never have to know where a command is, because
Bash looks for it. To find out anyway:

```run
type sort
```

```output
sort is /usr/bin/sort
```

## Files that aren't on the disk: `/dev`, `/proc`, `/sys`

On Linux, devices and information about the running system look like files, so ordinary commands can
read them.

`/dev` contains devices. A disk is `/dev/sda` or `/dev/nvme0n1`. Two aren't hardware at all:
[`/dev/null`](/syntax/dev-null/) swallows everything, and `/dev/zero` delivers endless zeros.

`/proc` has a folder for every running process, and files about the machine:

```run
head -n 1 /proc/meminfo
cat /proc/$$/comm
```

```output
MemTotal:          …kB
bash
```

(`$$` is the process number of your shell.) `/sys` is similar, for the kernel and the hardware. The
kernel makes up all of this when you look, so it takes no space.

## The rest

| Folder | What's in it |
|---|---|
| `/boot` | The kernel and what the machine needs to start |
| `/mnt`, `/media` | Where other disks and USB sticks appear |
| `/run` | Notes of running services since the last start, such as their process numbers |
| `/srv` | Files a server offers to others. Often empty |
| `/lost+found` | Pieces of files rescued after a crash, on ext4 disks |

`/tmp` is emptied when the machine starts, or after some days, depending on the system. `/var/tmp`
is for temporary files that should survive a restart. Never keep the only copy of something in
either.

## Two kinds of path

A path that starts with `/` starts at the root and means the same everywhere. Any other path starts
in the current folder. These name the same file:

```run
cat /home/learner/notes/today.txt
cat ~/notes/today.txt
cat notes/today.txt
```

```output
call the printer
call the printer
call the printer
```

In scripts and in cron jobs, use the kind with `/`: you can't be sure which folder they start in.

## Usual mistakes

- **`cd root`, `cd etc`** looks for a folder in the current one. Write `cd /etc`.
- **`/` and `/root`** are both called "root" when people talk. `/root` is only a home folder.
- **Saving your own work outside your home folder.** It fails with [permission
  denied](/errors/permission-denied/), and it should. `sudo` isn't the answer: your home folder is.
- **Cleaning up in `/usr` or `/var/lib` by hand.** Those files belong to installed programs. Remove
  them with the package manager.
