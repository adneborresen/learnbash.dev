---
title: How do I find out what uses a port?
description: Find the program behind "Address already in use" with ss or lsof, see who started it, and stop it properly.
category: Network
keywords: [port already in use, address already in use, EADDRINUSE, who listens on port 8080, kill process on port, find process by port, open ports, free a port]
related: [commands/ss, commands/lsof, commands/kill, howto/stop-a-program-by-name, howto/wait-until-a-port-answers, howto/use-port-80-without-root]
exercises: [port-already-taken]
setup: |
  allow_sudo
  mkdir -p /srv/www
  echo 'Welcome to the shop' > /srv/www/index.html
  start_web_server /srv/www 8080
---

```run
sudo ss -ltnp 'sport = :8080'
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port    Process
LISTEN    0         0                127.0.0.1:8080             0.0.0.0:*        users:(("busybox-extras",pid=…,fd=3))
```

The last column has the name of the program and its process ID, `pid`. Here it's the small web server of this
practice machine. `sudo` is needed to see programs of other users. If only the heading appears, nothing listens
on this port.

`lsof` answers the same question. It's also there on a Mac, where `ss` is missing:

```run
sudo lsof -nP -iTCP:8080 -sTCP:LISTEN
```

```output
COMMAND   PID   USER FD   TYPE DEVICE SIZE/OFF NODE NAME
busybox-e … nobody 3u  IPv4    …      0t0  TCP 127.0.0.1:8080 (LISTEN)
```

## What is this program?

The name alone often says little: `node`, `java`, `python3`. `ps` shows the whole command line. With `-t`,
`lsof` prints only the process ID, so the two go together:

```run
sudo lsof -t -iTCP:8080 -sTCP:LISTEN | xargs ps -o user,args -p
```

```output
USER     COMMAND
nobody   busybox-extras httpd -p 127.0.0.1:8080 -u nobody -h /srv/www
```

`sudo ls -l /proc/PID/cwd` shows the folder it works in, usually the one it was started from.

## Free the port

First decide whether that program should be stopped at all. Perhaps it's right where it is, and yours should
take another port.

If it's an old copy that was left behind, end it with its process ID:

```sh
sudo kill PID
```

If it's a service, it comes back a moment later, because the system starts it again. `systemctl status PID`
tells you to which service it belongs. Then stop that: `sudo systemctl stop nginx`. If the name is
`docker-proxy`, the port belongs to a container: `docker ps` shows which one.

## In a script

`ss` succeeds even if it finds nothing, so look at whether it printed something. `-H` leaves out the heading:

```run
for port in 8080 9090; do
  if [[ -n $(ss -Hltn "sport = :$port") ]]; then
    echo "$port is in use"
  else
    echo "$port is free"
  fi
done
```

```output
8080 is in use
9090 is free
```

This needs no `sudo`, because it doesn't ask for the name of the program.

## Usual mistakes

- **The process column is empty.** The program belongs to somebody else, and you ran `ss` without `sudo`.
- **`kill -9` as the first choice.** The program can't save its work or clean up. `kill` without a number asks
  it to end.
- **Nothing is listed, but the message stays.** Perhaps it's a UDP port: use `ss -lunp`. Or the old program has
  only just ended and its connections still count; wait a minute.
- **`Permission denied` for port 80 or 443** is another problem. Ports below 1024 are normally for root.
  [How to use them without root](/howto/use-port-80-without-root/).
