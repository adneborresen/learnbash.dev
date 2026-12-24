---
title: iptables
description: "Shows and changes the firewall rules in the kernel. With its successor nft, and how to close a server without locking yourself out."
category: Network
keywords: [iptables, nftables, nft, "nftables.conf", ip6tables, iptables-save, iptables-persistent, iptables list rules, flush iptables, delete iptables rule, open port iptables, "Bad rule (does a matching rule exist in that chain?)"]
usage: iptables [-t TABLE] COMMAND [CHAIN] [RULE]
options:
  - flags: ["-S", "--list-rules"]
    text: Show the rules the way you would type them.
  - flags: ["-L", "--list"]
    text: Show the rules as a table.
  - flags: ["-n", "--numeric"]
    text: With -L, show addresses and ports as numbers, which is also much faster.
  - flags: ["-v", "--verbose"]
    text: With -L, also show the network cards and how many packets each rule has caught.
  - flags: ["--line-numbers"]
    text: With -L, put a number in front of each rule.
  - flags: ["-A", "--append"]
    arg: CHAIN
    text: Add a rule at the end of the chain.
  - flags: ["-I", "--insert"]
    arg: CHAIN
    text: Add a rule at the beginning of the chain, or at the number that follows.
  - flags: ["-D", "--delete"]
    arg: CHAIN
    text: Delete a rule, given by its number or by its full text.
  - flags: ["-P", "--policy"]
    arg: CHAIN
    text: Set what happens to packets that no rule fits, ACCEPT or DROP.
  - flags: ["-F", "--flush"]
    text: Delete all rules of a chain, or of all chains; the policy stays as it is.
  - flags: ["-t", "--table"]
    arg: TABLE
    text: Work with another table, such as nat for the translation of addresses.
  - flags: ["-p", "--protocol"]
    arg: PROTOCOL
    text: Only packets of this protocol, such as tcp, udp or icmp.
  - flags: ["-s", "--source"]
    arg: ADDRESS
    text: Only packets from this address or network.
  - flags: ["-i", "--in-interface"]
    arg: DEVICE
    text: Only packets that come in through this network card.
  - flags: ["-m", "--match"]
    arg: NAME
    text: Load an extension with more conditions, such as multiport or conntrack.
  - flags: ["-j", "--jump"]
    arg: TARGET
    text: What to do with a packet that fits, such as ACCEPT, DROP or REJECT.
related: [commands/ufw, commands/firewall-cmd, commands/ss, commands/nc, guides/networking-basics, howto/stop-password-guessing-on-ssh, errors/connection-timed-out]
exercises: []
---

To open or close a port, use [`ufw`](/commands/ufw/) on Ubuntu and [`firewall-cmd`](/commands/firewall-cmd/) on Fedora and Red
Hat. This page is for reading the rules that are there, and for machines that have neither.

`iptables` is the older command, `nft` the newer one. On current systems, both write into the same part of the kernel. The practice
machine has no firewall. The output comes from an Ubuntu 24.04 server.

## Read the rules

```sh
sudo iptables -S
```

```
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p icmp -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -j ACCEPT
-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
```

There are three lists, called *chains*: `INPUT` for what comes to this machine, `OUTPUT` for what it sends, and `FORWARD` for what it
passes on to others, for example to containers. The kernel goes through the chain from top to bottom. **The first rule that fits
decides**, and the rest isn't read. If none fits, the *policy* decides. That's the line with `-P`.

So this server lets in its own programs (`lo`), answers to connections that are open already, ping, SSH and the web. Everything else is
dropped. With `ufw`, you also see lines such as `-A INPUT -j ufw-before-input`. They send the packet through the list of that name, which
is further down. As a table, with the number of packets that each rule has caught:

```sh
sudo iptables -L INPUT -n -v --line-numbers
```

```
Chain INPUT (policy DROP 3 packets, 180 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1       52  4732 ACCEPT     0    --  lo     *       0.0.0.0/0            0.0.0.0/0
2       16   764 ACCEPT     0    --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    84 ACCEPT     1    --  *      *       0.0.0.0/0            0.0.0.0/0
4        1    60 ACCEPT     6    --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
5        2   120 ACCEPT     6    --  *      *       0.0.0.0/0            0.0.0.0/0            multiport dports 80,443
```

In the column `prot`, 0 means everything, 1 is ping (icmp) and 6 is TCP. Newer versions write the names. Don't leave out `-v`. Without it,
the column `in` is missing, and rule 1 looks as if it let everybody in.

That's not everything yet. `sudo ip6tables -S` shows the rules for IPv6, and `sudo nft list ruleset` shows both together, also the rules
of other programs such as `fail2ban`.

## Let in SSH and the web, and nothing else

This is for a server where `sudo iptables -S` shows only the three lines with `-P`. If there are rules already, find out who made them.

A mistake here **locks you out of the server**. So first set an alarm. In five minutes it opens everything again, by deleting all rules
in `INPUT`:

```sh
sudo systemd-run --unit=undo-firewall --on-active=5m \
  sh -c 'iptables -P INPUT ACCEPT; iptables -F INPUT'
```

Then the rules, and the policy at the very end. If SSH has another port on your server (`sudo sshd -T | grep '^port'`), change the 22:

```sh
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A INPUT -p icmp -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
sudo iptables -P INPUT DROP
```

Log in from a **second** terminal. If that works, cancel the alarm: `sudo systemctl stop undo-firewall.timer`. If it doesn't, wait. The
alarm can be up to a minute late. (Don't rely on `iptables-apply` instead. On a server without rules, it said `Reverting to old iptables
rules... done.`, but the new ones stayed.)

## Change and delete

| After `sudo iptables` | What it does |
|---|---|
| `-A INPUT -p tcp --dport 5432 -s 192.168.1.0/24 -j ACCEPT` | only this network can reach port 5432 |
| `-I INPUT 1 -s 198.51.100.23 -j DROP` | nothing from this address gets in |
| `-D INPUT 6` | deletes rule 6. Look at the numbers again before the next one |
| `-D INPUT -p tcp --dport 5432 -s 192.168.1.0/24 -j ACCEPT` | deletes the rule with exactly this text |

`-I` puts the rule at the top, `-A` at the end. A new rule at the end often does nothing, because a rule above it has decided already, for
example a `REJECT` for everybody. Then use `-I`.

## IPv6 needs its own rules

`iptables` is only for IPv4. After the lines above, every port is still open for IPv6. So once more, with an alarm of its own:

```sh
sudo systemd-run --unit=undo-firewall6 --on-active=5m \
  sh -c 'ip6tables -P INPUT ACCEPT; ip6tables -F INPUT'
sudo ip6tables -A INPUT -i lo -j ACCEPT
sudo ip6tables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo ip6tables -A INPUT -p ipv6-icmp -j ACCEPT
sudo ip6tables -A INPUT -s fe80::/10 -p udp --dport 546 -j ACCEPT
sudo ip6tables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo ip6tables -A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
sudo ip6tables -P INPUT DROP
```

Two lines are different, and both are needed. With `ipv6-icmp`, machines find each other. Without it, nobody gets through, not even to port
22. Port 546 is for DHCPv6, which gives some servers their IPv6 address. Without this line, they lose the address after a while.

## After a restart, the rules are gone

`iptables` changes only the running kernel. On Debian and Ubuntu, `iptables-persistent` saves the rules in `/etc/iptables` and loads
them at the start. Installing it **removes `ufw`**: the two packages can't be on one system together.

```sh
sudo apt install iptables-persistent
sudo netfilter-persistent save          # IPv4 and IPv6, again after every change
```

## The same as a file for nft

On a new machine, this is the better way: one file instead of all the commands above, and `inet` covers IPv4 and IPv6 together.

**The line `flush ruleset` deletes every rule in the kernel**, also those of Docker, `ufw` and `fail2ban`. They don't notice: `fail2ban`
still said that an address was banned, and it got in. Look with `sudo nft list ruleset` first, and don't use this file on a machine where
one of them is at work. On Debian and Ubuntu, the file is `/etc/nftables.conf`:

```
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
    chain input {
        type filter hook input priority filter; policy drop;

        iif "lo" accept
        ct state established,related accept
        meta l4proto { icmp, ipv6-icmp } accept
        ip6 saddr fe80::/10 udp dport 546 accept
        tcp dport 22 accept
        tcp dport { 80, 443 } accept
    }
}
```

```sh
sudo nft -c -f /etc/nftables.conf       # only check; no output means it's fine
sudo systemd-run --unit=undo-firewall --on-active=5m nft flush ruleset
sudo systemctl restart nftables
```

Test the login from a second terminal, as before. Only when it works, cancel the alarm, and load the file at every start:

```sh
sudo systemctl stop undo-firewall.timer
sudo systemctl enable nftables
```

Not earlier: with `enable`, a wrong file locks you out again after every restart, and then no alarm is running. For a change, begin again
with the check.

## Usual mistakes

- **Locked out by `iptables -F`.** It deletes the rules, but the policy `DROP` stays. First `sudo iptables -P INPUT ACCEPT`, then `-F`. If
  it has happened: restart the server from your provider's control panel. Rules that weren't saved are gone then.
- **`unknown option "--dport"`**: `-p tcp` or `-p udp` must come before it.
- **`` invalid port/service `80,443' specified ``**: for several ports, write `-m multiport --dports 80,443`.
- **`Bad rule (does a matching rule exist in that chain?)`**: the text after `-D` isn't exactly that of a rule. Copy it from
  `iptables -S`, and put `-D` in place of `-A`.
- **`Permission denied (you must be root)`**: `sudo` is missing, also for looking.
- **`iptables -S` shows no rules, and packets are dropped all the same.** The rules were made with `nft`. `sudo nft list ruleset` shows them.
- **`Warning: iptables-legacy tables present`**: there's a second set of rules, made with the old version of the command. Both sets count,
  and `nft` doesn't show this one. Look at it with `sudo iptables-legacy -S`.
- **`iptables: command not found`**: new systems often have only `nft`. Read the rules with `sudo nft list ruleset`.
- **Rules in `INPUT` don't stop Docker.** Packets to containers go through `FORWARD`.
  [Publish the port](/guides/docker-basics/#open-to-the-whole-world) only on `127.0.0.1`.
