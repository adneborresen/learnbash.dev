---
title: firewall-cmd
description: Sets up firewalld, the firewall of Fedora, Red Hat, Rocky and Alma, which decides which ports can be reached from outside.
category: Network
keywords: [firewalld, open port fedora, open port red hat, open port rocky linux, close port, "firewalld is not running", rich rule, port forwarding, firewall zones, allow ssh only from one ip, rhel firewall, list open ports firewall]
usage: firewall-cmd [--permanent] [--zone=ZONE] OPTION...
options:
  - flags: ["--state"]
    text: Show whether the firewall is running.
  - flags: ["--list-all"]
    text: Show everything a zone allows, with its services, ports and rules.
  - flags: ["--list-all-zones"]
    text: Show everything that each zone allows, also those that are not in use.
  - flags: ["--permanent"]
    text: Write the change to the saved rules, or list those; the running firewall stays as it is until a reload.
  - flags: ["--reload"]
    text: Load the saved rules; changes that were not saved are gone, open connections stay.
  - flags: ["--runtime-to-permanent"]
    text: Save the rules that are in force now, so that they are still there after a restart.
  - flags: ["--zone"]
    arg: ZONE
    text: Work with this zone instead of the default one.
  - flags: ["--add-service"]
    arg: SERVICE
    text: Allow a service by its name, such as ssh or https.
  - flags: ["--remove-service"]
    arg: SERVICE
    text: Stop allowing a service.
  - flags: ["--add-port"]
    arg: PORT/PROTOCOL
    text: Allow a port, such as 8080/tcp, or several in a row, such as 5000-5010/udp.
  - flags: ["--remove-port"]
    arg: PORT/PROTOCOL
    text: Stop allowing a port.
  - flags: ["--timeout"]
    arg: TIME
    text: With an option that adds something, take it back after this time, such as 5m; not together with --permanent.
  - flags: ["--list-services"]
    text: Show only the services that are allowed.
  - flags: ["--list-ports"]
    text: Show only the ports that were opened by their number.
  - flags: ["--get-services"]
    text: List the names of all services that firewalld knows.
  - flags: ["--info-service"]
    arg: SERVICE
    text: Show which ports belong to a service.
  - flags: ["--query-service"]
    arg: SERVICE
    text: Answer yes or no to whether a service is allowed, also with the exit status.
  - flags: ["--query-port"]
    arg: PORT/PROTOCOL
    text: Answer yes or no to whether a port was opened by its number, also with the exit status.
  - flags: ["--get-zones"]
    text: List the names of all zones.
  - flags: ["--get-active-zones"]
    text: Show which zones are in use, and for which network cards and addresses.
  - flags: ["--get-default-zone"]
    text: Show the zone that applies where no other is set.
  - flags: ["--set-default-zone"]
    arg: ZONE
    text: Make this the default zone, at once and for good.
  - flags: ["--add-source"]
    arg: ADDRESS
    text: Put an address or a network into a zone, whichever network card it comes through.
  - flags: ["--remove-source"]
    arg: ADDRESS
    text: Take an address or a network out of a zone.
  - flags: ["--change-interface"]
    arg: DEVICE
    text: Move a network card into a zone.
  - flags: ["--add-rich-rule"]
    arg: RULE
    text: Add a rule with more conditions, for example one port for one address.
  - flags: ["--remove-rich-rule"]
    arg: RULE
    text: Remove a rich rule, written as --list-rich-rules shows it.
  - flags: ["--list-rich-rules"]
    text: Show the rich rules of a zone.
  - flags: ["--add-forward-port"]
    arg: RULE
    text: Pass on what arrives at one port to another port or another machine.
  - flags: ["--remove-forward-port"]
    arg: RULE
    text: Stop passing on a port, with the rule written as --list-forward-ports shows it.
  - flags: ["--list-forward-ports"]
    text: Show which ports are passed on, and where to.
  - flags: ["--add-masquerade"]
    text: Let other machines go out with this machine's address, as a router does.
  - flags: ["-q", "--quiet"]
    text: Print nothing; only the exit status says how it went.
related: [commands/ufw, commands/ss, errors/no-route-to-host, guides/selinux, guides/networking-basics, commands/iptables]
exercises: []
---

`firewall-cmd` is how you talk to `firewalld`. That's the firewall of Fedora, Red Hat, Rocky and Alma; Ubuntu has
[`ufw`](/commands/ufw/) instead. This practice machine has neither. The output comes from an Ubuntu server on which
firewalld was installed, so the zones and the services in yours may be others.

## What's open?

```sh
sudo firewall-cmd --state
sudo firewall-cmd --list-all
```

```
running
public (default, active)
  target: default
  …
  interfaces: enp0s5
  sources:
  services: dhcpv6-client ssh
  ports:
  …
  forward-ports:
  …
  rich rules:
```

Only what's listed gets in: here SSH, and the messages with which a router hands out IPv6 addresses
(`dhcpv6-client`). On Red Hat there's often `cockpit` as well, a control panel for the browser at port 9090. `ping` is
answered. Everything else is turned away, with [`No route to host`](/errors/no-route-to-host/) at the other end. Your
server's own programs may go out.

## Open a service or a port

There are **two lists**: the rules in force now, and the saved ones, which are loaded at a start. Without
`--permanent`, you change the first, with it the second:

| Command | Now | After a restart |
|---|---|---|
| `sudo firewall-cmd --add-service=https` | open | closed |
| `sudo firewall-cmd --permanent --add-service=https` | closed | open |

So try it out first, test from another machine, and save it when it works:

```sh
sudo firewall-cmd --add-service=https
sudo firewall-cmd --runtime-to-permanent
```

This saves everything that's open at the moment, also a port you opened for a test. Most instructions do it the other
way round: change the saved list, then load it. That's just as good:

```sh
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload
```

A service is a name for one or more ports. `--get-services` lists all names, and `--info-service=https` shows the port
behind one. For a program without a name, give the number, always with `/tcp` or `/udp`:

```sh
sudo firewall-cmd --add-port=8080/tcp
```

## Close it again

`--remove-service=https`, `--remove-port=8080/tcp`: with the same choice between now and for good. Connections that
are already open stay open.

## Don't lock yourself out

SSH is allowed from the beginning. It becomes dangerous when you change who may use it, its port, or its zone. So set
an alarm clock first. In this example, SSH is only for the office network from now on:

```sh
sudo systemd-run --on-active=5m firewall-cmd --reload
sudo firewall-cmd --add-rich-rule='
  rule family=ipv4 source address=192.168.1.0/24 service name=ssh accept'
sudo firewall-cmd --remove-service=ssh
```

The first line loads the saved rules again after five minutes, whatever happens to you. The other two only change what's
in force now. Log in from a **second** terminal. If that works, save it within the five minutes with
`--runtime-to-permanent`. If not, wait: then everything is as before.

- **SSH gets a new port:** open that one first (`--add-port=2222/tcp`), log in through it, then remove the old one.
  Where [SELinux](/guides/selinux/#a-program-on-an-unusual-port) is on, it has to know the new port too.
- **firewalld isn't running yet**, and you don't know what it will allow: `sudo firewall-offline-cmd --list-all` looks
  at the saved rules, and `sudo firewall-offline-cmd --add-service=ssh` adds to them.

`--timeout=5m` opens something for five minutes only. It doesn't work with the `--remove-…` options.

## Only for one address

A *rich rule* takes more conditions. This one lets a single machine use PostgreSQL:

```sh
sudo firewall-cmd --add-rich-rule='rule family=ipv4 source address=192.168.1.30 port port=5432 protocol=tcp accept'
```

It only makes a difference if the port isn't open to everybody at the same time. With `drop` at the end instead, and
without the port, nothing from this address gets in, and it gets no answer. `--remove-rich-rule` with the same text
removes the rule. Rich rules need `--permanent` or `--runtime-to-permanent` as well, or they're gone after a restart.

## Zones

A zone is a list of rules with a name. Everything that arrives belongs to exactly one zone: to the one its address was
put into, otherwise to the one of the network card, otherwise to the default zone. A server with one network card and
the same rules for everybody needs only the default zone, and you can leave out `--zone`.

A second one makes sense for a network you trust more. Everybody in the office may use port 8080, nobody else:

```sh
sudo firewall-cmd --permanent --zone=internal --add-source=192.168.1.0/24
sudo firewall-cmd --permanent --zone=internal --add-port=8080/tcp
sudo firewall-cmd --reload
sudo firewall-cmd --get-active-zones
```

```
internal
  sources: 192.168.1.0/24
public (default)
  interfaces: enp0s5
```

Only the rules of `internal` count for the office now. If the website is open in `public`, open it here as well. Of
the zones that exist already, `trusted` lets everything in, `block` refuses everything, and `drop` doesn't even
answer.

Look at the default zone on a machine you don't know: `--get-default-zone`. Fedora Workstation has one of its own, in
which all ports from 1025 are open.

## Forward a port

Users come to port 80, the program listens at 8080:

```sh
sudo firewall-cmd --add-forward-port=port=80:proto=tcp:toport=8080
```

Port 8080 itself can stay closed. From the machine itself this doesn't work, so test it from another one. To pass on
to another machine, add its address, and let the answers come back this way:

```sh
sudo firewall-cmd --add-forward-port=port=80:proto=tcp:toaddr=192.168.1.30:toport=8080
sudo firewall-cmd --add-masquerade
```

The other machine then sees this machine's address instead of the visitors'.

## In scripts

`sudo firewall-cmd -q --query-service=https` succeeds if the service is allowed now, and fails with 1 if not. Adding
something twice is harmless: there's a warning, and the exit status is 0.

## Usual mistakes

- **It says `success`, and the port is still closed.** After `--permanent`, `--reload` is missing. Or `--permanent`
  was missing, and the server has restarted since. Compare `--list-all` with `--permanent --list-all`.
- **`FirewallD is not running`.** Then nothing is blocked by it either. `sudo systemctl enable --now firewalld` starts
  it, now and with the system. If the command itself isn't found: `sudo dnf install firewalld`.
- **`Warning: ALREADY_ENABLED`**: the rule was there already, in the list you changed. The other list may still lack
  it.
- **`INVALID_PORT: bad port`**: write `8080/tcp`, not `8080`. **`INVALID_SERVICE`**: there's no service with this
  name.
- **`Authorization failed`**: `sudo` is missing.
- **ufw and firewalld on the same machine.** Then a port has to be open in both. Choose one, and switch the other off:
  `sudo ufw disable`.
- **The port is open, and it still doesn't work.** Does a program listen there, and not only at `127.0.0.1`? Look with
  [`ss -ltnp`](/commands/ss/). And many providers have a second firewall in their control panel.
- **A Docker container can be reached all the same.** Ports that Docker publishes normally go past these rules.
