---
title: "Connection refused"
description: The other computer answered, but no program is listening on that port. The service isn't running, or it uses another port or address.
category: Running commands
keywords: ["Failed to connect to localhost port 80", "Could not connect to server", "Couldn't connect to server", "connect to host port 22: Connection refused", ECONNREFUSED, "curl: (7)", "connection timed out"]
related: [commands/ss, commands/curl, commands/ssh, guides/website-is-down]
exercises: [is-anybody-listening, ask-the-server]
setup: |
  mkdir -p /srv/shop
  printf 'shop is open\n' > /srv/shop/index.html
  start_web_server /srv/shop 8080
  allow_sudo
  host_names web01
---

## What it means

```run
ssh web01
```

```output
ssh: connect to host web01 port 22: Connection refused
```

The name was found and the computer is on: it answered at once, with "no". Nearly always, that means
that no program listens on port 22 there. (Some firewalls answer the same way. So does [`fail2ban`](/howto/stop-password-guessing-on-ssh/) on Ubuntu, for some
minutes, after you typed a wrong password too often.) Newer versions of `curl` use other words:

```run
curl http://localhost/
```

```output
curl: (7) Failed to connect to localhost port 80 after … ms: Could not connect to server
```

With `curl -v`, the usual words appear as well: `connect to 127.0.0.1 port 80 … failed: Connection
refused`.

A connection that hangs for a long time and ends with `Connection timed out` is a different case: there
was no answer at all, usually because of a firewall or a wrong address.
With [`No route to host`](/errors/no-route-to-host/), the machine is off, or a firewall says no.

## Which ports are open?

Ask on the machine that should answer, not on yours. `ss -ltn` lists the ports that programs listen on:

```run
ss -ltn
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port
LISTEN    0         …                127.0.0.1:8080             0.0.0.0:*
```

There is one, on port 8080. Port 80, which `http://` addresses mean when they don't name one, isn't in
the list, and neither is 22. With `sudo` and `-p` you also see which program it is:

```run
sudo ss -ltnp | grep 8080
```

```output
LISTEN 0      …          127.0.0.1:8080      0.0.0.0:*    users:(("busybox-extras",pid=…,fd=3))
```

## The port is another one

Give the port in the address:

```run
curl http://localhost:8080/
```

```output
shop is open
```

For `ssh` it's `ssh -p 2222 web01`, for `scp` a capital letter: `scp -P 2222`.

## Nothing is listening

Then the service isn't running. On most servers systemd manages them:

```sh
systemctl status nginx
sudo systemctl start nginx
sudo journalctl -u nginx -n 50
```

If it stops again right after starting, the last lines of its log say why: often a mistake in its
settings, or `Address already in use`, when another program has the port.

A service that has just been started may need a few seconds before it listens. In a script, try again
until it answers:

```run
for try in 1 2 3 4 5; do
  curl -s -o /dev/null http://localhost:8080/ && echo "up" && break
  sleep 1
done
```

```output
up
```

## It works on the server, but not from outside

Look at the address in front of the port in the output of `ss`:

| Local address | Who can connect |
|---|---|
| `127.0.0.1:8080` or `[::1]:8080` | Only programs on the same machine |
| `0.0.0.0:8080`, `*:8080` or `[::]:8080` | Everybody who can reach the machine |
| `192.0.2.10:8080` | Those who use exactly this address |

To be reached from outside, a website has to listen on `0.0.0.0`, a setting often called `host` or
`bind`, or be behind a web server such as nginx that does.

A database that listens only on `127.0.0.1` is set up that way on purpose. Don't open it to the internet:
reach it through `ssh`. While this runs, port 5432 of your own computer leads to that of the server:

```sh
ssh -L 5432:localhost:5432 ada@web01
```

In a container, `localhost` is the container itself, not the computer it runs on.
