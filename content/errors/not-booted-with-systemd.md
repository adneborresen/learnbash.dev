---
title: "System has not been booted with systemd as init system"
description: "systemctl has nobody to talk to: you're in a container, in WSL or on a Linux without systemd. How to start a service there."
category: Running commands
keywords: ["Failed to connect to bus: Host is down", "systemctl: command not found", "systemctl in docker container", "systemctl in wsl", "enable systemd wsl", "ubuntu wsl systemctl not working", "Failed to connect to bus: No medium found", "XDG_RUNTIME_DIR not defined", "Running in chroot, ignoring command", "start service without systemd", "alpine systemctl", "Failed to connect to bus: No such file or directory"]
related: [commands/systemctl, guides/scripts-in-containers-and-ci, guides/run-a-script-as-a-service, errors/service-failed, commands/ps]
exercises: []
---

## What it means

```
$ sudo systemctl start nginx
System has not been booted with systemd as init system (PID 1). Can't operate.
Failed to connect to bus: Host is down
```

The first process of a Linux system starts all others. On most servers and desktops, that's systemd, and `systemctl` only passes your
wish on to it. Here, another program was started first, so there's nobody to receive it. `timedatectl`, `hostnamectl` and `loginctl` give the
same message for the same reason. Newer versions, as in Ubuntu 26.04, begin the second line with `Failed to connect to system scope bus`.

Nothing is broken, and installing the package `systemd` doesn't help: it has to be the first process, not only be there.

## Which one is the first?

The first process always has the number 1:

```run
ps -p 1 -o comm=
```

```output
init
```

| It says | You are |
|---|---|
| `systemd` | On a system where `systemctl` works |
| `init` | In WSL without systemd (perhaps `init(Ubuntu)`), on Alpine, or on another system with its own way to start services. This practice machine is one |
| `bash`, `sh`, `nginx` or another program | In a container. The container was made for this one program |

Many containers have no `ps`, or a smaller one. There, `cat /proc/1/comm` says the same.

On systems that never have systemd, the command itself is missing as well:

```run
systemctl start nginx
```

```output
-bash: systemctl: command not found
```

## In WSL

WSL 2 can start systemd, but older installations don't do it by themselves. Write these two lines into `/etc/wsl.conf`, inside Linux:

```sh
sudo nano /etc/wsl.conf
```

```ini
[boot]
systemd=true
```

Then end WSL and start it again. This has to be done in PowerShell or in the Windows prompt, and closes all Linux windows:

```
wsl --shutdown
```

`ps -p 1 -o comm=` now answers `systemd`. If it still says `init`, your WSL is too old, or your Linux still runs in WSL 1. In PowerShell,
`wsl --update` brings the newest version, `wsl -l -v` shows which one each Linux uses, and `wsl --set-version Ubuntu 2` changes it.

Without systemd, `sudo service nginx start` works for many services in WSL. You have to do it again after each start of WSL.

## In a Docker container

A container doesn't start a whole system. It runs one program and ends with it. So don't start a service in it, start the program itself,
in the foreground:

```dockerfile
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y nginx
CMD ["nginx", "-g", "daemon off;"]
```

Many servers go to the background by themselves, and then the container ends at once. They all have an option against that:

| Program | In the foreground |
|---|---|
| nginx | `nginx -g 'daemon off;'` |
| Apache | `apachectl -D FOREGROUND` |
| SSH server | `/usr/sbin/sshd -D`. It needs the folder `/run/sshd` |
| cron on Debian and Ubuntu | `cron -f` |

For the usual programs you don't have to build anything: `docker run nginx` starts an image in which this is done already.

`RUN systemctl enable nginx` in a Dockerfile has no effect on the container either, for the same reason. If you need several services, take a
container for each, for example with Docker Compose.

If you only want to try something in a container that's running, `service nginx start` often does it. The guide [Shell scripts in containers
and CI](/guides/scripts-in-containers-and-ci/) shows how a start script passes on to the program.

## On Alpine and other systems without systemd

They have the same steps with other commands:

| | systemd | OpenRC (Alpine) | Devuan and other systems with `service` |
|---|---|---|---|
| Start | `systemctl start nginx` | `rc-service nginx start` | `service nginx start` |
| Look | `systemctl status nginx` | `rc-service nginx status` | `service nginx status` |
| At every boot | `systemctl enable nginx` | `rc-update add nginx` | `update-rc.d nginx defaults` |

An Alpine **container** doesn't have OpenRC either. There, the section about Docker applies.

## In a script

A script that runs in containers too can ask first. This folder exists only where systemd is the first process:

```run
if [ -d /run/systemd/system ]; then
  echo "using systemctl"
else
  echo "no systemd here"
fi
```

```output
no systemd here
```

It's better than `command -v systemctl`: the command can be installed where nobody listens to it.

## Usual mistakes

- **Installing `systemd` in the container.** The first process stays the same, and the message too.
- **`docker run --privileged` with systemd inside**, copied from the web. Possible, but such a container may do nearly everything on the
  machine it runs on. For a full system with services, a virtual machine is the better tool.
- **`Failed to connect to bus: No medium found`** is another problem, and so is `$DBUS_SESSION_BUS_ADDRESS and $XDG_RUNTIME_DIR not defined`.
  `systemctl --user` prints them after `su` or `sudo -u`: only a real login starts the user's own services. Log in as this user, for
  example with `ssh`.
- **`systemctl start` in a [`chroot`](/commands/chroot/)**, when you repair a system from a rescue disk. It only says `Running in chroot, ignoring command 'start'`.
  But `systemctl enable` works there, and the service starts at the next real boot.
