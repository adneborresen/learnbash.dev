---
title: "Connection timed out"
description: No answer came at all. The address is wrong, the machine is off, or a firewall drops the connection without a word.
category: Running commands
keywords: ["ssh: connect to host port 22: Connection timed out", "Operation timed out", "curl: (28)", "Failed to connect: Timeout was reached", ETIMEDOUT, "Resolving timed out", "ssh hangs", "connection hangs", "server not responding"]
related: [errors/connection-refused, errors/could-not-resolve-host, commands/nc, guides/website-is-down, guides/networking-basics, howto/use-a-proxy]
exercises: [did-it-answer, wait-for-port]
setup: |
  host_names web01
  printf '192.0.2.10 web02\n' >> /etc/hosts
  ip route add 192.0.2.0/24 dev lo
  mkdir -p /srv/shop/cgi-bin
  printf 'shop is open\n' > /srv/shop/index.html
  printf '#!/bin/sh\nsleep 8\nprintf "Content-Type: text/plain\\n\\n12 orders\\n"\n' > /srv/shop/cgi-bin/report
  chmod +x /srv/shop/cgi-bin/report
  start_web_server /srv/shop 8080
---

## What it means

Your computer asked for a connection, asked again a few times, and heard nothing. Linux goes on for about two
minutes. The option in this example shortens that to two seconds:

```run
ssh -o ConnectTimeout=2 web02
```

```output
ssh: connect to host web02 port 22: Operation timed out
```

This machine and a Mac say `Operation timed out`, most Linux systems `Connection timed out`. `curl` has words of
its own:

```run
curl --connect-timeout 2 http://web02/
```

```output
curl: (28) Connection timed out after … milliseconds
```

Without that option, it's `curl: (28) Failed to connect to web02 port 80 after … ms`.

No answer is different from "no". Compare what happens:

| What you see | What it means |
|---|---|
| Waiting, then `timed out` | Nobody answers: wrong address, machine off, or a firewall drops the request |
| `Connection refused`, at once | The machine answers, but [no program listens on this port](/errors/connection-refused/) |
| `No route to host` | [The machine is off, a router can't reach it, or a firewall says no openly](/errors/no-route-to-host/) |
| `Could not resolve host` | [The name isn't known](/errors/could-not-resolve-host/), so nobody was even asked |

So don't look at the settings of the web server first. The request never reached it.

## Is it the right address?

See which address the name leads to:

```run
getent hosts web02
```

```output
192.0.2.10        web02…
```

Compare it with what your provider shows. Many servers in a cloud get a new address each time they're stopped
and started again.

Addresses that begin with `10.`, `192.168.` or `172.16.` to `172.31.` are private. They work only inside the same
network, so from home you need the [VPN](/guides/wireguard/) of the company, or a server in between: `ssh -J gate web02`.

## Is it the whole machine, or one port?

Try several ports. Bash can connect by itself: `/dev/tcp/web01/22` stands for port 22 of `web01`. `timeout` ends the
attempt after two seconds, with status 124. Here `web01` is a machine that is on, `web02` one that isn't:

```run
for target in web01/8080 web01/22 web02/8080 web02/22; do
  timeout 2 bash -c ": < /dev/tcp/$target" 2> /dev/null
  case $? in
    0) echo "$target: open" ;;
    124) echo "$target: no answer" ;;
    *) echo "$target: refused" ;;
  esac
done
```

```output
web01/8080: open
web01/22: refused
web02/8080: no answer
web02/22: no answer
```

For a single port, `nc -v -z -w 2 web02 443` is shorter, if `nc` is installed.

- **One port is open, or refuses:** the machine is on. If another one doesn't answer, a firewall blocks that one.
- **None does:** the machine is off, or the address is wrong, or your way out is blocked. Try another server
  that surely works, and look at the machine in your provider's web console.

`ping web02` is only half a test. An answer proves that the machine is on; no answer proves nothing, because
many firewalls drop these requests.

## Open the firewall

There can be two of them, and both have to let the port through. One is on the server itself. On Ubuntu:

```sh
sudo ufw status
sudo ufw allow 443/tcp
```

The other belongs to the provider and is set in its web console, often under the name "security group" or
"network". Allow only what the public needs, such as 80 and 443. Give SSH or a database to certain addresses
only. If SSH worked yesterday, your own address may have changed since the rule was written. If it worked until you
typed a wrong password a few times, a program that guards the logins may have blocked you for some minutes. (With
[`fail2ban`](/howto/stop-password-guessing-on-ssh/) on Ubuntu, you see `Connection refused` instead.)

Networks of companies, hotels and trains also block ports on the way out, mostly 22. GitHub therefore
accepts SSH on port 443 as well: `ssh -T -p 443 git@ssh.github.com`.

## Connected, but no answer

Here the connection worked, and the program behind it took too long:

```run
curl -m 2 -sS http://web01:8080/cgi-bin/report
```

```output
curl: (28) Operation timed out after … milliseconds with 0 bytes received
```

"0 bytes received" makes the difference. This isn't about the network: the program is overloaded, or waits for
something itself, such as a database. Look [at the server](/guides/server-is-slow/) and at its log.

## In scripts

Without a limit, a script hangs for minutes at every address that doesn't answer. Set one for the connection and one
for everything together:

```run
if ! curl -sS --connect-timeout 2 --max-time 10 -o page.html http://web02/; then
  echo "web02 doesn't answer, using the copy from yesterday" >&2
fi
```

```output
curl: (28) Connection timed out after … milliseconds
web02 doesn't answer, using the copy from yesterday
```

`curl` ends with status 28 after a timeout, `ssh` with 255. `--retry 3` makes `curl` try again after a timeout.

## Usual mistakes

- **Restarting the web server** because of a timeout. If it were only stopped, you'd see `Connection refused`.
- **An SSH session that freezes** after some minutes without typing is dropped by a router in between. Put
  `ServerAliveInterval 60` into `~/.ssh/config`, and `ssh` sends a sign of life every minute.
