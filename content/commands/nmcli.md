---
title: nmcli
description: Sets up network connections with NetworkManager, on Fedora, Red Hat and most desktops. Wi-Fi, a fixed address, DNS servers.
category: Network
keywords: [networkmanager, connect to wifi terminal, wifi command line, static ip fedora, static ip red hat, set dns server linux, restart network connection, list wifi networks, nmtui, device unmanaged, ifcfg, wifi password, wifi from terminal, wlan, wifi]
usage: nmcli [OPTION]... device|connection|general|radio [COMMAND]
options:
  - flags: ["-a", "--ask"]
    text: Ask for what is missing, such as the password of a Wi-Fi.
  - flags: ["-f", "--fields"]
    arg: FIELDS
    text: Show only these columns or settings, separated by commas.
  - flags: ["-g", "--get-values"]
    arg: FIELDS
    text: Print only the values of these fields, without headers, for scripts.
  - flags: ["-t", "--terse"]
    text: Separate the columns with colons and leave out headers, for scripts.
  - flags: ["-p", "--pretty"]
    text: Add headers and lines, for people.
  - flags: ["-s", "--show-secrets"]
    text: Show saved passwords instead of hiding them.
  - flags: ["-w", "--wait"]
    arg: SECONDS
    text: Wait no longer than this for a connection to go on or off.
  - flags: ["-c", "--colors"]
    arg: WHEN
    text: "Use colours: yes, no or auto."
related: [howto/set-a-fixed-ip-address, commands/ip, commands/firewall-cmd, guides/networking-basics, howto/my-ip-address, howto/change-the-dns-server]
exercises: []
---

`nmcli` talks to NetworkManager, which looks after the network on Fedora, Red Hat and their relatives, on Raspberry Pi
OS and on nearly every Linux desktop. It isn't on this practice machine. The output comes from an Ubuntu server on
which it was installed. Ubuntu servers normally do without it: [see below](#the-device-is-unmanaged).

## Devices and connections

```sh
nmcli device
nmcli connection
```

```
DEVICE  TYPE      STATE         CONNECTION
enp0s5  ethernet  connected     office
wlan1   wifi      disconnected  --
…

NAME        UUID                                  TYPE      DEVICE
office      3acaaab1-0ba7-4247-a353-ea0c61f2ad03  ethernet  enp0s5
ShopOffice  7a1f6f90-b1f3-4266-bdf3-79691c1e0a66  wifi      --
…
```

A **device** is a network card. A **connection** is a set of saved settings for one: automatic or fixed address, DNS
servers, the password of a Wi-Fi. Each can have several, of which one is in use. You change connections, and then
switch them on. Before you set up anything yourself, there's often one called `Wired connection 1`, or named after the
card.

`nmcli device show enp0s5` shows what the device has right now: address, gateway, DNS. `nmcli connection show office`
shows what's saved. All words can be shortened, `nmcli d` and `nmcli c` do the same as the two lines above.

## Connect to a Wi-Fi

```sh
nmcli device wifi list
sudo nmcli device wifi connect ShopOffice --ask
```

```
IN-USE  BSSID              SSID        MODE   CHAN  RATE        SIGNAL  BARS  SECURITY
        02:00:00:00:00:00  ShopOffice  Infra  1     130 Mbit/s  100     ▂▄▆█  WPA2

Password: ••••••••••••••
Device 'wlan1' successfully activated with '7a1f6f90-b1f3-4266-bdf3-79691c1e0a66'.
```

`--ask` keeps the password out of your [history](/commands/history/). The network is saved, and the machine joins it
by itself from now on. In a script, `password "$wifi_password"` takes the place of `--ask`.

To tell a guest the password, or to find it again: `sudo nmcli device wifi show-password` prints it for the network that you're in, together
with a code that a phone can read. Without `sudo`, the password may be missing, and nothing says why.

- **`Secrets were required, but not provided`**: the password is wrong or missing. Run the line with `--ask` again.
- **`No network with SSID '…' found`**: it's out of reach or hidden. For a hidden one, add `hidden yes`.
- **The list is empty**: `nmcli radio` says whether Wi-Fi is switched off. `sudo nmcli radio wifi on` switches it on.
  If `nmcli device` shows no `wifi` at all, the driver is missing, or on Fedora and Red Hat the package
  `NetworkManager-wifi`.

## A fixed address

```sh
sudo nmcli connection modify office ipv4.method manual \
  ipv4.addresses 192.168.1.50/24 ipv4.gateway 192.168.1.1 ipv4.dns '192.168.1.1 1.1.1.1'
sudo nmcli connection up office
```

`office` is the name from `nmcli connection`. `modify` only saves. Nothing changes until `up`, and then a connection
over SSH breaks off if the address is a new one. [Set a fixed IP address](/howto/set-a-fixed-ip-address/) explains how to
choose one, and other ways to do it.

Back to an automatic address:

```sh
sudo nmcli connection modify office ipv4.method auto ipv4.addresses '' ipv4.gateway '' ipv4.dns ''
sudo nmcli connection up office
```

## A new connection

If the device has none yet, or if you want a second one to switch to, `add` makes it. The settings have the same names
as with `modify`; without them, the address is automatic:

```sh
sudo nmcli connection add type ethernet con-name warehouse ifname enp0s5 \
  ipv4.method manual ipv4.addresses 192.168.1.60/24 ipv4.gateway 192.168.1.1
sudo nmcli connection up warehouse
```

`con-name` is the name you choose, `ifname` the device. The connection is also there after a restart. If a device has
several, `connection.autoconnect no` keeps one from being switched on by itself.
`sudo nmcli connection delete warehouse` removes it.

## Other DNS servers

The address stays automatic, only the name servers are your own:

```sh
sudo nmcli connection modify office ipv4.dns '1.1.1.1 9.9.9.9' ipv4.ignore-auto-dns yes
sudo nmcli device reapply enp0s5
nmcli -g IP4.DNS device show enp0s5
```

```
1.1.1.1 | 9.9.9.9
```

Without `ignore-auto-dns`, yours are used in addition to the router's. `+ipv4.dns 9.9.9.9` adds one,
`-ipv4.dns 9.9.9.9` removes it. `reapply` takes over changes without breaking the connection. If the network has IPv6,
there may be DNS servers from there as well: `ipv6.ignore-auto-dns yes`.

## Off and on

```sh
sudo nmcli connection down office
sudo nmcli connection up office
```

**Never type the first line alone over SSH**: the second one doesn't get through any more.
`sudo nmcli connection up office` alone starts an active connection again. After `down`, another saved connection may
take over the device. `sudo nmcli device disconnect enp0s5` keeps it off.

## Where it's saved

As files in `/etc/NetworkManager/system-connections/`, one for each connection. Only root can read them, because they
contain the passwords. After a change with an editor, `sudo nmcli connection reload` reads them again, and `up` applies them. Ubuntu has
written them to `/etc/netplan/` since 23.10, with names that begin with `90-NM-`. Older versions of Red Hat have
`ifcfg-…` files in `/etc/sysconfig/network-scripts/`.

`nmcli -f NAME,FILENAME connection` shows which file belongs to which connection. (On Ubuntu it's a copy below `/run`,
made from the one in `/etc/netplan/`. Don't change the copy.)

**`nmtui`** changes the same settings in a window with menus, which is quicker if you do it once a year. On Fedora and
Red Hat it may have to be installed: `sudo dnf install NetworkManager-tui`.

## The device is unmanaged

```
DEVICE  TYPE      STATE      CONNECTION
enp0s4  ethernet  unmanaged  --
lo      loopback  unmanaged  --
```

Then something else looks after this network card, and `nmcli` answers `device is strictly unmanaged`. On an Ubuntu
server that's `systemd-networkd`, which gets its settings from the files in `/etc/netplan/`. Leave it like that, and
[change the address there](/howto/set-a-fixed-ip-address/#ubuntu-server-netplan). On Debian, the card may be listed in
`/etc/network/interfaces`. On Fedora and Red Hat, look for `unmanaged-devices` in the files below
`/etc/NetworkManager/`. Take the card out there, then `sudo systemctl restart NetworkManager`.

## In scripts

`-g` prints only the values, one below the other, and `-t -f` one line per device with colons in between:

```sh
nmcli -g IP4.ADDRESS device show enp0s5
nmcli -t -f DEVICE,STATE device
```

```
192.168.1.50/24
enp0s5:connected
…
```

## Usual mistakes

- **The settings are changed, and nothing happens.** `sudo nmcli connection up NAME` is missing.
- **The address without `/24`.** `nmcli` takes it as `/32`, a network with nobody else in it, and the machine doesn't
  find its neighbours. Write `192.168.1.50/24`.
- **`method 'manual' requires at least an address or a route`**: give the address and the method in the same line.
- **`unknown connection`**: here belongs the name from the first column of `nmcli connection`, not the device. Quote
  names with spaces: `'Wired connection 1'`.
- **`Not authorized to control networking`**, `Insufficient privileges`: `sudo` is missing. On a desktop, where you
  sit in front of the machine, it often works without.
- **Changes with [`ip`](/commands/ip/)** work at once, but aren't saved. NetworkManager doesn't know about them.
