---
title: How do I give a machine a fixed IP address?
description: "Give a Linux machine an address that never changes: in the router, or with netplan, nmcli or /etc/network/interfaces, and without cutting yourself off."
category: Network
keywords: [static ip, static ip ubuntu server, netplan static ip, nmcli static ip, raspberry pi static ip, debian static ip, dhcp reservation, "gateway4 has been deprecated", set ip address permanently, "/etc/netplan", netplan try, netplan generate]
related: [commands/ip, commands/nmcli, guides/networking-basics, howto/my-ip-address, errors/no-route-to-host, howto/change-the-dns-server]
exercises: []
---

At home and in an office, **do it in the router** and leave the machine as it is. The router recognises a machine by
its hardware address, the one behind `link/ether`:

```sh
ip address
```

```
2: enp0s5: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 …
    link/ether 52:54:00:12:34:57 brd ff:ff:ff:ff:ff:ff
    inet 192.168.1.120/24 …
```

In the router's settings, look for "DHCP reservation", "static lease" or "always give this device the same address".
The machine goes on asking for its address, and always gets the same one. All fixed addresses are then in one place,
none is given out twice, and a mistake can't cut you off.

**A server at a cloud provider** gets its address from the provider. Don't change it on the machine: it would only be
unreachable. Order a fixed address in the control panel.

Set it on the machine itself if you can't change the router, or if the machine has to work without it. The output
below comes from an Ubuntu server; this practice machine has no network card.

## Before you start

You need four things. `ip -4 address` and `ip route` show what the machine has now, `resolvectl status` or
`/etc/resolv.conf` its name servers:

| What | Example | How to choose it |
|---|---|---|
| Name of the network card | `enp0s5` | as in `ip address`, between the two colons |
| Address with the size of the network | `192.168.1.50/24` | in the same network as now, but **outside the range that the router hands out**, or two machines may get the same one |
| Gateway | `192.168.1.1` | the address behind `default via` in `ip route` |
| Name servers | `192.168.1.1`, `1.1.1.1` | often the router itself |

If you're connected with [SSH](/commands/ssh/), the connection stops as soon as the address changes. Log in again at
the new one. Have a second way in before you begin: a screen and a keyboard, or the console in the provider's control
panel.

## Ubuntu server: netplan

Leave the existing file in `/etc/netplan` alone and add one of your own. The files are read in the order of their
names, and for the same setting the later one wins. Only lists are joined: if there's a fixed address in the old file
already, change it there, or the machine has both. (If the old file is called `50-cloud-init.yaml` and says at the top that changes to
it won't last, do what it says there as well.)

```sh
sudo nano /etc/netplan/60-fixed-address.yaml
```

```yaml
network:
  version: 2
  ethernets:
    enp0s5:
      dhcp4: false
      addresses:
        - 192.168.1.50/24
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses: [192.168.1.1, 1.1.1.1]
```

The spaces at the beginning of the lines say what belongs to what, so copy them exactly, and never use tabs. Then try
it, before any other `netplan` command:

```sh
sudo chmod 600 /etc/netplan/60-fixed-address.yaml
sudo netplan try
```

```
Do you want to keep these settings?
…
Press ENTER before the timeout to accept the new configuration
…
Changes will revert in 120 seconds
```

`try` switches the new settings on and **goes back by itself after two minutes** if you don't press Enter. If you sit at
the machine itself, look whether everything works, then press Enter. Over SSH your terminal freezes, because it's still
connected to the old address. So:

1. Log in to the new address from a second terminal. If that works, the settings are right.
2. Wait. After two minutes the old address is back, the first terminal wakes up and says `Reverting.`
3. Type `sudo netplan apply` there. This one stays, and this terminal is cut off for good. Go on at the new address.

If you can't get in at the new address, nothing is lost either: step 2 comes all the same. But **the file still has
the mistake in it**, and the next restart would use it. Correct it, or remove it, straight away.

**Don't type `netplan generate` or `netplan apply` before `netplan try`.** Many guides use `generate` to check the
file. But `try` goes back to what was generated last, and that's the new address already: it says `Reverting.`, and you
stay locked out. `try` checks the file itself, before it changes anything.

## Fedora, Red Hat, Raspberry Pi OS and desktops: nmcli

They use NetworkManager. (Raspberry Pi OS since version 12, Bookworm. Older instructions tell you to change
`/etc/dhcpcd.conf`, which does nothing any more.) On a desktop you can also do it in the network settings, under
"IPv4". In the terminal, find the name of the connection, then change it:

```sh
nmcli connection
sudo nmcli connection modify 'Wired connection 1' ipv4.method manual \
  ipv4.addresses 192.168.1.50/24 ipv4.gateway 192.168.1.1 ipv4.dns '192.168.1.1 1.1.1.1'
sudo nmcli connection up 'Wired connection 1'
```

`modify` only saves, `up` makes it real, and there's no way back by itself. `sudo nmtui` does the same in a window
with menus. More on the page about [`nmcli`](/commands/nmcli/).

## Debian without a desktop: /etc/network/interfaces

Look for the lines about your card in `/etc/network/interfaces`, and replace the one with `dhcp` by these three:

```
iface enp0s5 inet static
    address 192.168.1.50/24
    gateway 192.168.1.1
```

The name servers go into `/etc/resolv.conf`, one per line: `nameserver 192.168.1.1`. `sudo ifquery enp0s5` checks the
first file: it prints address, gateway and netmask, or says in which line the mistake is. Then restart the machine.
(`sudo systemctl restart networking` is quicker, but the program that asked for the automatic address may go on
running, and the machine has two.)

## Check it

```sh
ip -br -4 address
ip route
ping -c 1 192.168.1.1
getent hosts example.com
```

```
lo               UNKNOWN        127.0.0.1/8
enp0s5           UP             192.168.1.50/24
default via 192.168.1.1 dev enp0s5 proto static
192.168.1.0/24 dev enp0s5 proto kernel scope link src 192.168.1.50
…
```

The third line asks the router, the fourth a name server. Restart the machine once while you're still sitting next to
it: now you know that the address stays.

## Usual mistakes

- **`gateway4 has been deprecated`.** That's from an older guide. Write `routes:` with `to: default` as above.
- **`Permissions for … are too open`.** `chmod 600` is missing: these files may contain passwords.
- **`address '192.168.1.50' is missing /prefixlength`**: add `/24`. `nmcli` doesn't complain, takes it as `/32`, and
  the machine doesn't find its neighbours.
- **`inconsistent indentation`**, `tabs are not allowed for indent`: count the spaces. `netplan try` shows the line it
  doesn't understand, and hasn't changed anything yet.
- **Nothing changes, and there's no message.** The name of the network card in the file is wrong. netplan doesn't
  mention that.
- **Two addresses at once.** `dhcp4: false` is missing.
- **The address works, but not the internet**: the gateway is missing or wrong, see `ip route`. If only names don't
  work, it's the name servers.
- **It works for a week, then breaks off now and then.** The router has given the same address to another device.
  Choose one outside its range.
