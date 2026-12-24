---
title: "Could not resolve host"
description: The name of the server couldn't be turned into an address. A typo in the name, no network, or DNS isn't working.
category: Running commands
keywords: ["Temporary failure in name resolution", "Name or service not known", "Could not resolve hostname", "Temporary failure resolving", "unable to resolve host address", "curl: (6)", "bad address", "unknown host", "DNS not working", "nodename nor servname provided", "NXDOMAIN", resolv.conf, "/etc/resolv.conf", nameserver, /etc/hosts]
related: [commands/curl, commands/dig, commands/ping, errors/connection-refused, howto/use-a-proxy, howto/change-the-dns-server]
exercises: [names-and-addresses, wrong-host]
setup: |
  mkdir -p /srv/shop
  printf 'shop is open\n' > /srv/shop/index.html
  start_web_server /srv/shop 8080
  allow_sudo
---

## What it means

Computers find each other by numbers, IP addresses. Before a connection is made, the name has to be
looked up, usually by asking a name server (DNS). That failed here:

```run
curl http://shop.exmaple/
```

```output
curl: (6) Could not resolve host: shop.exmaple
```

The server itself was never contacted. Every program words it in its own way:

| Program | Message |
|---|---|
| `curl`, `git` | `Could not resolve host: …` |
| `ssh` | `Could not resolve hostname …: Name or service not known` |
| `ping`, Python | `Name or service not known`, `Temporary failure in name resolution` |
| `wget` | `unable to resolve host address …` |
| `apt` | `Temporary failure resolving …` |
| BusyBox (Alpine) | `bad address …` |
| Mac | `nodename nor servname provided, or not known` |

"Name or service not known" means that there is no such name. "Temporary failure" means that the name
server couldn't be asked or didn't answer: look at the network first, not at the name.

## Is the name right?

Read it letter by letter: above, it should be `example`. The name can also be broken by the way the
address is written. Here `curl` looks for a computer called `http`, because `http://` is there twice:

```run
url=http://localhost:8080
curl "http://$url/"
curl "$url/"
```

```output
curl: (6) Could not resolve host: http
shop is open
```

If the message shows no name at all, or a strange one, look at the variables in the command.

## Does looking up names work at all?

Try a name that certainly exists. `getent hosts` asks in the same way as most programs do. For your own
machine it prints this address, or `::1`:

```run
getent hosts localhost
```

```output
127.0.0.1         localhost  localhost
```

If `getent hosts example.com` prints an address but your name gives nothing, only that name is the
problem. If nothing is found, look further:

- `ping -c 1 1.1.1.1` works: you are online, but the name server doesn't answer. Its address is in
  `/etc/resolv.conf`. (`127.0.0.53` there is a service on your own machine that passes questions on;
  `resolvectl status` shows to whom.)
- That fails too: there is no network. Check the cable, Wi-Fi or VPN.

This page's machine has no internet, so no outside name can be found on it.

Names inside a company often exist only in its own network. They can't be found until the VPN is
connected.

## A name that only you need

The file `/etc/hosts` is read before any name server is asked. A line with an address and a name is
enough:

```run
echo '127.0.0.1 shop.test' | sudo tee -a /etc/hosts
curl http://shop.test:8080/
```

```output
127.0.0.1 shop.test
shop is open
```

`-a` is important: without it, `tee` replaces the whole file.

It also works the other way round. If a name leads to an old or wrong server on your computer only, look
for a forgotten line in `/etc/hosts`.

## In a container or a script that runs at startup

- A container has its own `/etc/resolv.conf` and `/etc/hosts`. Containers find each other by name only
  in the same Docker network.
- Right after the machine has started, the network may not be ready. Try several times, for example with
  `curl --retry 5 --retry-all-errors`.
