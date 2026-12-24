---
title: "permission denied while trying to connect to the Docker daemon socket"
description: "Only root and the group docker may talk to Docker. How to add your user, why it needs a new login, and what this group is allowed to do."
category: Files and permissions
keywords: ["permission denied while trying to connect to the docker API at", "docker without sudo", "add user to docker group", "docker.sock permission denied", "Cannot connect to the Docker daemon", "Is the docker daemon running", "failed to connect to the docker API", "docker group root", "docker rootless", "docker compose permission denied", "jenkins docker permission denied", "Error loading config file"]
related: [errors/permission-denied, commands/usermod, commands/groups, errors/service-failed, guides/scripts-in-containers-and-ci, guides/docker-basics]
exercises: [a-new-colleague, who-am-i]
---

## What it means

```
$ docker ps
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
```

The command `docker` does nothing itself. It passes your wish on to a service, the *Docker daemon*, which runs as root. The way there is a
special file, the socket `/var/run/docker.sock`, and you aren't allowed to use it. (This practice machine has no Docker, so the examples
can't be run here.)

Older versions say it with more words:

```
Got permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock: Get "http://%2Fvar%2Frun%2Fdocker.sock/v1.24/containers/json": dial unix /var/run/docker.sock: connect: permission denied
```

## Who may use it?

```
$ ls -l /var/run/docker.sock
srw-rw---- 1 root docker 0 Mar  2 08:14 /var/run/docker.sock
$ id
uid=1000(ada) gid=1000(ada) groups=1000(ada),27(sudo)
```

The `s` at the beginning stands for a socket. The owner `root` and the group `docker` may read and write, everybody else nothing. Ada isn't
in the group `docker`.

For a single command, `sudo docker ps` is enough.

## Join the group docker

**Before you do this:** whoever is in this group can do everything on the machine that root can, without a password. It takes one line to start a
container that sees and changes all files of the machine. On your own computer, where you may use `sudo` anyway, that's usually fine. On a
server, add only people to whom you'd also give root.

```sh
sudo usermod -aG docker "$USER"
```

The group counts from the next login. Log out and in again, then try it:

```sh
docker ps
```

If you don't want to log out now, `newgrp docker` starts a shell that has the group already. That's only for this one terminal.

If there's no group of this name, create it with `sudo groupadd docker` and run `sudo systemctl restart docker`. The socket then belongs to it.
Docker from the snap store comes without the group. There, the second command is `sudo snap disable docker`, then `sudo snap enable docker`.

## You're in the group, and it still doesn't work

`id` without a name shows the groups that this terminal has, `id ada` those that Ada will have at the next login:

```sh
id -nG
id -nG "$USER"
```

If `docker` is only in the second list, the terminal is from before the change. Closing the window isn't always enough:

- On a desktop, log out of the whole session, or restart the computer.
- `tmux` keeps its old groups until its server ends: `tmux kill-server` closes all its windows.
- In WSL, `wsl --shutdown` in PowerShell ends everything.
- A service such as Jenkins needs a restart: `sudo systemctl restart jenkins`. The group belongs to its user:
  `sudo usermod -aG docker jenkins`.

## Without root's rights

Docker can also run completely as your own user, in *rootless mode*. A container can then do no more than you can, and nobody needs the group.
[Docker's documentation](https://docs.docker.com/engine/security/rootless/) describes how to set it up and what doesn't work in it. Podman, which
understands nearly the same commands, works like that from the beginning.

## Inside a container

Tools that start containers themselves get the socket from outside, with `-v /var/run/docker.sock:/var/run/docker.sock`. What counts there is the
**number** of the group, not its name. Give it to the container:

```sh
docker run --group-add "$(stat -c %g /var/run/docker.sock)" \
  -v /var/run/docker.sock:/var/run/docker.sock ci-tools
```

Such a container has the rights of root on the machine, as above. Do this only with images that you trust that far.

## Cannot connect to the Docker daemon

```
Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?
```

This is another problem, and `sudo` doesn't help: nobody is listening. Newer versions say `failed to connect to the docker API … check if the
path is correct and if the daemon is running`. Look at the service and start it, also for every boot from now on:

```sh
systemctl status docker
sudo systemctl enable --now docker
```

If it doesn't start, [read why](/errors/service-failed/). With Docker Desktop, start the program; in WSL, also switch on your Linux in its settings
under *WSL integration*. If the message shows another address, `docker context ls` and `echo "$DOCKER_HOST"` tell where it comes from.

## Usual mistakes

- **`chmod 666 /var/run/docker.sock`.** That gives root to every user and every program on the machine. It doesn't last either: at the next
  start of the machine, the socket is created anew.
- **`usermod -G docker` without `-a`** takes you out of all other groups, also out of `sudo`.
- **`Error loading config file: open /home/ada/.docker/config.json: permission denied`** is only a warning. The file belongs to root, because
  somebody ran `docker` with `sudo` before. Take it back: `sudo chown -R "$USER" ~/.docker`.
