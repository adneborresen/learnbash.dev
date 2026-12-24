---
title: nmap
description: "Shows which ports of a server can be reached from outside, and which programs answer there. Only for machines you may test."
category: Network
keywords: [port scan, port scanner, open ports of a server, scan my server, which ports are open, check firewall, filtered port, find devices in my network, network scanner]
usage: nmap [OPTION]... HOST...
options:
  - flags: ["-p"]
    arg: PORTS
    text: "Check only these ports, such as -p 22,80,443 or -p 1-1024; -p- means all 65535."
  - flags: ["-F"]
    text: Check only the 100 most common ports instead of the 1000 most common.
  - flags: ["-Pn"]
    text: Don't test first whether the machine is there. Use this if it doesn't answer to ping.
  - flags: ["-sT"]
    text: Open normal connections, as every program does. This is the default without root rights.
  - flags: ["-sS"]
    text: Only begin each connection and don't complete it. This needs root rights and is the default with sudo.
  - flags: ["-sU"]
    text: Check UDP ports instead of TCP. This needs root rights and is slow.
  - flags: ["-sV"]
    text: Find out which program answers on each open port, and in which version.
  - flags: ["-sn"]
    text: Only show which machines are there, without looking at their ports.
  - flags: ["-O"]
    text: Guess which operating system the machine runs. This needs root rights.
  - flags: ["-A"]
    text: "Find out as much as possible: the programs, the operating system and the way there, also with test scripts. This is slow and very noticeable."
  - flags: ["-T"]
    arg: LEVEL
    text: "Set the speed, from 0 to 5; 3 is the default, and -T4 is faster in a good network."
  - flags: ["-v"]
    text: Show more while it works, such as each open port as soon as it is found.
  - flags: ["--open"]
    text: Show only the ports that are open.
  - flags: ["-n"]
    text: Don't look up the names of addresses, which is faster.
  - flags: ["-6"]
    text: Use IPv6.
  - flags: ["-oN"]
    arg: FILE
    text: Also save the result in this file, as it appears on the screen.
related: [commands/ss, commands/nc, commands/ufw, guides/first-hour-on-a-server, errors/connection-refused]
exercises: []
---

## Only machines that you may test

Scan your own machines, or those whose owner has agreed, in writing if it's for work. A scan looks like the
beginning of an attack, and it's often noticed. Without permission it can be a crime, depending on the country,
and many employers and providers forbid it. On a rented server, read the provider's rules first.

To try it out, use `scanme.nmap.org`. It belongs to the authors of `nmap`, who allow a few scans a day.

`nmap` isn't on this practice machine. The output comes from an Ubuntu that scanned itself. Install it with
`sudo apt install nmap`, on a Mac with `brew install nmap`.

## Which ports of my server are open?

Run it on **another** machine, for example your laptop, to see what others see:

```sh
nmap web01
```

```
Starting Nmap 7.94SVN ( https://nmap.org ) at 2026-12-23 10:30 UTC
Nmap scan report for web01 (172.17.0.2)
Host is up (0.000028s latency).
Not shown: 998 closed tcp ports (conn-refused)
PORT   STATE SERVICE
22/tcp open  ssh
80/tcp open  http

Nmap done: 1 IP address (1 host up) scanned in 0.02 seconds
```

SSH and a website, nothing else: that's how it should be for a web server. `nmap` has tried the 1000 most common
ports. The word under `SERVICE` is only what this port is usually used for.

The same server also runs a database. A scan of `localhost`, on the server itself, shows it:

```
PORT     STATE SERVICE
22/tcp   open  ssh
80/tcp   open  http
5432/tcp open  postgresql
```

It listens only on `127.0.0.1`, so nobody can reach it from outside. That's why a scan from the server itself
doesn't tell you what's open to the world.

## Open, closed, filtered

```sh
nmap -p 22,80,443,3306 web01
```

```
PORT     STATE    SERVICE
22/tcp   open     ssh
80/tcp   open     http
443/tcp  closed   https
3306/tcp filtered mysql
```

| State | Meaning |
|---|---|
| `open` | a program answers |
| `closed` | the machine says no: no program listens there, or its firewall refuses |
| `filtered` | no answer, so `nmap` can't tell: usually a firewall that drops the request |

An open port that you didn't expect is a reason to look closer. Find out on the server which program it is, with
[`sudo ss -ltnp`](/commands/ss/), and stop it or close the port with the [firewall](/commands/ufw/). Docker opens
the ports of its containers past `ufw`. To keep one inside the machine, start the container with
`-p 127.0.0.1:5432:5432`.

## Look at all ports, and at the programs

```sh
nmap -p- web01
nmap -sV -p 22,80 web01
```

`-p-` checks all 65535 ports. That finds services on unusual ports. It can take minutes, and much longer if a
firewall drops the requests. `-sV` asks the programs who they are:

```
PORT   STATE SERVICE VERSION
22/tcp open  ssh     OpenSSH 9.6p1 Ubuntu 3ubuntu13.20 (Ubuntu Linux; protocol 2.0)
80/tcp open  http    nginx 1.24.0 (Ubuntu)
```

An old version number doesn't always mean a security hole. Debian, Ubuntu and Red Hat repair the holes and keep
the number.

## "Host seems down"

```
Note: Host seems down. If it is really up, but blocking our ping probes, try -Pn
Nmap done: 1 IP address (0 hosts up) scanned in 3.04 seconds
```

`nmap` first checks whether the machine is there. Many servers don't answer that. `-Pn` leaves out this test:

```sh
nmap -Pn -p 22,80,443 web01
```

If all ports are then `filtered`, the machine is off, the address is wrong, or a firewall lets nothing through.

## Often there's a simpler way

- **What listens on the machine I'm on?** `sudo ss -ltnp` knows it without guessing, and names the program.
- **Is this one port open?** [`nc -zv web01 443`](/commands/nc/) is enough.
- **Which devices are in my network at home?** `sudo nmap -sn 192.168.1.0/24` lists them. Take the network from
  [`ip route`](/commands/ip/).

## Usual mistakes

- **`You requested a scan type which requires root privileges.`** `-sS`, `-sU` and `-O` need `sudo`. For TCP
  ports, leave the option out: `nmap` then uses normal connections, as with `-sT`.
- **Scanning from the same network.** The firewall may let your office in and nobody else, or the other way
  round. Scan from where your visitors are.
- **`Failed to resolve`**: there's no such name. Check the spelling.
- **`Unable to split netmask from target expression`**: you've given a whole web address. Leave out `https://` and
  everything after the name.
- **Only IPv4 was checked.** Many servers also have an IPv6 address, with firewall rules of its own. Repeat the
  scan with `-6`.
- **UDP is missing.** DNS and WireGuard use it. `sudo nmap -sU -p 53,51820 HOST` checks it; `open|filtered`
  means that there was no answer, so nobody can tell.
