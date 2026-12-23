---
title: "Connection closed by remote host"
description: The server took the connection and hung up before the login. It blocks you, is overloaded or half broken, or something else answers on that port.
category: Running commands
keywords: ["kex_exchange_identification: read: Connection reset by peer", "ssh_exchange_identification: read", "Connection closed by remote port 22", "Connection closed by UNKNOWN port 65535", "stdio forwarding failed", "ssh connection reset by peer", "Could not read from remote repository", "Not allowed at this time", "Exceeded MaxStartups", "sshd: no hostkeys available", "ssh connection closed immediately", "closed by remote host"]
related: [errors/connection-refused, errors/connection-timed-out, errors/too-many-authentication-failures, errors/broken-pipe, commands/ssh]
exercises: [is-anybody-listening]
setup: |
  host_names web01
  start_ssh_server
  mkdir -p /srv/shop
  printf 'shop is open\n' > /srv/shop/index.html
  start_web_server /srv/shop 8080
---

## What it means

```
kex_exchange_identification: Connection closed by remote host
Connection closed by 192.0.2.10 port 22
```

The address leads somewhere, and something listens on this port. But it hung up during the greeting, before anybody
asked for a key or a password. So your key isn't the problem. Newer versions of `ssh` show only the second line, and
the first one with `-v`.

`kex_exchange_identification: read: Connection reset by peer` means the same. Which of the two you see is mostly a
matter of timing.

| What you see | When |
|---|---|
| `Connection refused` | [Nothing listens](/errors/connection-refused/) on this port |
| `Connection timed out` | [Nobody answers](/errors/connection-timed-out/) |
| `kex_exchange_identification: …` | It answers and hangs up before the login. **This page** |
| `Too many authentication failures` | [After several keys](/errors/too-many-authentication-failures/) that didn't fit |
| `Connection to web01 closed by remote host.` | You were logged in, and the server ended it: a restart, or somebody ended your session |
| `client_loop: send disconnect: Broken pipe` | You were logged in, and [the line was lost](/errors/broken-pipe/) |

## Is it an SSH server at all?

On this machine, a web server listens on port 8080. `ssh` is told to go there:

```run
ssh -p 8080 web01
```

```output
Connection closed by 127.0.0.1 port 8080
```

`-v` shows what the other side said:

```run
ssh -v -p 8080 web01 2>&1 | grep -a kex_exchange | head -n 1
```

```output
debug1: kex_exchange_identification: banner line 0: HTTP/1.1 400 Bad Request
```

`HTTP` is the language of web servers. So the port is wrong, or there's a proxy in between that only lets web pages
through, as in some company networks.

An SSH server speaks first, and says so. Bash can listen to that by itself:

```run
timeout 3 head -n 1 < /dev/tcp/web01/22
timeout 3 head -n 1 < /dev/tcp/web01/8080 || echo "no greeting"
```

```output
SSH-2.0-…
no greeting
```

If you see `SSH-2.0-…`, the server is all right, and accepts you at the moment. If the connection ends without a word,
go on here.

## It blocks your address

Did you, or a script, just try a wrong password a few times? OpenSSH from version 9.8 on doesn't talk to an address
for a while after several failed logins. `ssh -v` shows its reason:

```
debug1: kex_exchange_identification: banner line 0: Not allowed at this time
```

Wait. It starts with seconds and can go up to ten minutes, and every further failed login makes it longer.

On Debian and Ubuntu, your address can also be in the file `/etc/hosts.deny`, perhaps written there by a program that
guards the logins. The log of the server then says `refused connect from …`. (`fail2ban` usually blocks in the firewall instead. Then it's `Connection refused`, or no answer.)

To find out whether it's about your address, try it from another network, such as that of your phone. If it works
there, you're blocked.

## Too many at the same time

A server keeps only a limited number of connections that aren't logged in yet: from 10 on, it drops some of the new
ones, and from 100 on, all. A script that starts twenty connections at once is enough, or strangers who try passwords
without a pause. Typical for this: it works sometimes, and sometimes not. With `ssh -v`, you may see the reason:

```
debug1: kex_exchange_identification: banner line 0: Exceeded MaxStartups
```

(Newer versions say `Not allowed at this time` here as well.) Start fewer at once in your script, for example with
[`xargs -P 4`](/commands/xargs/). Or let them share one connection, with these lines in your `~/.ssh/config`:

```
Host web01
    ControlMaster auto
    ControlPath ~/.ssh/%r@%h-%p
    ControlPersist 5m
```

If you need more, raise the limit in `/etc/ssh/sshd_config` on the server, for instance to `MaxStartups 30:30:100`.

## Something is wrong on the server

If it's always closed, from everywhere, you need another way in: the web console of your provider, or a screen and a
keyboard. Then ask the service:

```sh
sudo journalctl -u ssh -n 50        # on Fedora and Red Hat: -u sshd
sudo sshd -t
```

`sshd -t` checks the settings and the keys, and prints nothing if all is well.

| In the log | What to do |
|---|---|
| `drop connection … penalty: failed authentication` | Wait, or restart the service: that forgets the blocks |
| `drop connection … past MaxStartups`, or only `Maxstartups` | [Too many at the same time](#too-many-at-the-same-time) |
| `no hostkeys available -- exiting` | The keys of the server are missing. `sudo ssh-keygen -A` creates them |
| `Permissions 0644 for '/etc/ssh/ssh_host_…_key' are too open` | `sudo chmod 600 /etc/ssh/ssh_host_*_key` |
| `Missing privilege separation directory: /run/sshd` | `sudo mkdir -p /run/sshd`. Usual in containers, and from `sshd -t` while the service is stopped |
| `Start request repeated too quickly` | It failed several times in a row. Repair the cause, wait ten seconds, and start it again |
| `fork: Cannot allocate memory`, `No space left on device` | [Memory](/howto/what-uses-the-memory/) or [disk](/guides/disk-full/) is full |

After new keys were created, everybody's computer warns that [the key has
changed](/errors/host-key-verification-failed/). This time, you know why.

## "Connection closed by UNKNOWN port 65535"

```
channel 0: open failed: connect failed: Connection refused
stdio forwarding failed
Connection closed by UNKNOWN port 65535
```

Here `ssh` doesn't go to the server directly, but through another one or through a program: with `-J`, or with a line
`ProxyJump` or `ProxyCommand` in `~/.ssh/config`. That way is broken, so there's no address to show. The reason is in
the lines above. In this example, the server in between is fine, but `web01` refused the connection from there.

## With Git

```
kex_exchange_identification: Connection closed by remote host
Connection closed by 192.0.2.10 port 22
fatal: Could not read from remote repository.

Please make sure you have the correct access rights
and the repository exists.
```

The last lines point in the wrong direction: this isn't about rights. With GitHub, it's rarely the server, and mostly
your network. Try it from another one, or use [port 443](/errors/connection-timed-out/), which is open nearly
everywhere.

## Usual mistakes

- **Making a new key.** The server hung up before it saw any key.
- **Trying again in a loop.** `until ssh web01; do :; done` is just what these blocks are made against. Put a `sleep 30`
  in it.
- **Changing `sshd_config` and closing the window.** Keep the old session open, run `sudo sshd -t`, restart the
  service, and log in from a second window. Only then close the first.
