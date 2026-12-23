---
title: ifconfig
description: The old command for network addresses, missing on most Linux systems today, where ip does the same.
category: Network
keywords: [ip address, my ip, network interface, "ifconfig command not found", ifconfig replacement, net-tools, ipconfig, ifconfig vs ip]
usage: ifconfig [-a] [INTERFACE] [ADDRESS | up | down]
options:
  - flags: ["-a"]
    text: Also show interfaces that are switched off.
related: [commands/ip, commands/netstat, commands/ss, howto/my-ip-address, errors/command-not-found]
exercises: []
setup: |
  allow_sudo
---

## Command not found? Use `ip`

Most Linux systems don't install `ifconfig` any more. [`ip`](/commands/ip/) replaced it and is there already.

| Old | New |
|---|---|
| `ifconfig` | `ip address`, or `ip a` for short |
| `ifconfig eth0` | `ip address show eth0` |
| `ifconfig -a` | `ip address` shows the ones that are switched off too |
| `ifconfig eth0 up` | `sudo ip link set eth0 up` |
| `ifconfig eth0 down` | `sudo ip link set eth0 down` |
| `ifconfig eth0 192.168.1.20 netmask 255.255.255.0` | `sudo ip address add 192.168.1.20/24 dev eth0` |
| `ifconfig eth0 mtu 1400` | `sudo ip link set eth0 mtu 1400` |
| `route -n` | `ip route` |
| `route add default gw 192.168.1.1` | `sudo ip route add default via 192.168.1.1` |
| `arp -a` | `ip neigh` |

If a script or an old guide insists on it, `sudo apt install net-tools` brings `ifconfig` back on Debian and Ubuntu,
together with `netstat`, `route` and `arp`. On Fedora it's `sudo dnf install net-tools`.

## Where is my address?

This practice machine has a small version of `ifconfig`. There's no network here, only `lo`, the connection of the
machine to itself:

```run
ifconfig lo
```

```output
lo        Link encap:Local Loopback
          inet addr:127.0.0.1  Mask:255.0.0.0
          inet6 addr: ::1/128 Scope:Host
          UP LOOPBACK RUNNING  MTU:65536  Metric:1
...
```

The same with the new command:

```run
ip address show lo
```

```output
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 …
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
...
```

On other systems, `ifconfig` arranges things differently:

```
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.168.1.20  netmask 255.255.255.0  broadcast 192.168.1.255
        ether 52:54:00:3a:91:0c  txqueuelen 1000  (Ethernet)
        RX packets 70227  bytes 66315379 (66.3 MB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 68264  bytes 34934784 (34.9 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

In all of them, the number after `inet` is the address, here `192.168.1.20`. The line `ether` (or `HWaddr`) has the
hardware address, and `RX` and `TX` count what was received and sent. With `ip`, that's `ip -s link`.

## The netmask and the number after the slash

`ifconfig` writes the size of the network as a mask, `ip` as a number:

| Mask | With `ip` | Addresses |
|---|---|---|
| `255.255.255.0` | `/24` | 256 |
| `255.255.255.128` | `/25` | 128 |
| `255.255.0.0` | `/16` | 65,536 |
| `255.0.0.0` | `/8` | 16,777,216 |

## Usual mistakes

- **Setting an address twice.** `ifconfig eth0 ADDRESS` replaces the old address. `ip address add` puts a second one
  next to it. Remove the old one with `ip address del`.
- **`ip address add` without `/24`.** The address is then a network of its own with a single machine, and the others
  around it can't be reached with it.
- **An address that `ip` shows and `ifconfig` doesn't.** `ifconfig` only knows one IPv4 address for each name.
- **Changes are gone after a restart**, with both commands. Permanent settings belong to the system's
  [network configuration](/commands/ip/#change-something).
- **On a Mac**, `ifconfig` is still the right command, and `ip` doesn't exist. `ipconfig getifaddr en0` prints only the
  address. On Windows it's `ipconfig`.
