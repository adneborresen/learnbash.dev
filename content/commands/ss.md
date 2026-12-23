---
title: ss
description: Shows which ports programs are listening on, and which connections are open.
category: Network
keywords: [open ports, which program uses port, port already in use, listening ports, netstat, network connections, check open ports, which ports are open, list open ports]
usage: ss [OPTION]... [FILTER]
options:
  - flags: ["-l", "--listening"]
    text: Show only ports that wait for connections.
  - flags: ["-t", "--tcp"]
    text: Show TCP, which is used by web servers, SSH and databases.
  - flags: ["-u", "--udp"]
    text: Show UDP, which is used by DNS and some video and game traffic.
  - flags: ["-n", "--numeric"]
    text: Show port numbers instead of names, such as 443 instead of https.
  - flags: ["-p", "--processes"]
    text: Show the program behind each port; for other users' programs, this needs sudo.
  - flags: ["-a", "--all"]
    text: Show listening ports and open connections.
  - flags: ["-s", "--summary"]
    text: Show only how many connections there are of each kind.
  - flags: ["-4", "--ipv4"]
    text: Show only IPv4.
  - flags: ["-6", "--ipv6"]
    text: Show only IPv6.
  - flags: ["-H", "--no-header"]
    text: Leave out the line with the names of the columns, for scripts.
related: [commands/lsof, commands/nc, commands/nmap, guides/website-is-down, errors/connection-refused]
exercises: [is-anybody-listening, port-already-taken]
setup: |
  allow_sudo
  mkdir -p /srv/www
  echo 'Welcome to the shop' > /srv/www/index.html
  start_web_server /srv/www 8080
---

## What is listening?

```run
ss -ltn
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port
LISTEN    0         0                127.0.0.1:8080             0.0.0.0:*
```

**l**istening, **t**cp, **n**umbers. Each line is a program that waits for connections. The number after
the last colon of "Local Address:Port" is its port, here 8080, a small web server.

On a real server the list is longer. This one has SSH (22), a website (80) and a PostgreSQL database
(5432):

```
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port
LISTEN    0         128                0.0.0.0:22               0.0.0.0:*
LISTEN    0         128                   [::]:22                  [::]:*
LISTEN    0         511                      *:80                     *:*
LISTEN    0         244              127.0.0.1:5432             0.0.0.0:*
```

## Which program is it?

Add `-p`, and `sudo` to see other users' programs:

```run
sudo ss -ltnp
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port    Process
LISTEN    0         0                127.0.0.1:8080             0.0.0.0:*        users:(("busybox-extras",pid=…,fd=3))
```

The last column has the program's name and process ID. That's the answer to "address already in use":
look for the port, then decide whether to stop that program or to choose another port.

For one port, use a filter:

```run
sudo ss -Hltnp 'sport = :8080' | grep -o '"[^"]*"'
```

```output
"busybox-extras"
```

## Who can reach it?

The address in front of the port decides:

| Local address | Reachable from |
|---|---|
| `127.0.0.1:5432` or `[::1]:5432` | only this machine itself |
| `0.0.0.0:80` | everywhere, over IPv4 |
| `[::]:80` | everywhere, over IPv6 |
| `*:80` | everywhere, over IPv4 and IPv6 |
| `192.168.1.20:80` | that one network |

This explains two common problems. A website that works on the server but not from outside often listens
only on `127.0.0.1`. And a database on `0.0.0.0` can be reached from everywhere, unless a firewall
protects it.

## Open connections

Without `-l`, `ss` shows connections that exist right now:

```sh
ss -tn
ss -tn state established '( dport = :5432 )'
```

The second shows only this machine's connections to a PostgreSQL database. `ss -s` counts them all.

## In scripts

```run
for port in 8080 9090; do
  if ss -Hltn "sport = :$port" | grep -q .; then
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

`ss` itself succeeds even when nothing matches, so check whether it printed anything.

## Usual mistakes

- **The Process column is empty.** It belongs to another user. Use `sudo`.
- **The port isn't in the list.** Then nothing listens there: the service didn't start, or uses another
  port. Look at its log.
- **`-n` left out.** Then you see `http-alt` instead of `8080`, and searching for the number finds
  nothing.
- **`netstat -tulpn`** from older guides shows nearly the same. On many systems it isn't installed any
  more; `ss -tulpn` takes the same letters. macOS has no `ss`: use `lsof -nP -iTCP -sTCP:LISTEN`.
