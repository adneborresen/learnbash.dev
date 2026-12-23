---
title: dig
description: Asks DNS which address belongs to a name, and shows all other records of a domain.
category: Network
keywords: [dns lookup, resolve name, nslookup, mx record, find ip of domain, dns records, name server, txt record, dns]
usage: dig [@SERVER] NAME [TYPE] [+OPTION]...
options:
  - flags: ["+short"]
    text: Print only the answer itself.
  - flags: ["+noall"]
    text: Hide everything; combine it with +answer to choose what you see.
  - flags: ["+answer"]
    text: Show the answers with their type and how long they may be kept.
  - flags: ["+trace"]
    text: Follow the question from the top of DNS down to the server that knows the answer.
  - flags: ["-x"]
    arg: ADDRESS
    text: Look up the name that belongs to an address.
  - flags: ["-t"]
    arg: TYPE
    text: Ask for this type of record, such as MX or TXT.
related: [commands/nslookup, commands/getent, commands/ip, guides/website-is-down, errors/could-not-resolve-host, howto/change-the-dns-server]
exercises: [names-and-addresses]
setup: |
  host_names shop.internal
---

`dig` needs a DNS server to ask. This practice machine has neither `dig` nor the internet, so only the
example with `getent` can be run here.

## Which address does a name have?

```sh
dig +short www.example.com
```

```
203.0.113.10
```

No output means that there's no such name, or no address for it. Without `+short` you see everything:

```
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 40721
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 1

;; QUESTION SECTION:
;www.example.com.               IN      A

;; ANSWER SECTION:
www.example.com.        300     IN      A       203.0.113.10

;; Query time: 12 msec
;; SERVER: 192.168.1.1#53(192.168.1.1) (UDP)
```

- **status**: `NOERROR` is fine, `NXDOMAIN` means that the name doesn't exist, `SERVFAIL` that the server
  couldn't find out.
- **300** in the answer is the time in seconds that others may keep it. After a change, the old answer
  can live on that long.
- **SERVER** is who answered. `127.0.0.53`, on Ubuntu, is a helper on your own machine that passes the
  question on.

## Other records

Put the type after the name:

```sh
dig +short example.com MX
dig +short example.com TXT
dig +short example.com NS
```

| Type | Says |
|---|---|
| `A`, `AAAA` | the IPv4 and the IPv6 address |
| `CNAME` | this name is another name for … |
| `MX` | which servers take the e-mail |
| `TXT` | text, such as rules for e-mail and proofs of ownership |
| `NS` | which name servers are responsible for the domain |

`dig -x 203.0.113.10 +short` goes the other way, from the address to a name.

## Has my change arrived?

Ask a certain server with `@`. Compare the responsible one with a public one:

```sh
dig +short example.com NS
dig +short www.example.com @ns1.example.net
dig +short www.example.com @1.1.1.1
```

If the first name server has the new address and `1.1.1.1` still the old one, everything is right, and
you only have to wait. If the responsible server has the old one, the change wasn't saved there.

## What programs on this machine see

`dig` asks DNS only. Browsers, `curl` and `ssh` look into `/etc/hosts` first, so they can get another
answer. `getent` looks up a name the way they do:

```run
getent hosts shop.internal | cut -d ' ' -f 1
```

```output
127.0.0.1
```

When `dig` and the browser disagree, look for the name in `/etc/hosts`. On Ubuntu, that file rarely explains it: there, `dig` asks a
helper on the same machine (`127.0.0.53`), which reads the file too.

## Usual mistakes

- **`dig https://www.example.com/`**: DNS knows only names. Leave out `https://` and the path.
- **"command not found"**: the package is called `bind9-dnsutils` on Debian and Ubuntu, `bind-utils` on
  Fedora. `nslookup NAME` or `host NAME` answer simple questions as well.
- **Asking for `ANY`** to see all records. Many servers answer that with only a part, or not at all. Ask
  for each type.
- **The name works for you but not for others.** You may have it in `/etc/hosts`, or your company's DNS
  server knows more than the public one.
