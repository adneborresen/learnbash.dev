---
title: How do I find my IP address?
description: Show the address of a machine in its own network and the one that the internet sees, in the terminal and in a script.
category: Network
keywords: [what is my ip, ip address linux, public ip, local ip, get ip in bash script, hostname -I, ifconfig, external ip, network address]
related: [commands/ip, commands/hostname, howto/what-uses-this-port, howto/is-the-website-up]
exercises: []
setup: |
  # This machine has no network card: give lo a second address, and a way out.
  ip address add 192.168.1.20/24 dev lo
  ip route add default via 192.168.1.1 dev lo
---

```sh
hostname -I                      # in your own network
curl -fsS https://ifconfig.me    # as the internet sees you
```

These are usually two different addresses. At home and in most offices, the router has the public address, and
shares it between all machines behind it. A colleague in the same network needs the first one, a server on the
internet sees the second. `ifconfig.me` is a website that answers with the address your request came from.
(This practice machine has no internet, and its small `hostname` has no `-I`.)

Private addresses, which only work inside a network, begin with `192.168.`, `10.`, or `172.16.` to `172.31.`.

## Several addresses?

`hostname -I` prints all of them on one line, for example also those of Docker or a VPN. `ip` shows which
connection each one belongs to:

```run
ip -o -4 address show scope global | awk '{ print $2, $4 }'
```

```output
lo 192.168.1.20/24
```

On a normal machine, the name in front is `eth0`, `enp3s0` or `wlan0`; this practice machine has no network
card, so its address is on `lo`. `/24` is the size of the network and doesn't belong to the address.
`scope global` leaves out `127.0.0.1`, which every machine has and which only leads to itself.

## In a script

Ask which address this machine uses to reach the internet. That's a single one, even if there are several
connections:

```run
my_ip=$(ip -4 route get 1.1.1.1 | sed -n 's/.* src \([0-9.]*\).*/\1/p')
echo "My address is $my_ip"
```

```output
My address is 192.168.1.20
```

`ip route get` sends nothing. It only looks up the way to that address. Without a network it fails: `my_ip` is
empty, and with `set -euo pipefail` the script stops here.

The public address comes from outside, so set a time limit, and be prepared for no answer:

```sh
if ! public_ip=$(curl -4 -fsS -m 5 https://ifconfig.me); then
  echo "can't find out the public address" >&2
  exit 1
fi
```

`-4` asks for the IPv4 address. Without it you may get an IPv6 address, such as `2001:db8::17`.

## On a Mac

There's no `ip`, and `hostname` has no `-I`. `ipconfig getifaddr en0` prints the address of the wireless
network, on some models `en1`. The line with `curl` works there too.

## Usual mistakes

- **`hostname -i`**, with a small letter, looks up the machine's own name. On Debian and Ubuntu that often gives
  `127.0.1.1`, which nobody else can use:

```run
hostname -i
```

```output
127.0.1.1
```

- **`hostname: unrecognized option: I`** or `invalid option`: small systems such as Alpine Linux have another
  `hostname`. Use the line with `ip`.
- **Writing the address into a script.** Most machines get theirs from the router, and it can change. Use a name
  instead, or look it up each time.
- **The address is right, but nobody can connect.** The program may listen only on `127.0.0.1`, or a firewall is
  in the way. See [which program uses a port](/howto/what-uses-this-port/).
