---
title: How do I stop password guessing on SSH?
description: "Switch passwords off so that only keys get in, make sure the setting really counts, block addresses that keep trying with fail2ban, and see who they are."
category: Network
keywords: [ssh brute force, fail2ban, fail2ban ubuntu, secure ssh, disable password authentication, PasswordAuthentication no, "Failed password for root", fail2ban unban ip, jail.local, change ssh port, "50-cloud-init.conf", ssh attack]
related: [guides/ssh-keys, guides/first-hour-on-a-server, commands/last, commands/ufw, commands/iptables, errors/permission-denied-publickey, commands/journalctl, howto/was-my-server-hacked]
exercises: [your-own-key, log-in-with-a-key]
---

Allow only [keys](/guides/ssh-keys/). A key can't be guessed, and then it doesn't matter how often somebody tries. First make sure that
**you** can log in with a key, and keep that connection open until the end. Then, on the server:

```sh
printf '%s\n' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' |
  sudo tee /etc/ssh/sshd_config.d/10-keys-only.conf
sudo sshd -t && sudo systemctl reload ssh        # Fedora, Red Hat: sshd
sudo sshd -T | grep '^passwordauthentication'
```

The two settings are the two ways in which SSH asks for a password. The last line shows what counts now. It must say:

```
passwordauthentication no
```

Now log in from a **second** terminal, before you close the first. If that doesn't work, delete the file in the first one and reload.
Whoever tries with a password from now on gets `Permission denied (publickey)`.

This practice machine has no systemd. The output comes from an Ubuntu 24.04 server. We tried the same on 26.04.

## It still says "yes"

Then another file says so. On rented servers it's often `50-cloud-init.conf`, which the provider's setup has written:

```sh
sudo grep -ri '^passwordauthentication' /etc/ssh/sshd_config /etc/ssh/sshd_config.d
```

```
/etc/ssh/sshd_config.d/50-cloud-init.conf:PasswordAuthentication yes
/etc/ssh/sshd_config.d/99-keys-only.conf:PasswordAuthentication no
```

For SSH, the **first** line counts, not the last as in most other programs. The files are read in the order of their names, so
`99-keys-only.conf` comes too late. With `10-` in front, it wins.

## Who is trying?

```sh
sudo journalctl -u ssh --since today -o cat | grep -E 'Failed password|Invalid user'
```

```
Failed password for root from 198.51.100.23 port 48364 ssh2
Invalid user admin from 198.51.100.23 port 49842
Failed password for invalid user admin from 198.51.100.23 port 49842 ssh2
```

A public server gets these all day, from programs that try every address on the internet. Once passwords are off, a try as root only says
`Connection closed by authenticating user root 198.51.100.23 …`. On Fedora and Red Hat, write `-u sshd`.

What you should look at is who got **in**: `Accepted` in the same log, or [`last`](/commands/last/). `sudo lastb` lists the failed logins.
Debian 13 and Ubuntu 26.04 no longer have these two commands.

## Block those who keep trying: fail2ban

With keys only, this isn't necessary. It keeps the log shorter, and it helps if some people still need passwords. `fail2ban` reads the log,
and tells the firewall to refuse an address after too many failures:

```sh
sudo apt install fail2ban
sudo fail2ban-client status sshd
```

```
Status for the jail: sshd
|- Filter
|  |- Currently failed:	0
|  |- Total failed:	5
|  `- Journal matches:	_SYSTEMD_UNIT=sshd.service + _COMM=sshd
`- Actions
   |- Currently banned:	1
   |- Total banned:	1
   `- Banned IP list:	198.51.100.23
```

On Ubuntu, it watches SSH as soon as it's installed: 5 failures within 10 minutes, and the address is refused for 10 minutes. A wrong
password for a name that doesn't exist counts twice. To change the numbers, write your own file `/etc/fail2ban/jail.local`. Leave
`jail.conf` as it is, because an update replaces it.

```
[DEFAULT]
# never lock these out: this machine, and the office
ignoreip = 127.0.0.1/8 ::1 192.0.2.50

[sshd]
enabled = true
maxretry = 3
findtime = 10m
bantime = 1h
```

Here, 3 failures (`maxretry`) within 10 minutes (`findtime`) are enough, and the address is refused for an hour (`bantime`). Check the file
and load it. A warning about `allowipv6` does no harm, as long as the last line begins with `OK`:

```sh
sudo fail2ban-client -t && sudo systemctl reload fail2ban
sudo fail2ban-client get sshd bantime       # in seconds: 3600
```

**You can lock yourself out with it**, by typing a password wrongly three times. A ban also stops the connections that this address has
open already. That's what `ignoreip` is for, if you have a fixed address. To let somebody in again, from another address or from the
console in your provider's control panel:

```sh
sudo fail2ban-client set sshd unbanip 198.51.100.23
```

It prints `1` if the address was banned, and `0` if not.

## Another port?

It only makes the log quieter. Most programs try port 22, but a scan of all ports finds the new one within minutes. So do it after the
keys, or not at all. If you do it:

- Allow the new port in the [firewall](/commands/ufw/) first, and keep the old connection open.
- On Ubuntu 24.04 and 26.04, `reload` isn't enough after `Port 2222`: `sudo systemctl daemon-reload`, then
  `sudo systemctl restart ssh.socket`.
- On Fedora and Red Hat, [SELinux](/guides/selinux/#a-program-on-an-unusual-port) must allow the port first:
  `sudo semanage port -a -t ssh_port_t -p tcp 2222`.
- Tell `fail2ban` too: `port = 2222` under `[sshd]`, then `sudo systemctl restart fail2ban`. With `reload`, it goes on blocking port 22, and
  a banned address still gets in at 2222.

Better, if it fits: let only your own network reach SSH. Add `sudo ufw allow from 192.0.2.0/24 to any port 22 proto tcp`, log in from there
a second time, and only then [delete the rule for everybody](/commands/ufw/#remove-a-rule). If your address at home changes, you're locked
out. A [VPN](/guides/wireguard/) doesn't have this problem.

## Usual mistakes

- **Passwords off before the key works.** You're outside. Use the console in your provider's control panel, delete the file, reload. The
  console asks for your password. If you have none, or don't know it, see [Forgotten password](/howto/forgotten-password/#a-rented-server).
- **`Bad configuration option: PasswordAuthentification`** from `sshd -t`: a typing mistake. That's why the check comes before the reload.
- **`Connection refused` after some wrong passwords.** That's the ban. The server isn't broken. Newer SSH servers, as in Ubuntu 26.04, also
  refuse an address for a short time by themselves. Then it's
  [`kex_exchange_identification: read: Connection reset by peer`](/errors/connection-closed-by-remote-host/#it-blocks-your-address).
- **`Permission denied to socket … (you must be root)`** from `fail2ban-client`: `sudo` is missing.
- **`Source contains parsing errors`** from `fail2ban-client -t`: the number under it is the line. Usually an `=` is missing.
