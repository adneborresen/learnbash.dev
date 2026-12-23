---
title: How do I change the DNS server?
description: "See which DNS server Linux asks, try another one once, and change it for good with netplan, nmcli or systemd-resolved, so that the change stays."
category: Network
keywords: [change dns server linux, change nameserver, set dns ubuntu, "/etc/resolv.conf", resolv.conf overwritten, "127.0.0.53", systemd-resolved, resolvectl, netplan nameservers, flush dns cache linux, "1.1.1.1"]
related: [commands/dig, commands/nmcli, howto/set-a-fixed-ip-address, errors/could-not-resolve-host, errors/unable-to-resolve-host, guides/networking-basics]
exercises: [names-and-addresses]
---

A DNS server finds the address that belongs to a name. First see which one is asked now, and try the new one once. This changes nothing:

```sh
resolvectl dns
dig +short @1.1.1.1 www.ubuntu.com
```

```
Global:
Link 2 (enp0s4): 10.0.2.3
185.125.190.21
185.125.190.29
185.125.190.20
```

`enp0s4` is the network card, and `10.0.2.3` the server that it got from the network. At home, that's mostly the router. `@1.1.1.1` asks
this one server only. If addresses come back, you can use it. `timed out` means that nobody answers there, or that a firewall blocks it.

Where you change it for good depends on the system:

| System | Where |
|---|---|
| Ubuntu server | [a file for netplan](#ubuntu-server-netplan) |
| Fedora, Red Hat, Raspberry Pi OS, desktops | [`nmcli`](#fedora-red-hat-and-desktops-nmcli), or the network settings |
| Another one where `resolvectl` works | [a file for systemd-resolved](#any-system-with-systemd-resolved) |
| Debian without a desktop | [the DHCP program](#debian-without-a-desktop) |
| Everything else | [`/etc/resolv.conf`](#why-changes-to-etc-resolv-conf-disappear) |

At home you can also change it in the router, for all devices at once. (This practice machine has no network. The output comes from an
Ubuntu 24.04 server. The ways with netplan and systemd-resolved gave the same on 26.04.)

**Before you change it:** the server of a company or a cloud network often knows names that nobody else knows, such as `store01.internal`.
With a public server, these can't be found any more.

## Ubuntu server: netplan

Leave the existing file in `/etc/netplan` alone, and add one of your own, `/etc/netplan/60-dns.yaml`. Write the name of your card in place
of `enp0s4`:

```yaml
network:
  version: 2
  ethernets:
    enp0s4:
      dhcp4-overrides:
        use-dns: false
      dhcp6-overrides:
        use-dns: false
      nameservers:
        addresses: [1.1.1.1, 9.9.9.9]
```

```sh
sudo chmod 600 /etc/netplan/60-dns.yaml
sudo netplan try
resolvectl dns
```

```
Global:
Link 2 (enp0s4): 1.1.1.1 9.9.9.9
```

`try` asks you to press Enter, and goes back after two minutes if you don't. **Your file is still there then**, and the next start would
use it: correct or delete it.

The lines with `use-dns: false` refuse the server that the network offers. Without them, it stays in the list, behind yours. If the
machine has a fixed address, the name servers are already in the first file. Change them there, because
[netplan joins lists](/howto/set-a-fixed-ip-address/#ubuntu-server-netplan).

## Fedora, Red Hat and desktops: nmcli

They use NetworkManager. `nmcli connection` shows the name of the connection, here `office`:

```sh
sudo nmcli connection modify office ipv4.dns '1.1.1.1 9.9.9.9' ipv4.ignore-auto-dns yes
sudo nmcli connection up office
```

`modify` only saves, `up` makes it count. If the network has IPv6 too, add `ipv6.ignore-auto-dns yes`. More is on the page about
[`nmcli`](/commands/nmcli/#other-dns-servers).

## Any system with systemd-resolved

This works whichever program looks after the network card. Write a file `/etc/systemd/resolved.conf.d/dns.conf` (you may have to create
the folder), then run `sudo systemctl restart systemd-resolved`:

```ini
[Resolve]
DNS=1.1.1.1 9.9.9.9
Domains=~.
```

`Domains=~.` means "ask these for all names". Without that line, each question also goes to the server of the network card.

## Debian without a desktop

If `resolvectl` works, take the way above. Otherwise, look into `/etc/network/interfaces`. A line with `dhcp` there means that a program
asks the router for an address, and writes `/etc/resolv.conf` anew each time. `ps ax | grep dhc` shows which one. Add this line at the end
of its settings, and restart the machine:

| Program | File | Line |
|---|---|---|
| `dhcpcd` (Debian 13) | `/etc/dhcpcd.conf` | `static domain_name_servers=1.1.1.1 9.9.9.9` |
| `dhclient` (older ones) | `/etc/dhcp/dhclient.conf` | `supersede domain-name-servers 1.1.1.1, 9.9.9.9;` |

(We tried these two lines on Ubuntu, with the same programs.)

## Why changes to /etc/resolv.conf disappear

Programs read this file to find out whom to ask. On many systems it only says `nameserver 127.0.0.53`. That's systemd-resolved, a helper
on your own machine. It passes the questions on to the real servers, and remembers the answers for a while. The file is a link to one that
the helper writes, and writes anew after each change of the network:

```
$ ls -l /etc/resolv.conf
lrwxrwxrwx 1 root root 39 Dec 13 12:53 /etc/resolv.conf -> ../run/systemd/resolve/stub-resolv.conf
```

Elsewhere, the first line often says who writes it, such as `# Generated by dhcpcd`. Change the settings of that program instead. In a
container, that's Docker: use `docker run --dns 1.1.1.1`. In Linux inside Windows (WSL), the first lines say how to switch it off.

If no program looks after it, for example because the machine has a fixed address, write the servers into the file yourself, one per line:
`nameserver 1.1.1.1`. It counts at once.

## Empty the cache, and go back

`sudo resolvectl flush-caches` makes the helper forget all answers. It prints nothing. Browsers and other servers on the way
[may still remember the old one](/commands/dig/#has-my-change-arrived).

To go back, delete your file, then run `sudo netplan apply` or `sudo systemctl restart systemd-resolved`. With `nmcli`, set `ipv4.dns ''`
and `ipv4.ignore-auto-dns no`, then `up` again. If somebody has replaced the link by a file, this repairs it:

```sh
sudo ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

## Usual mistakes

- **Changing DNS for a single name.** A line in [`/etc/hosts`](/errors/could-not-resolve-host/#a-name-that-only-you-need) is enough for
  that.
- **`networkd requires that use-dns has the same value in both dhcp4_overrides and dhcp6_overrides`**: one of the two blocks is missing.
- **Nothing changes, and there's no message.** The name of the network card in the file is wrong.
- **`communications error to 127.0.0.53#53: timed out`** doesn't mean that the helper is broken. The server behind it doesn't answer. Ask
  that one with `dig @`.
- **`sudo: unable to resolve host web01`** after a change to `/etc/resolv.conf`. The helper knew the machine's own name, the new server
  doesn't. [Add it to `/etc/hosts`](/errors/unable-to-resolve-host/), or make the file a link again.
- **`systemd-resolve: command not found`.** That's the old name. It's `resolvectl` now.
