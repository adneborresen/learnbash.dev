---
title: How do I use port 80 without root?
description: "Let a program listen on port 80 or 443 without running it as root: nginx in front of it, one line in the systemd unit, setcap, sysctl or a redirect."
category: Network
keywords: [port 80 permission denied, "listen EACCES: permission denied 0.0.0.0:80", "bind: Permission denied", setcap cap_net_bind_service, privileged ports, ports below 1024, ip_unprivileged_port_start, AmbientCapabilities, linux capabilities, node port 80, redirect port 80 to 8080, port 443 without root]
related: [guides/host-a-website, guides/run-a-script-as-a-service, howto/what-uses-this-port, commands/sysctl, commands/iptables, guides/docker-basics, errors/address-already-in-use, errors/permission-denied]
exercises: []
setup: |
  allow_sudo
  mkdir site
  echo '<h1>Shop</h1>' > site/index.html
---

Only root may listen on ports below 1024, and 80 (http) and 443 (https) are two of them:

```run
busybox-extras httpd -f -p 80 -h site
```

```output
httpd: bind: Permission denied
```

Python says `PermissionError: [Errno 13] Permission denied`, and Node `Error: listen EACCES: permission denied 0.0.0.0:80`. Don't start the
program with `sudo` for that. A web program that runs as root gives the whole machine away if somebody finds a hole in it.

| Your situation | Do this |
|---|---|
| A website or an app for the internet | [A web server in front](#the-usual-way-a-web-server-in-front) |
| systemd starts the program | [One line in its unit](#one-line-in-the-systemd-unit) |
| A finished program that somebody starts by hand | [`setcap`](#for-one-file-setcap) |
| Your own computer, for trying things out | [Free the ports for everybody](#for-everybody-sysctl) |

## The usual way: a web server in front

Let your program listen on a high port such as 3000, only on `127.0.0.1`, and put nginx or Caddy on the ports 80 and 443. It passes the
requests on, and also does https, for which your program would need the certificate. nginx starts as root, opens the ports, and then lets
processes of the user `www-data` do the work. How to set it up is in the guide
[Put a website on your own server](/guides/host-a-website/#a-program-behind-nginx).

## One line in the systemd unit

If [systemd starts your program](/guides/run-a-script-as-a-service/), it can hand over exactly this one right:

```ini
[Service]
User=shop
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/local/bin/shop-web
```

After `sudo systemctl daemon-reload` and `sudo systemctl restart shop-web`, the program has the port and still isn't root:

```
$ sudo ss -ltnp 'sport = :80'
State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
LISTEN 0      5            0.0.0.0:80        0.0.0.0:*    users:(("shop-web",pid=2549,fd=3))
$ ps -o user,args -C shop-web
USER     COMMAND
shop     /usr/local/bin/shop-web
```

It works for scripts too, for example with `ExecStart=/usr/bin/python3 /srv/shop/server.py`. (This practice machine has no systemd. Everything
without a Run button was run on Ubuntu 24.04.)

systemd can also open the port itself and hand it over to the program (*socket activation*), but the program has to be written for that.

## What's that, CAP_NET_BIND_SERVICE?

The powers of root are divided into about forty parts, the *capabilities*. One of them allows the low ports, another one changes the owner
of files, and so on. A program can have one of them without the others.

## For one file: setcap

`setcap` attaches the right to a file. Whoever starts this file may use the low ports:

```sh
sudo setcap cap_net_bind_service=+ep /usr/local/bin/shop-web
sudo getcap /usr/local/bin/shop-web
```

```
/usr/local/bin/shop-web cap_net_bind_service=ep
```

- **An update takes it away.** When the file is replaced or overwritten, the right is gone, and `Permission denied` is back. Repeat the
  command after each update, or use the line for systemd.
- **It doesn't work for scripts.** `setcap` accepts the file and says nothing, but it's `python3` or `node` that opens the port. Don't give
  the right to these: then every script of every user has it.
- `setcap` wants the real file. For a link, it says `Invalid file … for capability operation`. `readlink -f LINK` shows the real one.

`sudo setcap -r FILE` takes the right away again. This lists all files on the machine that have a capability:

```sh
sudo getcap -r / 2> /dev/null
```

A few are normal, such as `ping`. On Debian and Ubuntu, the two commands come with the package `libcap2-bin`. If the list is empty, type
`sudo getcap -r /` to see whether the command is there at all.

## For everybody: sysctl

The limit of 1024 is a setting of the kernel. This lowers it, so that every user may take the ports from 80 on:

```run
sysctl net.ipv4.ip_unprivileged_port_start
sudo sysctl net.ipv4.ip_unprivileged_port_start=80
busybox-extras httpd -p 80 -h site
curl -s http://localhost/
```

```output
net.ipv4.ip_unprivileged_port_start = 1024
net.ipv4.ip_unprivileged_port_start = 80
<h1>Shop</h1>
```

It counts for IPv6 as well, and until the next restart. For good, write `net.ipv4.ip_unprivileged_port_start = 80` into
[a file in `/etc/sysctl.d/`](/commands/sysctl/#change-it-for-good). On a server with several users it's a bad idea: if your web server
stops for a moment, any of them can take its place.

## Send port 80 on to 8080

The firewall can pass on what arrives at port 80, and the program stays on 8080:

```sh
sudo iptables -t nat -A PREROUTING -p tcp --dport 80 -j REDIRECT --to-port 8080
```

This only works for visitors from outside. On the machine itself, `curl http://localhost/` still finds nothing on port 80. The rule is gone
[after a restart](/commands/iptables/). With `ufw`, you have to allow 8080, because the redirect comes first.
The rule covers IPv4. For IPv6, give the same command with `ip6tables`.

## Docker

With `docker run -p 80:8080 …`, the service of Docker opens port 80, and the program in the container listens on 8080 as an ordinary user.
Inside a container of Docker, there's no limit of 1024 any more.

## Usual mistakes

- **`Address already in use`** instead of `Permission denied`: you may, but [another program has the port](/howto/what-uses-this-port/).
- **`unable to set CAP_SETFCAP effective capability: Operation not permitted`**: `sudo` is missing in front of `setcap`.
- **`authbind`**, as in many older guides. It still exists, but you don't need it any more.
- **Port 80 works, https doesn't.** 443 is a second port. `CAP_NET_BIND_SERVICE` covers both, but a redirect needs a second rule.
- **Nobody reaches it from outside.** The program has the port, but the [firewall](/commands/ufw/) has to let it in as well.
