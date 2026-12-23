---
title: "Your own VPN with WireGuard"
description: "Connect a laptop and a phone to your server or home network with WireGuard: keys, both configuration files, the firewall, and what to check when nothing gets through."
category: Work on servers
keywords: [wireguard, vpn server, own vpn, wg-quick, wg show, "wg0.conf", AllowedIPs, wireguard ubuntu, wireguard no handshake, wireguard phone qr code, reach home network, "Required key not available"]
related: [guides/networking-basics, commands/ufw, commands/iptables, commands/sysctl, commands/ip, guides/ssh-keys, commands/systemctl, guides/first-hour-on-a-server]
exercises: []
---

A VPN is a private network over the internet. Your laptop gets a second address, and reaches your server as if both were in the same
building. Everything in between is encrypted. People use it for two things:

- **A service that only you should reach**, such as a database or an admin page. It listens only on the VPN address, and the internet
  doesn't see it.
- **The network behind the server**, at home or in the company: the printer, the file server, the machine without a public address.

If you only need one port of one server now and then, [a tunnel with `ssh -L`](/commands/ssh/#reach-something-behind-the-server) does it
without any setup.

WireGuard is part of the Linux kernel. There are no accounts and no passwords. Each machine has a pair of keys, as with
[SSH](/guides/ssh-keys/): the private one stays where it is, the public one goes to the other side.

(This practice machine has no network and no WireGuard. We ran the examples on Ubuntu servers, 24.04 and 26.04. A second, separate network
on the same server took the part of the laptop.)

## The plan

| Machine | Address on the internet | Address in the VPN |
|---|---|---|
| Server `web01` | 203.0.113.10 | 10.8.0.1 |
| Laptop | any | 10.8.0.2 |
| Phone | any | 10.8.0.3 |

The addresses in the VPN are your choice. Take a [private range](/guides/networking-basics/#private-addresses) that neither your home
nor the network behind the server uses. Don't take `192.168.0.0/24` or `192.168.1.0/24`: very many homes have these already.

One side must be reachable from the internet, with a fixed address or name. That's the server. For a server at home, the router has to
pass on UDP port 51820 to it.

## 1. Keys

On **both** machines:

```sh
sudo apt install wireguard          # Fedora: wireguard-tools
sudo sh -c 'umask 077; cd /etc/wireguard; wg genkey | tee private.key | wg pubkey'
```

```
WidT9tKJEF7YY/9Wa8a5mj0p91tTzCHxMWYNSlxkISU=
```

The line it prints is the **public** key of this machine. Note it, the other side needs it. The private one is now in
`/etc/wireguard/private.key`, and `umask 077` made sure that only root can read it. Never send it to anybody. And don't do this twice on
one machine: it overwrites the old key, and the other side no longer recognises the machine.

## 2. The server

`sudo cat /etc/wireguard/private.key` shows the private key. Copy it, and write the settings with `sudo nano /etc/wireguard/wg0.conf`.
`wg0` will be the name of the network card:

```
[Interface]
Address = 10.8.0.1/24
ListenPort = 51820
PrivateKey = the-private-key-of-the-server

# laptop
[Peer]
PublicKey = f8pOa9b3Q1SMW3ExnhJ45rDkTZSu5V1nz50seid/LE8=
AllowedIPs = 10.8.0.2/32
```

`[Interface]` is this machine itself. Each `[Peer]` is one machine on the other side, here the laptop with *its* public key. Then
open the port, start it, and let it start with the system:

```sh
sudo chmod 600 /etc/wireguard/wg0.conf
sudo ufw allow 51820/udp
sudo systemctl enable --now wg-quick@wg0
```

WireGuard uses UDP, not TCP. If your provider has a firewall in its control panel, open the port there too. On Fedora and Red Hat, it's
[`sudo firewall-cmd --permanent --add-port=51820/udp`](/commands/firewall-cmd/), then `sudo firewall-cmd --reload`.

## 3. The laptop

The same file on the laptop, `/etc/wireguard/wg0.conf`, seen from the other side:

```
[Interface]
Address = 10.8.0.2/24
PrivateKey = the-private-key-of-the-laptop

# web01
[Peer]
PublicKey = WidT9tKJEF7YY/9Wa8a5mj0p91tTzCHxMWYNSlxkISU=
Endpoint = 203.0.113.10:51820
AllowedIPs = 10.8.0.0/24
```

`Endpoint` is where the server can be found. The server needs no such line for the laptop: it remembers where the last packet came
from. That's why it goes on working when the laptop changes from one network to another.

On a laptop, you usually switch it on and off by hand:

```
$ sudo wg-quick up wg0
[#] ip link add wg0 type wireguard
[#] wg setconf wg0 /dev/fd/63
[#] ip -4 address add 10.8.0.2/24 dev wg0
[#] ip link set mtu 1420 up dev wg0
```

It shows the commands it runs. `sudo wg-quick down wg0` ends it. For Mac and Windows there's an app from wireguard.com that takes the same
file.

## 4. Does it work?

`wg-quick up` also succeeds when the server can't be reached. So send something through, then look:

```
$ ping -c 3 10.8.0.1
PING 10.8.0.1 (10.8.0.1) 56(84) bytes of data.
64 bytes from 10.8.0.1: icmp_seq=1 ttl=64 time=30.3 ms
…
$ sudo wg show
interface: wg0
  public key: f8pOa9b3Q1SMW3ExnhJ45rDkTZSu5V1nz50seid/LE8=
  private key: (hidden)
  listening port: 40616

peer: WidT9tKJEF7YY/9Wa8a5mj0p91tTzCHxMWYNSlxkISU=
  endpoint: 203.0.113.10:51820
  allowed ips: 10.8.0.0/24
  latest handshake: 2 seconds ago
  transfer: 476 B received, 532 B sent
```

**`latest handshake` is the line that counts.** It means that both sides have recognised each other's keys. If it's missing, nothing got
through, or a key is wrong. An old handshake is normal when nobody sends anything.

Now let a service listen on `10.8.0.1` instead of `0.0.0.0`. The laptop reaches it, the internet doesn't. If `ufw` is on, it also
guards the VPN, so allow the port there: `sudo ufw allow in on wg0 to any port 5432 proto tcp`.

## What AllowedIPs means

The line does two things at once. On the laptop, `AllowedIPs = 10.8.0.0/24` says:

- **Out:** packets *to* these addresses go into the tunnel to this peer. Everything else takes the normal way.
- **In:** from this peer, only packets *from* these addresses are accepted. All others are dropped.

So the server has `10.8.0.2/32` for the laptop, exactly one address, and each peer has its own. If two peers have the same addresses, the
last one in the file gets them, and the first gets nothing, without a warning. The laptop has the whole network, because it reaches the
phone through the server too. For that, the server has to pass packets on, as in the next section. The rule for `ufw` is then
`route allow in on wg0 out on wg0`.

## The network behind the server

The laptop should also reach `192.168.1.30`, a machine in the server's local network. That takes three things.

**The laptop** has to send these packets into the tunnel: `AllowedIPs = 10.8.0.0/24, 192.168.1.0/24`. Then `sudo wg-quick down wg0`,
and `up` again. (`reload` wouldn't be enough for a new network.)

**The server** has to pass packets on. That's off at first, and one [kernel setting](/commands/sysctl/) switches it on:

```sh
echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/60-wireguard.conf
sudo sysctl -p /etc/sysctl.d/60-wireguard.conf
sudo ufw route allow in on wg0 out on enp0s5     # if ufw is on; enp0s5: the card of the local network
```

**The way back.** The machine at `192.168.1.30` doesn't know where `10.8.0.2` is, and its answer gets lost. The clean way is a route in
the router of that network: `10.8.0.0/24` through the server's local address. If you can't change the router, the server can put its own
address on the packets. This is called NAT. Two more lines under `[Interface]` on the server do it:

```
PostUp = iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o enp0s5 -j MASQUERADE
PostDown = iptables -t nat -D POSTROUTING -s 10.8.0.0/24 -o enp0s5 -j MASQUERADE
```

Then `sudo systemctl restart wg-quick@wg0`. If the command `iptables` is missing on the server, install it first, or the VPN won't start at
all. If you only want to reach the server itself, you need none of this.

Does the place where you are use the same addresses as the network behind the server? Then only one of the two can be reached. That's
common with `192.168.1.0/24`. One of them has to change.

## Add a phone

Every device gets its own keys and its own address. Make the phone's keys on the server, in a folder that only you can open:

```sh
sudo apt install qrencode
mkdir -m 700 phone && cd phone
wg genkey | tee phone.key | wg pubkey       # prints the public key
cat phone.key                               # the private key
```

Now write a file `phone.conf` there. It looks like the laptop's, but with `Address = 10.8.0.3/24` and the phone's private key. Show it as a
picture, scan that with the WireGuard app, and delete the folder:

```sh
qrencode -t ansiutf8 < phone.conf
cd .. && rm -r phone
```

The picture contains the private key, so nobody else should see it. In the server's `wg0.conf`, add another `[Peer]` with the phone's public
key and `AllowedIPs = 10.8.0.3/32`. Load it with `sudo systemctl reload wg-quick@wg0`. The other connections stay.

If a device is lost, delete its `[Peer]` and reload. It can't get in any more.

## All traffic through the VPN

`AllowedIPs = 0.0.0.0/0` on the laptop sends everything through the server, for example in the Wi-Fi of a hotel. The server then needs
forwarding and NAT as above, with its card to the internet. A line `DNS = 9.9.9.9` under `[Interface]` on the laptop makes sure that
names aren't asked for in the hotel's network either. If the laptop also has an IPv6 address, that traffic still goes past the VPN,
unless the VPN has IPv6 addresses too and you add `::/0`.

**Never do this on a machine that you're logged in to over SSH.** Its answers to you also go into the tunnel, and your connection is dead.
Write only the networks you need. If you have to try it on a server, let it undo itself:

```sh
sudo systemd-run --on-active=5m wg-quick down wg0
```

## When it doesn't work

| What you see | What to do |
|---|---|
| No `latest handshake`, `0 B received` | The server never answered. See the list below |
| Handshake, but no answer to `ping` | `AllowedIPs` on one side doesn't contain the address of the other, or a firewall drops it |
| `ping` works, but the service can't be reached | `ufw` lets `ping` through without a rule. A service [needs one](#4-does-it-work) |
| After a restart, a service says `Cannot assign requested address` | It started before the VPN, when `10.8.0.1` didn't exist yet. With `sudo systemctl edit NAME`, add the line `[Unit]`, and under it `After=wg-quick@wg0.service` |
| `ping: sendmsg: Required key not available` | No peer has this address in its `AllowedIPs` |
| `ping: sendmsg: Destination address required` | The peer hasn't connected yet, so nobody knows where it is. Start from the other side |
| `Key is not the correct length or format` | The key wasn't copied completely. It has 44 characters and ends in `=` |
| `` `wg0' already exists `` | It's running already. `sudo wg-quick down wg0` first |
| `resolvconf: command not found` | The `DNS` line needs this program. On Debian: `sudo apt install openresolv` |
| `Warning: … is world accessible` | Everybody can read the private key: `sudo chmod 600` the file |
| `Permission denied`, although you used `sudo` | On Ubuntu 26.04, `wg-quick` may read only files in `/etc/wireguard`. Move yours there |
| After a pause, the server can't reach the laptop | The laptop's router has forgotten the connection. Write `PersistentKeepalive = 25` under `[Peer]` on the laptop |
| It hangs after a restart of the server | Wait about 20 seconds. The laptop notices by itself and makes a new handshake |

**No handshake?** WireGuard never says what's wrong, because it doesn't answer strangers. A closed port and a wrong key look the same.
Check in this order:

1. Is it running on the server? `sudo wg show` there.
2. Is UDP port 51820 open, in the server's firewall and in the one of the provider? `nc -z` can't tell you, because it tests TCP.
3. Is the address after `Endpoint` right?
4. Does each side have the *other* side's public key? The `public key` that `sudo wg show` prints here must be the `peer` there.
