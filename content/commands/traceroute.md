---
title: traceroute
description: Shows the way to another machine, station by station, to find out where a connection gets stuck.
category: Network
keywords: [tracert, trace route, network path, hops, where is the connection lost, slow connection, mtr, tracepath, routing problem]
usage: traceroute [OPTION]... HOST
options:
  - flags: ["-n"]
    text: Show only addresses and look up no names, which is faster.
  - flags: ["-I"]
    text: Send the same kind of packets as ping, which more firewalls let through.
  - flags: ["-T"]
    text: Ask for a TCP connection, as a browser does. The versions of BusyBox and macOS don't have this option.
  - flags: ["-m"]
    arg: NUMBER
    text: Stop after this many stations; normally 30.
  - flags: ["-q"]
    arg: NUMBER
    text: Try each station this many times; normally 3.
  - flags: ["-w"]
    arg: SECONDS
    text: Wait at most this long for each answer.
  - flags: ["-f"]
    arg: NUMBER
    text: Begin with this station and leave out the ones before it.
  - flags: ["-i"]
    arg: NAME
    text: Send through this network interface, such as eth0.
  - flags: ["-p"]
    arg: PORT
    text: Send to this port, or count up from it.
  - flags: ["-4"]
    text: Use only IPv4.
  - flags: ["-6"]
    text: Use only IPv6.
related: [commands/ping, commands/ip, commands/nc, guides/website-is-down, errors/connection-timed-out, howto/how-fast-is-the-network]
exercises: []
setup: |
  allow_sudo
  host_names web01
---

## Which way does it go?

```sh
traceroute example.com
```

```
traceroute to example.com (203.0.113.10), 30 hops max, 60 byte packets
 1  router.home (192.168.1.1)  0.812 ms  0.765 ms  0.741 ms
 2  100.64.0.1 (100.64.0.1)  8.213 ms  8.190 ms  8.164 ms
 3  * * *
 4  core2.isp.example.net (198.51.100.9)  9.420 ms  9.402 ms  9.377 ms
 5  edge1.hosting.example (198.51.100.77)  31.022 ms  14.310 ms  14.287 ms
 6  example.com (203.0.113.10)  14.655 ms  14.631 ms  14.608 ms
```

Each line is a station on the way, called a *hop*, usually a router. The first is your own router, the last the
machine you asked for. Each station is tried three times, so there are three times: there and back, in
milliseconds.

This practice machine has no network, so the way ends at the first line. It also has a small version of
`traceroute` that always needs `sudo`; on Ubuntu, only some options do.

```run
sudo traceroute -n web01
```

```output
traceroute to web01 (127.0.0.1), 30 hops max, 46 byte packets
 1  127.0.0.1  … ms  … ms  … ms
```

## Read the result

- **`* * *` in the middle, and more lines after it:** harmless. That router passes packets on but doesn't
  answer questions itself.
- **Nothing but `* * *` from some line to the end:** the packets, or the answers to them, get lost after the last
  station that did answer. Or the machine you want drops this kind of packet. Try `-I`, or test the
  service itself (see below).
- **The time jumps up and stays up:** the slow part begins there. A jump of 80 ms may only be an ocean.
- **One slow line, and the next ones are fast again:** no problem. Routers answer such questions last, when
  they have nothing better to do.
- **`!H`, `!N` or `!X` behind a time:** that station says it can't reach the machine, can't reach the network,
  or isn't allowed to pass the packet on.

If it stops at line 1 or 2, look at your own router and connection. If it stops far away, only the people who run
that network can repair it. Send them the output: that's what they will ask for.

## All stars, but the website works

Firewalls often drop what `traceroute` normally sends. These use other packets:

```sh
sudo traceroute -I example.com
sudo traceroute -T -p 443 example.com
```

`-I` sends the same as [`ping`](/commands/ping/). `-T` asks for a connection to a port, here 443, the way a browser
does, so it gets through where the website does. The version on this machine and the one on a Mac have no `-T`.

To know only *whether* the service answers, this is quicker:

```sh
nc -zv example.com 443
```

## Watch it for a while

A connection that is only bad now and then doesn't show in one attempt. `mtr` repeats the test and counts how
many packets each station lost:

```sh
mtr -rwc 100 example.com
```

This takes about 100 seconds and prints nothing until the end. A loss counts only if all the stations after it lose
packets too. `mtr` has to be installed on most systems.

## Usual mistakes

- **"command not found"**: the package is called `traceroute` on Debian, Ubuntu and Fedora. On many systems,
  `tracepath example.com` is there already and does nearly the same without `sudo`.
- **"Operation not permitted"**, on Ubuntu with "You do not have enough privileges": write `sudo` in front.
- **`traceroute https://example.com/`**: it wants only the name, `example.com`.
- **It takes minutes.** Stations that don't answer are waited for, and names are looked up. `-n -q 1 -w 2` makes it
  much faster.
- **The way back isn't shown.** Answers can take another way, and the problem may be there. If you can, run
  `traceroute` from the other side too.
- **On Windows** the command is `tracert`.
