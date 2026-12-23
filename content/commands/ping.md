---
title: ping
description: Checks whether another machine answers, and how long the answer takes.
category: Network
keywords: [test connection, is the server reachable, latency, packet loss, network problem, internet connection, stop ping]
usage: ping [OPTION]... HOST
options:
  - flags: ["-c"]
    arg: NUMBER
    text: Stop after this many packets.
  - flags: ["-i"]
    arg: SECONDS
    text: Wait this long between two packets.
  - flags: ["-W"]
    arg: SECONDS
    text: Wait at most this long for an answer.
  - flags: ["-w"]
    arg: SECONDS
    text: Stop after this many seconds, however many packets were sent.
  - flags: ["-q"]
    text: Show only the summary at the end.
  - flags: ["-s"]
    arg: BYTES
    text: Send packets with this much data.
  - flags: ["-4"]
    text: Use only IPv4.
  - flags: ["-6"]
    text: Use only IPv6.
  - flags: ["-I"]
    arg: NAME
    text: Send from this network interface or address, such as eth0.
related: [commands/ip, commands/nc, commands/curl, commands/dig, guides/website-is-down, howto/how-fast-is-the-network]
exercises: []
setup: |
  host_names web01
  echo '0 2147483647' > /proc/sys/net/ipv4/ping_group_range
---

## Does it answer?

```run
ping -c 2 web01
```

```output
PING web01 (127.0.0.1): 56 data bytes
64 bytes from 127.0.0.1: seq=0 ttl=… time=… ms
64 bytes from 127.0.0.1: seq=1 ttl=… time=… ms

--- web01 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = …/…/… ms
```

`web01` is this practice machine under a second name; it has no connection to the internet.

Without `-c`, `ping` on Linux and macOS goes on until you press Ctrl+C. The summary comes either way.

## Read the result

- **The address in brackets** shows that the name could be translated, by DNS or by a line in
  `/etc/hosts`.
- **time** is the way there and back. Around 1 ms is typical for the same network, 10 to 30 ms for the
  same country, 100 ms and more for another continent.
- **packet loss** should be 0 %. A few per cent already make a connection feel slow.

## Find where the problem is

Go from near to far, and stop at the first one that doesn't answer:

```sh
ping -c 3 192.168.1.1      # your router (see: ip route)
ping -c 3 1.1.1.1          # the internet, without a name
ping -c 3 example.com      # the internet, with a name
```

If the second works and the third doesn't, the names are the problem, not the connection.

## No answer doesn't mean it's down

Many servers and firewalls ignore `ping` on purpose. And a machine that answers can still have a
stopped web server. To check a service, ask the service:

```sh
curl -fsS -m 5 -o /dev/null https://example.com && echo "website answers"
nc -zv web01.example.com 22
```

## In scripts

`ping` succeeds when at least one answer came back. Limit the number and the time:

```run
if ping -c 1 -W 2 web01 > /dev/null; then echo "web01 answers"; fi
```

```output
web01 answers
```

On macOS, `-W` counts in milliseconds: write `-W 2000` there.

## Usual mistakes

- **`ping https://example.com`** fails. `ping` wants only the name: `ping example.com`.
- **`ping web01:80`** doesn't test port 80. `ping` knows no ports, and most versions refuse the name. Use
  `nc -zv web01 80`.
- **"Name or service not known", "bad address"**: the name can't be translated. Check the spelling, then
  DNS.
- **"Network is unreachable"**: this machine has no route there at all. Look at `ip route`.
- **"Destination Host Unreachable"**: the machine isn't on, or isn't in this network.
