---
title: "No route to host"
description: The machine can't be reached. It's off, has another address, is in another network, or a firewall turns you away openly.
category: Running commands
keywords: ["ssh: connect to host port 22: No route to host", "Network is unreachable", "Destination Host Unreachable", "Host is unreachable", "Network unreachable", "Host is down", EHOSTUNREACH, ENETUNREACH, "OSError: [Errno 113]", firewalld, "firewall-cmd open port", "no default route"]
related: [errors/connection-timed-out, errors/connection-refused, commands/firewall-cmd, guides/networking-basics, commands/ip, commands/ping, commands/iptables]
exercises: [did-it-answer, names-and-addresses]
setup: |
  allow_sudo
  # This machine has no network card: lo plays a home network without a way out.
  ip address add 192.168.1.20/32 dev lo
  ip route add 192.168.1.0/24 dev lo
  ip route add unreachable 192.168.1.50
  printf '192.168.1.50 web02\n203.0.113.10 web03\n' >> /etc/hosts
---

## What it means

```run
ssh web02
```

```output
ssh: connect to host web02 port 22: Host is unreachable
```

This machine says `Host is unreachable`. Ubuntu, Fedora and most others say `No route to host` for the same thing. A Mac
does too, or says `Host is down`. `ping` calls it `Destination Host Unreachable`.

Your computer knew where to send the request, but didn't get through. It isn't silence, as with
[`Connection timed out`](/errors/connection-timed-out/): somebody reported that it doesn't work. Who that was tells you
where to look.

`curl` hides the reason behind words of its own. `-v` brings it back:

```run
curl http://web02/
curl -v http://web02/ 2>&1 | grep unreachable
```

```output
curl: (7) Failed to connect to web02 port 80 after … ms: Could not connect to server
* Immediate connect fail for 192.168.1.50: Host is unreachable
```

## Who says so?

Look at how long it takes, and ask `ping`:

```sh
ping -c 1 192.168.1.50
```

```
PING 192.168.1.50 (192.168.1.50) 56(84) bytes of data.
From 192.168.1.20 icmp_seq=1 Destination Host Unreachable
```

| What you see | Who reported it |
|---|---|
| The message comes after about three seconds; behind `From` is **your own** address | Your computer. It asked the local network for this address, and nobody answered |
| Behind `From` is the address of a **router** | That router. It can't get any further, or isn't allowed to |
| The message comes at once, and `ping` works | The firewall of the server. The machine is on |

## Nobody has this address

This is the usual case at home and in an office. The machine is off, asleep or still starting, or it has got another
address. A router hands out addresses for a limited time, and after a restart a machine may have a new one. Look at the
list of devices in your router, or on the machine itself:

```sh
ip address
```

`ip neigh` shows what your computer knows about its neighbours. `FAILED` means that nobody answered at this address, while a
line with `lladdr` is a machine that's there:

```sh
ip neigh
```

```
192.168.1.50 dev eth0 FAILED
192.168.1.30 dev eth0 lladdr 46:89:6e:6f:69:55 REACHABLE
```

Addresses such as `192.168.1.50` exist in millions of networks. If you're in a café, or in the guest Wi-Fi, yours isn't there.
And many guest networks keep devices apart: two laptops side by side can't reach each other.

## The firewall on the server says no

Most firewalls stay silent. [`firewalld`](/commands/firewall-cmd/), the one on Fedora, Red Hat, Rocky and Alma, answers, and your computer turns that
answer into `No route to host`. So the website runs, `ping` works, and only this port doesn't. Open it on the server:

```sh
sudo firewall-cmd --list-all
sudo firewall-cmd --permanent --add-service=https     # or --add-port=8080/tcp
sudo firewall-cmd --reload
```

Other systems can have such a rule too, for example Ubuntu in Oracle's cloud. It's a line with `REJECT` and
`icmp-host-prohibited` in this list. The lines are read from the top, so `-I` puts the exception in front:

```sh
sudo iptables -L INPUT -n
sudo iptables -I INPUT -p tcp --dport 443 -j ACCEPT
sudo netfilter-persistent save        # keep it after a restart
```

## Network is unreachable

```run
ssh web03
```

```output
ssh: connect to host web03 port 22: Network unreachable
```

On most systems it's `Network is unreachable`. Nearly always, nothing was sent at all this time: your own computer has no idea
which way to send it. Look at the ways it knows:

```run
ip route
```

```output
192.168.1.0/24 dev lo…
unreachable 192.168.1.50…
```

There's a way to the neighbours in `192.168.1.0/24`. For everybody else there has to be a line that begins with `default`,
and it's missing. (The second line is only here so that this page has something to show.) `ip route get` asks about one
address:

```run
ip route get 203.0.113.10
```

```output
ip: RTNETLINK answers: Network unreachable
```

- **The computer isn't connected.** Wi-Fi is off, the cable is out, or it got no address from the router. `ip -br address`
  shows which connections are up and what address they have.
- **The address belongs to a VPN** that isn't running.
- **The address in the message is a long one with colons.** That's IPv6, which many networks don't have. Most programs then
  try IPv4 by themselves. If one doesn't: `curl -4`, `ssh -4`.
- **It's a container** without a network, started with `--network none`.

If the line got lost, you can add it by hand, until the next restart. The address is the one of your router:

```sh
sudo ip route add default via 192.168.1.1
```

## A server that's restarting

While you wait, the messages change, and each one is good news: first `Connection timed out` or `No route to host` (it's
still off), then `Connection refused` (it's on, but SSH isn't ready), then you're in. In a script, [wait until the port
answers](/howto/wait-until-a-port-answers/). `ssh` ends with status 255 in all these cases, `curl` with 7 or 28.

## Usual mistakes

- **Adding routes because the message says "route".** With `No route to host`, there's nearly always one. The machine at its end
  is missing, or says no.
- **Restarting the web server.** If only that were stopped, you'd see [`Connection refused`](/errors/connection-refused/).
- **On a Mac, it fails in iTerm2 or Visual Studio Code, but works in Apple's own Terminal.** Since macOS 15, other programs need
  permission to talk to the local network: System Settings, Privacy & Security, Local Network.
