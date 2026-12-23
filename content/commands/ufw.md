---
title: ufw
description: Sets up the firewall of an Ubuntu server, which decides which ports can be reached from outside.
category: Network
keywords: [firewall, open port, close port, block ip address, allow port, ubuntu firewall, uncomplicated firewall, iptables, firewalld]
usage: ufw [OPTION]... COMMAND [RULE]
options:
  - flags: ["--force"]
    text: Do it without asking, for scripts.
  - flags: ["--dry-run"]
    text: Only show the changes as rules for the kernel, without making them.
related: [commands/firewall-cmd, commands/ss, commands/nc, commands/ssh, guides/first-hour-on-a-server, errors/connection-refused]
exercises: []
---

`ufw` belongs to Ubuntu and can be installed on Debian. It isn't on this practice machine. The output comes from
an Ubuntu server.

## Switch it on without locking yourself out

Allow SSH **before** you switch the firewall on. From then on, everything from outside that no rule allows is
dropped, and that includes your next login.

```sh
sudo ufw allow OpenSSH
sudo ufw allow 80,443/tcp
sudo ufw show added
sudo ufw enable
```

`OpenSSH` stands for port 22. `sudo sshd -T | grep '^port'` shows whether your server uses that one. If it's
another, or if `ufw` says "Could not find a profile matching 'OpenSSH'", allow the port by its number:
`sudo ufw allow 2222/tcp`.

`show added` lists the rules while the firewall is still off:

```
Added user rules (see 'ufw status' for running firewall):
ufw allow OpenSSH
ufw allow 80,443/tcp
```

`enable` asks whether to go on, because it may disturb SSH connections. If the rule for SSH is in the list,
answer `y`. Then **keep this connection open** and log in from a second terminal. Only if that works, you're
done. If it doesn't, you can still type `sudo ufw disable` in the first one.

## What is allowed?

```sh
sudo ufw status
```

```
Status: active

To                         Action      From
--                         ------      ----
OpenSSH                    ALLOW       Anywhere
80,443/tcp                 ALLOW       Anywhere
OpenSSH (v6)               ALLOW       Anywhere (v6)
80,443/tcp (v6)            ALLOW       Anywhere (v6)
```

The lines with `(v6)` are for IPv6 and were created along with the others. `sudo ufw status verbose` also shows
what happens to everything else, normally `deny (incoming), allow (outgoing)`: nobody gets in, your
server's own programs get out.

## Allow and block

| After `sudo ufw` | What it does |
|---|---|
| `allow 8080/tcp` | everybody can reach port 8080 |
| `allow from 192.168.1.0/24 to any port 5432 proto tcp` | only this network can reach port 5432 |
| `limit OpenSSH` | like `allow`, but an address that tries 6 times within 30 seconds is refused for a while |
| `deny from 203.0.113.50` | nothing from this address gets in |
| `deny out 25/tcp` | this server can't send to port 25 |

Web servers, SSH and databases use TCP. Without `/tcp`, the port is opened for UDP as well. A database rarely needs to
be open to everybody: give the network or the address that uses it, as in the second line.

The first rule that fits decides. A `deny` at the end changes nothing for ports that a rule above it allows, so
put it at the top:

```sh
sudo ufw insert 1 deny from 203.0.113.50
```

If the rule is already there, further down, this only says `Skipping inserting existing rule`, and it stays where it
is. Delete it first.

## Remove a rule

Repeat the rule with `delete` in front:

```sh
sudo ufw delete allow 8080/tcp
```

Or by its number. This asks before it deletes:

```sh
sudo ufw status numbered
sudo ufw delete 3
```

After each deletion the numbers change, so look again before the next one. A number stands for one line only: the
line with `(v6)` for the same port is still there.

`sudo ufw disable` switches the firewall off and keeps the rules. `sudo ufw reset` also removes all rules, after
saving a copy in `/etc/ufw`.

## Is the firewall the reason?

From another machine, `nc -zv web01.example.com 8080` shows whether the port can be reached. If it can't:

- **"Connection refused"**: usually not the firewall. The machine answers, but no program listens on that
  port, or only on `127.0.0.1`. Look with [`sudo ss -ltnp`](/commands/ss/).
- **"Connection timed out"**: something drops the packets, `ufw` or a firewall in between. `ufw` writes some of
  what it dropped into the kernel's log:

```sh
sudo journalctl -k --since '10 min ago' | grep 'UFW BLOCK'
```

```
Dec 23 12:43:36 web01 kernel: [UFW BLOCK] IN=v0 … SRC=192.0.2.50 DST=192.0.2.10 … PROTO=TCP SPT=58650 DPT=8080 …
```

`DPT=` is the port, `SRC=` the address it came from.

## In scripts

`sudo ufw --force enable` doesn't ask. Adding a rule that exists already does no harm: it prints
`Skipping adding existing rule` and succeeds.

## Usual mistakes

- **Locked out.** SSH wasn't allowed: a new login gets no answer, while connections that are already open go on. Most
  providers have a console in their control panel that works without the network. Log in there with your name and
  password, and run `sudo ufw allow OpenSSH`. It works at once.
- **"Status: inactive".** The rules are saved but don't work yet. `sudo ufw enable` switches them on, now and
  after every restart.
- **A Docker container can be reached all the same.** Ports that Docker publishes go past `ufw`. Publish them only
  for the machine itself: `-p 127.0.0.1:8080:80`.
- **The port is allowed, and still nobody gets through.** Many providers have a second firewall in their control
  panel. Both have to let it in.
- **"Must specify 'tcp' or 'udp' with multiple ports"**: write `80,443/tcp`.
- **Fedora and Red Hat** use another program, [`firewall-cmd`](/commands/firewall-cmd/):
  `sudo firewall-cmd --permanent --add-service=https`, then `sudo firewall-cmd --reload`.
