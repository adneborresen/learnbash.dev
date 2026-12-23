---
title: "Networking basics: addresses, ports and names"
description: "What happens between a command and a server: IP addresses, localhost, ports, DNS and firewalls, and which command shows what goes wrong."
category: Work on servers
keywords: [ip address explained, what is a port, private ip range, localhost, "127.0.0.1", "0.0.0.0", dns explained, firewall, default gateway, hosts file, cidr, no internet connection linux, subnet mask, netmask, subnet]
related: [guides/website-is-down, commands/ss, howto/set-a-fixed-ip-address, commands/curl, howto/my-ip-address, errors/connection-refused, guides/wireguard, howto/how-fast-is-the-network]
exercises: [is-anybody-listening, names-and-addresses, did-it-answer]
setup: |
  mkdir -p /srv/www
  printf '<h1>Shop</h1>\n' > /srv/www/index.html
  start_web_server /srv/www 80
  host_names shop.test
  # This machine has no network card: give lo a second address, and a way out.
  ip address add 192.168.1.20/24 dev lo
  ip route add default via 192.168.1.1 dev lo
---

To reach a program on another machine you need three things: the **address** of the machine, the
**port** the program waits at, and a way there. A **name** such as `shop.example.com` only stands for
the address. Nearly every network problem is one of these four, and each has its own command.

| Question | Command |
|---|---|
| Which address do I have? | [`ip address`](/commands/ip/) |
| Which address belongs to this name? | `getent hosts NAME`, [`dig NAME`](/commands/dig/) |
| Is that machine there? | [`ping -c 3 NAME`](/commands/ping/) |
| Does a program answer at this port? | [`nc -zv NAME 443`](/commands/nc/) |
| What listens on this machine? | [`ss -ltnp`](/commands/ss/) |
| What does the website say? | [`curl -v ADDRESS`](/commands/curl/) |
| Where on the way does it stop? | [`traceroute NAME`](/commands/traceroute/) |

This practice machine has no network. It runs a small shop at `http://shop.test/` for itself, so that
there's something to connect to.

## Addresses

An IPv4 address is four numbers from 0 to 255, such as `203.0.113.10`. IPv6 addresses are longer and
written with colons, such as `2001:db8::10`. Many machines have both.

```run
ip -o -4 address | awk '{ print $2, $4 }'
```

```output
lo 127.0.0.1/8
lo 192.168.1.20/24
```

`lo` is the machine's connection to itself. A normal machine shows its own address next to `eth0`,
`enp3s0` or `wlan0`; here it had to go on `lo` as well. A machine normally gets its address when it connects: the router hands
one out (DHCP). Servers often have a fixed one in their settings.

The number after the slash says how large the network is. `/24` means that the first three numbers are the
same for all neighbours: `192.168.1.1` to `192.168.1.254` can talk to each other directly. For
everything else there's the *default gateway*, at home your router:

```run
ip route
```

```output
default via 192.168.1.1 dev lo
```

Without a line that begins with `default`, a machine only reaches its neighbours.

### Private addresses

Some ranges are reserved for networks at home and in companies. Millions of machines use the same ones, so
they mean nothing on the internet:

| Range | Often seen |
|---|---|
| `192.168.0.0` to `192.168.255.255` | at home |
| `10.0.0.0` to `10.255.255.255` | in companies and at cloud providers |
| `172.16.0.0` to `172.31.255.255` | Docker |

When a machine with a private address calls a server outside, the router puts its own public address on the
request, and passes the answer back. That works from the inside to the outside. The other way round,
nobody can call your computer at home, unless you tell the router to pass on a certain port.

### This machine itself

| Address | Means |
|---|---|
| `127.0.0.1`, or its name `localhost` | the machine you're on, whichever that is |
| `::1` | the same in IPv6 |
| `0.0.0.0` | in the settings of a server: all IPv4 addresses of this machine |
| `[::]` or `*` | the same for IPv6, and in most cases for IPv4 as well |

`localhost` is somebody else on every machine. On the server it's the server, on your laptop it's your
laptop, and in a container it's the container.

## Ports

One machine runs many services, and each waits at a number of its own, from 1 to 65535. The usual ones have
names:

```run
getent services ssh http https postgresql
```

```output
ssh                  22/tcp  ssh
http                 80/tcp  http
https               443/tcp  https
postgresql         5432/tcp  postgresql
```

An address with `http://` means port 80, one with `https://` port 443. Any other port has to be written:
`http://shop.test:8080/`. Ports below 1024 are reserved for programs started by root, on most systems. That's
why test servers use 3000 or 8080.

`ss` shows who is waiting, and at which address:

```run
ss -ltn
```

```output
State     Recv-Q    Send-Q       Local Address:Port        Peer Address:Port
LISTEN    0         0                127.0.0.1:80               0.0.0.0:*
```

The shop listens only at `127.0.0.1`. So it answers there, and nowhere else, not even at the machine's other
address:

```run
curl -sS http://localhost/
curl -sS http://192.168.1.20/
```

```output
<h1>Shop</h1>
curl: (7) Failed to connect to 192.168.1.20 port 80 after … ms: Could not connect to server
```

This is the most common reason for "it works on the server, but not from my laptop". For a database it's
what you want. A website has to listen at `0.0.0.0`, in most programs a setting called `host`, `bind` or
`listen`.

## Names

People remember names, machines need addresses. A program asks the system, and the system looks in two
places: first in the file `/etc/hosts`, then at a *name server* in the network, which knows or finds the
answer. All name servers together are called DNS.

```run
getent hosts shop.test
grep shop /etc/hosts
```

```output
127.0.0.1         shop.test  shop.test
127.0.0.1 shop.test
```

`getent hosts` asks in the same way as programs do. `dig` asks only DNS and shows more. Which name server a
machine asks is in `/etc/resolv.conf`. On Ubuntu that file only says `127.0.0.53`, a helper on the machine itself;
`resolvectl status` shows whom the helper asks.

Answers are kept for a while, on your machine and at every name server in between. So a changed address
takes minutes to hours to arrive everywhere.

## The way of one request

Here is everything together. `curl -v` shows each step with a `*`, what it sends with `>`, and what comes back
with `<`:

```run
curl -v http://shop.test/
```

```output
* Host shop.test:80 was resolved.
...
*   Trying 127.0.0.1:80...
* Connected to shop.test (127.0.0.1) port 80
...
> GET / HTTP/1.1
> Host: shop.test
...
< HTTP/1.1 200 OK
...
<h1>Shop</h1>
...
```

1. **Name.** `shop.test` is looked up: `127.0.0.1`.
2. **Connection.** Your machine knocks at port 80 of that address. The kernel over there says yes if a
   program is listening. This is TCP, which also takes care that nothing gets lost on the way. (There's also UDP,
   without a connection and without that care. DNS mostly uses it. `ss -lun` lists those ports.)
3. **Encryption**, only with `https://`. The server shows its certificate, `curl` checks that it's valid and
   made for this name, and both agree on a key.
4. **Request.** `GET /` asks for the first page. `Host:` says which website is meant, because one server
   often has many.
5. **Answer.** A status code, some information, then the page.

If something is wrong, it stops at one of these steps, and the message says which:

| Message | Stopped at | What it means |
|---|---|---|
| [`Could not resolve host`](/errors/could-not-resolve-host/) | 1 | the name isn't known, or no name server answers |
| [`Connection refused`](/errors/connection-refused/), `Could not connect` | 2 | the machine is there, but nothing listens at that port |
| [`Connection timed out`](/errors/connection-timed-out/) | 2 | no answer at all: wrong address, machine off, or a firewall |
| [`No route to host`](/errors/no-route-to-host/), `Network is unreachable` | 2 | there's no way to that network, nobody has this address, or a firewall says so |
| [`SSL certificate problem`](/errors/ssl-certificate-problem/) | 3 | the certificate is out of date or for another name |
| `404`, `500`, `503` | 5 | the network is fine; look at the website |

A number as in the last row is good news for the network: you got an answer.
[The website is down](/guides/website-is-down/) goes on from there.

## The machines in between

Between you and a server in another country there are ten to twenty routers. `traceroute` lists them with the
time to each:

```sh
traceroute -n shop.example.com
```

```
traceroute to shop.example.com (203.0.113.10), 30 hops max, 60 byte packets
 1  192.168.1.1  0.612 ms  0.581 ms  0.570 ms
 2  198.51.100.1  8.204 ms  8.377 ms  8.190 ms
 3  * * *
 4  203.0.113.10  21.480 ms  21.522 ms  21.391 ms
```

The first line is your own router. `* * *` is a router that doesn't answer such questions. That's no problem
as long as others follow it. If there are only stars from some point on to the end, a firewall blocks the
question, or the way ends there.

## Firewalls

A firewall decides which connections get through, usually by port and by where they come from. It can sit in
three places: on the server itself, at the provider (often called *security group*), and in the company or at home
in the router. A port that's open in one and closed in another is closed.

Most firewalls don't say no, they stay silent. That's why a blocked port looks like a machine that isn't there:
`Connection timed out` instead of `Connection refused`. The one on Fedora and Red Hat does answer, with
`No route to host`. To find out where it's blocked, ask from several places:

```sh
curl -sS -m 5 http://localhost:8080/        # on the server
curl -sS -m 5 http://10.0.0.5:8080/         # from another server in the same network
curl -sS -m 5 http://203.0.113.10:8080/     # from outside
```

| Fails | Look at |
|---|---|
| on the server itself | the program: it isn't running, or uses another port |
| only from other machines | the address it listens at (`127.0.0.1`?), then the firewall on the server |
| only from outside | the firewall of the provider, or the router |

On Ubuntu, [`ufw`](/commands/ufw/) is the usual way to set up the one on the server, on Fedora
[`firewall-cmd`](/commands/firewall-cmd/), and elsewhere [`iptables`](/commands/iptables/). **Allow SSH before you switch a firewall on**, or you lock yourself out. The guide to [your
first hour on a server](/guides/first-hour-on-a-server/#4-close-the-doors-you-dont-need) has the lines.

## Usual mistakes

- **Trusting `ping`.** It says whether a machine answers, not whether the website on it works. And many machines
  don't answer to it on purpose. Test the port.
- **`ping https://shop.example.com/`**, `dig https://…`: these want a name, without `https://` and without the
  slash at the end.
- **Looking for the mistake at the wrong end.** `ss -ltn` belongs on the server, `nc -zv` on the machine that
  can't connect.
- **Writing `localhost` into the settings of a program in a container**, to reach a database outside of it. There,
  `localhost` is the container.
- **Opening a database to the internet**, so that one person can reach it from home. Use
  [SSH](/commands/ssh/): `ssh -L 5432:localhost:5432 ada@web01` brings its port to your own machine.
