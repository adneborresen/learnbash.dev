---
title: ip
description: Shows this machine's network addresses, connections and routes, and changes them.
category: Network
keywords: [ip address, my ip, network settings, ifconfig, default gateway, network interface, mac address, router address]
usage: ip [OPTION]... address|route|link|neigh [COMMAND]
options:
  - flags: ["-4"]
    text: Show only IPv4.
  - flags: ["-6"]
    text: Show only IPv6.
  - flags: ["-o", "-oneline"]
    text: Print each entry on one line, for grep and awk.
  - flags: ["-br", "-brief"]
    text: Show a short table with name, state and addresses.
  - flags: ["-c", "-color"]
    text: Use colours.
  - flags: ["-s", "-stats"]
    text: Also show how much data was sent and received, and how many errors there were.
related: [commands/ss, commands/nmcli, howto/set-a-fixed-ip-address, commands/ping, commands/dig, commands/hostname]
exercises: []
setup: |
  allow_sudo
---

## What is my address?

```sh
ip address
```

```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 52:54:00:3a:91:0c brd ff:ff:ff:ff:ff:ff
    inet 192.168.1.20/24 brd 192.168.1.255 scope global dynamic eth0
       valid_lft 85912sec preferred_lft 85912sec
```

Each numbered block is a network connection. `lo` is the machine talking to itself and always has
`127.0.0.1`. `eth0` is the real one; it may be called `ens18`, `enp3s0` or `wlan0` on yours. Look for:

- **inet**: the IPv4 address, here `192.168.1.20`. `/24` is the size of the network.
- **inet6**: an IPv6 address, if there is one. Those that begin with `fe80:` only work in the own network.
- **state UP**: the cable or wireless connection works. `DOWN` means that it doesn't.
- **link/ether**: the hardware address (MAC).

The commands can be shortened: `ip a` does the same. `ip -br a` gives a short table on most systems.

This practice machine has no network, so there is only `lo`. Its `ip` is a small version with `-4`, `-6`
and `-o`, but without `-br`, `-c` and `-s`:

```run
ip -4 address show lo
```

```output
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
```

## The address the internet sees

At home and in most offices, the router has the public address, and your machine a private one: those
beginning with `10.`, `192.168.` or `172.16.` to `172.31.`. `ip` only knows the private one. For the
other, ask a server outside:

```sh
curl https://ifconfig.me
```

## Where does the traffic go?

```sh
ip route
```

```
default via 192.168.1.1 dev eth0 proto dhcp src 192.168.1.20 metric 100
192.168.1.0/24 dev eth0 proto kernel scope link src 192.168.1.20 metric 100
```

`default via` is the gateway, usually your router: everything that isn't in your own network goes there.
Without this line, there's no internet. `ip route get 1.1.1.1` shows the way to one address.

## In scripts

`-o` puts each entry on one line, so that `awk` can pick the columns:

```run
ip -o -4 address | awk '{ print $2, $4 }'
```

```output
lo 127.0.0.1/8
```

## Change something

Changes with `ip` work at once and are gone after a restart. On a server you reach over the network, a
mistake here cuts you off, so have another way in before you try.

```run
sudo ip address add 192.0.2.10/24 dev lo
ip -o -4 address | awk '{ print $2, $4 }'
sudo ip address del 192.0.2.10/24 dev lo
```

```output
lo 127.0.0.1/8
lo 192.0.2.10/24
```

`sudo ip link set eth0 down` and `up` switch a connection off and on. Permanent settings belong to the
system's own network configuration: Netplan on Ubuntu, [NetworkManager](/commands/nmcli/) on Fedora. This is how to [set a fixed
address](/howto/set-a-fixed-ip-address/).

## Usual mistakes

- **`ifconfig: command not found`.** That's the older command for the same things. `ip a` replaces it.
- **Taking `127.0.0.1` for the machine's address.** Every machine has it, and it only leads to itself.
- **Many strange entries**, such as `docker0` or `veth…`: those belong to containers.
- **macOS has no `ip`.** Use `ifconfig` and `netstat -rn` there.
