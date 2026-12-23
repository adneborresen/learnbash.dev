---
title: nslookup
description: "Asks DNS which address belongs to a name, with the same command on Linux, Windows and macOS."
category: Network
keywords: [dns lookup, find ip address of a domain, name server, mx record, txt record, reverse dns, "server can't find", NXDOMAIN, non-authoritative answer, "nslookup command not found", dns_probe_finished_nxdomain]
usage: nslookup [-type=TYPE] NAME [SERVER]
options:
  - flags: ["-type", "-query", "-q"]
    arg: TYPE
    text: "Ask for this type of record, such as MX, TXT or NS. The value follows after an equals sign: -type=MX."
  - flags: ["-debug"]
    text: Also show the question and further details of the answer, such as how many seconds it may be kept (ttl).
related: [commands/dig, commands/getent, commands/ping, errors/could-not-resolve-host, guides/networking-basics, howto/change-the-dns-server]
exercises: [names-and-addresses]
setup: |
  host_names shop.internal
---

This practice machine has no internet and no DNS server. Examples without a Run button come from an Ubuntu.

## Which address does a name have?

```sh
nslookup www.example.com
```

```
Server:		127.0.0.53
Address:	127.0.0.53#53

Non-authoritative answer:
Name:	www.example.com
Address: 203.0.113.10
Name:	www.example.com
Address: 2001:db8::10
```

- **The first two lines** say who answered, not what you asked for. `127.0.0.53`, on Ubuntu, is a helper on your
  own machine that passes the question on.
- **"Non-authoritative answer"** isn't an error. The answer comes from a server that remembered it, and not from
  the one that is responsible for this name. That's the normal case.
- **The rest** is the answer: here an IPv4 address and an IPv6 address. If a line with `canonical name =` comes
  first, the name is only another name for the one after it.

## Other questions

```sh
nslookup -type=MX example.com            # who takes the e-mail
nslookup -type=TXT example.com           # texts, such as rules for e-mail
nslookup -type=NS example.com            # the responsible name servers
nslookup 203.0.113.10                    # which name belongs to this address
nslookup www.example.com 1.1.1.1         # ask this server
```

The answer to the first one:

```
example.com	mail exchanger = 10 mail.example.com.
```

The last one is useful after a change. If `1.1.1.1` has the new address and your usual server still has the old
one, you only have to wait.

`nslookup` without a name opens a prompt of its own, where you can ask one question after the other. `exit`
closes it.

## No answer

| Message | Meaning |
|---|---|
| `** server can't find …: NXDOMAIN` | this name doesn't exist. Check the spelling |
| `*** Can't find …: No answer` | the name exists, but has no record of this type |
| `** server can't find …: SERVFAIL` | the server couldn't find out, often because of a mistake in the settings of the domain |
| `** server can't find …: REFUSED` | this server doesn't answer such questions, or not for you |
| `no servers could be reached` | nobody answered. Look at the network and at `/etc/resolv.conf` |

## It asks only DNS

Most programs look into the file `/etc/hosts` first. `nslookup` doesn't: it only asks a DNS server. On this
machine, there's none to ask, and `shop.internal` is in that file:

```run
nslookup shop.internal
```

```output
nslookup: write to '127.0.0.1': Connection refused
;; connection timed out; no servers could be reached
```

```run
getent ahostsv4 shop.internal | head -n 1
```

```output
127.0.0.1       STREAM shop.internal
```

If `nslookup` and the browser disagree, look for the name in `/etc/hosts`. [`getent`](/commands/getent/) shows what
programs see. A browser may also ask a DNS server of its own; the setting is called "Secure DNS" or "DNS over HTTPS".

Ubuntu is a special case: its helper `127.0.0.53` reads `/etc/hosts` itself, so there `nslookup` shows these names
too. To ask only DNS, name a server: `nslookup shop.example.com 1.1.1.1`.

## `dig` tells more

`nslookup` is good for a quick look, above all if you know it from Windows. For anything else, use
[`dig`](/commands/dig/):

| Instead of | Use |
|---|---|
| `nslookup www.example.com` | `dig +short www.example.com` |
| `nslookup -type=MX example.com` | `dig +short example.com MX` |
| `nslookup 203.0.113.10` | `dig +short -x 203.0.113.10` |
| `nslookup www.example.com 1.1.1.1` | `dig +short www.example.com @1.1.1.1` |

`dig +short` prints only the answer, so a script can use it. Without `+short`, you see how long the answer may
be kept, and `dig +trace` follows the question from server to server. Both come from the same package, so if you
have one, you usually have the other.

With a short name such as `web01`, the two differ. `nslookup` also tries it with the domain of your own network,
which is behind `search` in `/etc/resolv.conf`. `dig` does that only with `+search`.

## Usual mistakes

- **`nslookup https://www.example.com/`**: DNS knows only names. Leave out `https://` and the path.
- **Taking the first address for the answer.** `Address: 127.0.0.53#53` is the server you asked.
- **"command not found"**: the package is called `bind9-dnsutils` on Debian and Ubuntu, `bind-utils` on Fedora.
- **`Invalid option: type`**: there's a space in `-type MX`. Write `-type=MX`.
- **An answer from `nslookup` doesn't mean that the server works.** It only says where it should be. Go on with
  [`ping`](/commands/ping/) or `curl`.
- **In a script**, `nslookup` fails with exit status 1 when the name doesn't exist, but its text is made for people.
  Use `dig +short`, or `getent` if you want to know what programs see.
