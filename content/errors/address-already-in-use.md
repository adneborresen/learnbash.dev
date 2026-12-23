---
title: "Address already in use"
description: Another program already listens on that port, often an earlier copy of the same one. Find it, then stop it or take another port.
category: Running commands
keywords: ["port already in use", EADDRINUSE, "listen EADDRINUSE: address already in use :::3000", "bind() to 0.0.0.0:80 failed (98: Address already in use)", "OSError: [Errno 98] Address already in use", "bind: address already in use", "port is already allocated", "java.net.BindException", "free a port"]
related: [howto/what-uses-this-port, commands/ss, commands/lsof, commands/kill, errors/connection-refused]
exercises: [port-already-taken, is-anybody-listening]
setup: |
  allow_sudo
  mkdir -p /srv/shop
  printf 'shop is open\n' > /srv/shop/index.html
  start_web_server /srv/shop 8080
---

## What it means

A program that waits for connections takes a port, and nobody else can take the same one while it runs.
On this page's machine, a web server has port 8080. `nc -l` would like to have it too:

```run
nc -l -p 8080
```

```output
nc: bind: Address in use
```

"Address" means the address and the port together. The words depend on the program. All of these are the
same message:

| Program | What it says |
|---|---|
| This machine | `Address in use` |
| Most others | `bind: Address already in use` |
| nginx | `bind() to 0.0.0.0:80 failed (98: Address already in use)` |
| Node | `Error: listen EADDRINUSE: address already in use :::3000` |
| Python | `OSError: [Errno 98] Address already in use` |
| Docker | `port is already allocated` |

## Who has the port?

```run
sudo ss -ltnp 'sport = :8080'
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port    Process
LISTEN    0         0                127.0.0.1:8080             0.0.0.0:*        users:(("busybox-extras",pid=…,fd=3))
```

The last column names the program and its process ID. Without `sudo`, it stays empty for the programs of other
users. A Mac has no `ss`; there, use `sudo lsof -nP -iTCP:8080 -sTCP:LISTEN`. More about both is in [What uses
this port?](/howto/what-uses-this-port/) What to do next depends on the program you find.

## It's an earlier copy of the same program

The most common case during development. Perhaps it still runs in the background or in another terminal, or you
left it with <kbd>Ctrl</kbd>+<kbd>Z</kbd>, which only pauses a program. It keeps its port:

```run
nc -l -p 9000 &
sleep 1
nc -l -p 9000
```

```output
[1] …
nc: bind: Address in use
```

`jobs` lists what this terminal has in the background, running or stopped:

```run
jobs
```

```output
[1]+  Running                 nc -l -p 9000 &
```

End it with its number, and the port is free again:

```run
kill %1
sleep 1
ss -Hltn 'sport = :9000' | wc -l
```

```output
...
0
```

A program that was started in another terminal isn't in this list. End it with <kbd>Ctrl</kbd>+<kbd>C</kbd> there,
or with `kill` and the process ID. If it was paused there, type `fg` first: a paused program doesn't react to
`kill PID` until it goes on.

## It's a service

A web server such as nginx is started by the system. If you start a second one by hand, it finds the port
taken by the first. To load new settings, restart the one that's there:

```sh
sudo systemctl restart nginx
```

To use the port for something else, stop it with `sudo systemctl stop nginx`. If you only end its process, the
system may start it again a moment later. Two web servers, such as `nginx` and `apache2`, can't both have port 80.
`sudo systemctl disable --now apache2` stops the one you don't need, and keeps it from starting with the machine.

If the name is `docker-proxy`, the port belongs to a container. `docker ps` shows which one, `docker stop NAME` ends
it.

## It's a program that should stay

Then give yours another port. The setting is often called `port`, `--port` or `PORT`. Everybody who
connects has to use the new number: `http://localhost:8081/`.

With `ssh -L 8080:localhost:80 web01`, the port on **your** computer is taken, the first number. `ssh` prints
`bind [127.0.0.1]:8080: Address already in use` and may log in all the same, but the tunnel is missing.
Choose another first number: `ssh -L 8081:localhost:80 web01`.

## The port isn't in the list

- **Right after a restart**, old connections count for one more minute. `ss -tan state time-wait` shows them.
  Most servers aren't bothered by that. If you wrote yours yourself, set the option `SO_REUSEADDR` before it
  takes the port.
- **It's a UDP port.** `ss -lunp` lists those. TCP and UDP ports with the same number are independent.
- **It's there with another address.** A program that wants `0.0.0.0:53` wants port 53 on all addresses. One that
  listens on `127.0.0.53:53`, as on Ubuntu, is enough to get in its way.

## Usual mistakes

- **`kill -9` without looking.** Read the name of the program first. It could be the database, and even a program
  that should go deserves a plain `kill`, so that it can clean up.
- **Starting the program with `sudo`.** That helps against `Permission denied` for ports below 1024. A port that
  is taken is taken for root as well.
- **Port 5000 or 7000 on a Mac.** AirPlay uses them. Take another port, or switch off the AirPlay Receiver in the
  system settings.
