---
title: nc
description: Opens a plain network connection, to test whether a port is reachable or to send data by hand.
category: Network
keywords: [netcat, check port, port open, test connection, telnet alternative, listen on port, is the port open, port is open]
usage: nc [OPTION]... HOST PORT
options:
  - flags: ["-z"]
    text: Only check whether the port accepts a connection, without sending anything.
  - flags: ["-v"]
    text: Say whether the connection worked.
  - flags: ["-w"]
    arg: SECONDS
    text: Give up after this many seconds.
  - flags: ["-l"]
    text: Wait for a connection instead of making one.
  - flags: ["-k"]
    text: With -l, wait for the next connection when one has ended. Not every version has it.
  - flags: ["-p"]
    arg: PORT
    text: Use this port on your own side; together with -l, wait on it.
  - flags: ["-u"]
    text: Use UDP instead of TCP.
  - flags: ["-n"]
    text: Take only addresses, and don't look up names.
related: [commands/ss, commands/nmap, commands/tcpdump, guides/website-is-down, errors/connection-refused]
exercises: [wait-for-port]
setup: |
  host_names web01
  mkdir -p /srv/www
  echo 'Welcome to the shop' > /srv/www/index.html
  start_web_server /srv/www 80
---

## Is the port open?

```run
nc -zv web01 80
```

```output
web01 (127.0.0.1:80) open
```

`-z` only knocks and hangs up again, `-v` says how it went. `web01` is this practice machine under a
second name. On Debian and Ubuntu the answer reads
`Connection to web01 (127.0.0.1) 80 port [tcp/http] succeeded!`.

For a closed port, most versions say "Connection refused". The one on this machine says nothing; there,
look at the exit status.

`nc` needs a host **and** a port, with a space between them, not a colon.

## In scripts

The exit status is enough. `-w` sets a limit, because a firewall may drop the request without any
answer:

```run
for port in 80 443; do
  if nc -z -w 2 web01 "$port"; then
    echo "$port is open"
  else
    echo "$port is closed"
  fi
done
```

```output
80 is open
443 is closed
```

| What you see | What it means |
|---|---|
| open, succeeded | a program listens there and the way is free |
| "Connection refused" at once | the machine answers, but no program listens on the port |
| nothing until the time is up | a firewall drops the request, or the machine is off |

## Without nc

Some machines don't have it. Bash itself can open a connection:

```run
if timeout 2 bash -c '< /dev/tcp/web01/80'; then echo "80 is open"; fi
```

```output
80 is open
```

`/dev/tcp/HOST/PORT` isn't a real file, and other shells don't know it.

## Talk to a server by hand

What you send goes to the server as it is. This is a complete web request:

```run
printf 'GET / HTTP/1.0\r\n\r\n' | nc web01 80 | tail -n 1
```

```output
Welcome to the shop
```

For encrypted connections, `nc` isn't enough: use `curl`, or
`openssl s_client -connect web01.example.com:443`.

## Receive something

`-l` waits for a connection. To test whether a port gets through a firewall, listen on one machine and
send from the other. Here both are the same machine:

```run
nc -l -p 9000 < /dev/null > received.txt &
sleep 1
echo 'hello from the other side' | nc web01 9000
wait
cat received.txt
```

```output
...
hello from the other side
```

`&` starts the listener in the background, `sleep 1` gives it time to start, and `wait` waits until it has
saved everything. The data travels unencrypted, and anybody who reaches the port can connect. For real files use `scp`.

## Usual mistakes

- **There are several programs called `nc`.** Debian, Ubuntu and macOS use the OpenBSD version, where
  `nc -l 9000` listens, without `-p`. Fedora has `ncat`. This machine has BusyBox's. `-z`, `-v` and `-w`
  work in all of them, except that older versions of `ncat` have no `-z`.
- **It hangs after sending.** The other side hasn't closed the connection. Add `-w 2`, or press Ctrl+C.
- **`localhost` isn't open, `127.0.0.1` is.** `localhost` can also mean the IPv6 address `::1`, and the
  program listens only on the other one. `ss -ltn` shows it.
