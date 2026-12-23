---
title: Docker from the command line
description: "Images and containers, the commands for every day, ports, files that stay, your own image, Compose, and how to clean up. For people who know the shell."
category: Work on servers
keywords: [docker, docker compose, container, docker tutorial, docker run, docker exec, docker logs, dockerfile, docker volume, podman, "port is already allocated", install docker on ubuntu, "OCI runtime exec failed", "executable file not found in $PATH", "The container name is already in use by container"]
related: [guides/scripts-in-containers-and-ci, errors/docker-permission-denied, guides/processes-and-signals, guides/disk-full, commands/ufw]
exercises: [works-here-not-there, what-is-running]
---

A program needs more than its own file: libraries, settings, the right versions of everything. Docker puts all of it into one package,
which then runs the same way on every machine. You start it with one command, and when you delete it, nothing of it is left behind.

(The practice machine on this site has no Docker. We ran the examples on this page on an Ubuntu machine with Docker 29.)

## Two words: image and container

- An **image** is the package: a small Linux file system with a program in it. It never changes.
- A **container** is what you get when you start an image: a running program that sees only the files of its image.

You can start ten containers from one image. Each has its own files, and none of them sees the others.

A container isn't a whole computer. It has no kernel of its own: its program is an ordinary process on your machine, which you find with
`ps`. It just can't see the rest. That's why it starts in less than a second.

```
$ docker run --rm alpine:3 cat /etc/os-release
NAME="Alpine Linux"
ID=alpine
VERSION_ID=3.25.1
…
```

This was an Ubuntu machine. For a moment, `cat` ran in another system. `alpine` is the name of the image and `3` its version. If the
image isn't there yet, `docker run` downloads it from hub.docker.com. `--rm` deletes the container when the program ends.

## Install it

| System | Command |
|---|---|
| Ubuntu | `sudo apt install docker.io docker-compose-v2` |
| Mac and Windows | Docker Desktop, from docker.com |

Then try `sudo docker run hello-world`. If it works only with `sudo`, see
[permission denied while trying to connect](/errors/docker-permission-denied/): it tells you how to change that, and what it means.

Fedora and Red Hat come with **podman** instead. It understands the same commands: read `podman` wherever this page says `docker`.

## Look around in another system

```sh
docker run --rm -it debian:stable-slim bash
```

`-it` connects your terminal with the program. You are root in a fresh Debian. Try whatever you like, and leave with `exit`: your own
system has noticed nothing. It's also the quickest way to test a script on another system or with
[another version of Bash](/guides/bash-versions/).

## A program that keeps running

A web server doesn't end by itself, so it goes into the background with `-d`:

```
$ docker run -d --name shop -p 127.0.0.1:8080:80 nginx:alpine
719a976bad40e87fc6f4737e49718c6798223325c4e4f884f94c3c426f1439cc
$ curl -s localhost:8080 | head -4
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
```

`-p 127.0.0.1:8080:80` connects port 8080 of your machine with port 80 in the container. First yours, then the one inside. Without `-p`,
nobody outside reaches the program.

These are the commands for every day:

| Command | What it does |
|---|---|
| `docker ps` | Lists the running containers. With `-a` also those that have ended |
| `docker logs shop` | What the program has printed. `-f` goes on showing new lines |
| `docker exec -it shop sh` | A shell inside the running container |
| `docker stop shop` | Ends it. Its files are still there |
| `docker start shop` | Starts it again |
| `docker rm shop` | Deletes the container with its files. `-f` also if it's running |

If a container ends at once, `docker ps` doesn't show it. `docker ps -a` does, with its exit status, and `docker logs` says why.

## Open to the whole world

**Without an address, `-p 8080:80` opens the port on all network cards of your machine, and `ufw` doesn't stop it.** Docker writes its own
rules into the firewall, and they come before those of `ufw`. Databases have ended up on the internet that way.
So put `127.0.0.1:` in front, and let only a web server such as nginx speak to the outside.

## Files that should stay

What a program writes goes into its container, and is gone with it:

```
$ docker run --rm alpine:3 sh -c 'echo hello > /note.txt; cat /note.txt'
hello
$ docker run --rm alpine:3 cat /note.txt
cat: can't open '/note.txt': No such file or directory
```

There are two ways to keep files. Both are written with `-v`.

**A folder of your machine**, for files that you edit yourself:

```sh
docker run -d --name web -p 127.0.0.1:8081:80 -v "$PWD/site":/usr/share/nginx/html:ro nginx:alpine
```

The folder `site` now stands in the place that nginx reads. If you change a file, the website changes with it. `:ro` means that the
container may only read.

**A volume**, for the data of a program such as a database. Docker looks after the place, and you only give it a name:

```
$ docker run --rm -v prices:/data alpine:3 sh -c 'echo apples 4 > /data/list.txt'
$ docker run --rm -v prices:/data alpine:3 cat /data/list.txt
apples 4
```

What often goes wrong with folders:

- **A mistyped path isn't an error.** Docker makes an empty folder with that name, and the program finds nothing.
- **A path in this folder begins with `./`.** Docker takes `-v site:/data` for a volume with the name `site`.
- **New files belong to root**, because the program inside usually runs as root. `-u "$(id -u):$(id -g)"` runs it as you.

## Your own image

A `Dockerfile` says how an image is made. This one takes Debian and adds a script:

```dockerfile
FROM debian:stable-slim
COPY --chmod=755 prices.sh /usr/local/bin/prices
CMD ["prices"]
```

`docker build` makes the image, and `-t` gives it a name. The dot is the folder that `COPY` takes its files from:

```
$ docker build -t prices .
$ docker run --rm -v ./list.txt:/data/list.txt:ro prices
apples 4
pears 5
cherries 9
```

If the image needs more programs, install them in one line, so that the lists of packages don't stay in the image:

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends jq && rm -rf /var/lib/apt/lists/*
```

After a change, Docker runs only the lines from there on again. So put what changes most often at the end. More about the start
script, signals and secrets is in [shell scripts in containers and CI](/guides/scripts-in-containers-and-ci/).

## Several containers: Compose

Long `docker run` lines are hard to remember. Write them into a file `compose.yaml`:

```yaml
services:
  web:
    image: nginx:alpine
    ports:
      - "127.0.0.1:8082:80"
    volumes:
      - ./site:/usr/share/nginx/html:ro
    restart: unless-stopped
  check:
    image: alpine:3
    command: sh -c 'while sleep 60; do wget -q -O - http://web; done'
```

`docker compose up -d` starts all of it. Run it again after a change, and only the changed ones start anew. `docker compose ps`,
`docker compose logs -f` and `docker compose exec web sh` work as above. `docker compose down` stops and deletes the containers. Volumes
with a name stay, unless you add `-v`.

- **The name of a service is its address.** `check` reaches the web server as `http://web`. `localhost` would be the container itself.
- `restart: unless-stopped` starts it again after a crash and after a restart of the machine.

Older instructions say `docker-compose` with a dash. It's the same program in its old version.

## Clean up

Old images and containers fill the disk. `docker system df` shows how much, and how much of it nobody uses:

```
$ docker system df
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          32        3         3.834GB   2.778GB (72%)
Containers      4         3         118.8kB   4.096kB (3%)
Local Volumes   1         0         9B        9B (100%)
Build Cache     13        0         661MB     12.29kB
```

```sh
docker system prune        # stopped containers, unused networks, images without a name
docker system prune -a     # also every image that no container uses
```

Both ask first. Files in a stopped container are lost with it. Volumes stay, and that's good: your data is in there. Think twice
before `docker volume prune -a`. It deletes every volume that no container uses at the moment.

What programs print is kept as well, without a limit if you don't set one, until the container is deleted. In `compose.yaml`, these
lines under a service keep at most 30 MB:

```yaml
    logging:
      options: { max-size: "10m", max-file: "3" }
```

## When it doesn't work

| Message | What it means |
|---|---|
| `port is already allocated` | Something else uses the port. Take another one: `-p 127.0.0.1:8090:80`, or [see what it is](/howto/what-uses-this-port/) |
| `The container name "/shop" is already in use` | An old container still has the name: `docker rm shop` |
| `exec: "bash": executable file not found in $PATH` | The image has no Bash. Try `sh` |
| `pull access denied for …, repository does not exist` | The name of the image is mistyped, or it's a private one |
| `cannot attach stdin to a TTY-enabled container because stdin is not a terminal` | `-t` in a script or cron job. Leave it out |
| [`permission denied while trying to connect`](/errors/docker-permission-denied/) | Your user may not talk to Docker |
| [`exec format error`](/errors/cannot-execute-binary-file/) | The image is for another kind of processor, for example from a Mac with an M chip |
| [`exec /start.sh: no such file or directory`](/errors/bad-interpreter/) | The first line of the script names a program that the image doesn't have |
