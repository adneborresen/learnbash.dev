---
title: netstat
description: The old command for open ports and connections, missing on most Linux systems today, where ss takes the same letters.
category: Network
keywords: [open ports, listening ports, "netstat command not found", netstat replacement, which program uses port, routing table, tulpn, time_wait, close_wait]
usage: netstat [OPTION]...
options:
  - flags: ["-t"]
    text: Show TCP, which is used by web servers, SSH and databases.
  - flags: ["-u"]
    text: Show UDP, which is used by DNS and some video and game traffic.
  - flags: ["-l"]
    text: Show only ports that wait for connections.
  - flags: ["-p"]
    text: Show the program behind each port; for other users' programs, this needs sudo.
  - flags: ["-n"]
    text: Show numbers instead of names for ports and machines, which is also much faster.
  - flags: ["-a"]
    text: Show listening ports and open connections.
  - flags: ["-r"]
    text: Show the routes, which say where the traffic goes.
  - flags: ["-x"]
    text: Show UNIX sockets, through which programs on the same machine talk to each other.
  - flags: ["-e"]
    text: Show more columns, such as the user. The version of BusyBox does this only for routes (-r).
  - flags: ["-W"]
    text: Don't cut off long addresses.
related: [commands/ss, commands/ip, commands/lsof, commands/ifconfig, howto/what-uses-this-port]
exercises: [is-anybody-listening]
setup: |
  allow_sudo
  mkdir -p /srv/www
  echo 'Welcome to the shop' > /srv/www/index.html
  start_web_server /srv/www 8080
---

## Command not found? Use `ss`

Most Linux systems don't install `netstat` any more. [`ss`](/commands/ss/) replaced it, is there already, and
understands the letters people know by heart:

| Old | New |
|---|---|
| `sudo netstat -tulpn` | `sudo ss -tulpn` |
| `netstat -tan` | `ss -tan` |
| `netstat -rn` | `ip route` |
| `netstat -i` | `ip -s link` |
| `netstat -s` | `nstat -a`, or `ss -s` for a short summary |

If a script needs the old one, it's in the package `net-tools` on Debian, Ubuntu and Fedora.

## Which program uses which port?

```run
sudo netstat -tulpn
```

```output
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name
tcp        0      0 127.0.0.1:8080          0.0.0.0:*               LISTEN      …/busybox-extras
```

**t**cp, **u**dp, **l**istening, **p**rogram, **n**umbers. The port is the number after the last colon of "Local
Address", here 8080. The last column has the process ID and the name of the program.

`ss` with the same letters:

```run
sudo ss -tulpn
```

```output
Netid   State    Recv-Q   Send-Q     Local Address:Port     Peer Address:Port   Process
tcp     LISTEN   0        0              127.0.0.1:8080          0.0.0.0:*       users:(("busybox-extras",pid=…,fd=3))
```

What the address in front of the port means, `127.0.0.1` or `0.0.0.0`, is on the
[page about `ss`](/commands/ss/#who-can-reach-it).

## What the states mean

Without `-l`, you see the connections that are open now. The sixth column says how far each one is:

| `netstat` | `ss` | Meaning |
|---|---|---|
| `LISTEN` | `LISTEN` | a program waits for connections |
| `ESTABLISHED` | `ESTAB` | both sides are connected |
| `SYN_SENT` | `SYN-SENT` | this machine is calling, and nobody has answered yet |
| `TIME_WAIT` | `TIME-WAIT` | it's over, and the system waits a minute in case something still arrives. Many of these are normal on a web server |
| `CLOSE_WAIT` | `CLOSE-WAIT` | the other side has ended it, and the program here hasn't. If they become more and more, the program has a bug |

This counts them. `curl` has just looked at the website here, so there's one connection that is already over:

```run
curl -s http://localhost:8080 > /dev/null
netstat -tan | awk 'NR > 2 { print $6 }' | sort | uniq -c
```

```output
      1 LISTEN
      1 TIME_WAIT
```

## A script that uses `netstat`

Replacing the name isn't enough when the script picks columns, because `ss` puts the state first. The port of
every listener, the old and the new way:

```run
netstat -tln | awk 'NR > 2 { print $4 }' | sed 's/.*://'
ss -Htln | awk '{ print $4 }' | sed 's/.*://'
```

```output
8080
8080
```

With `-t` alone the address is the fourth column in both. With `-tu`, `ss` has one more column at the beginning.

## Usual mistakes

- **`-` in the last column**, and a line that asks "are you root?" or says that you would have to be: the program
  belongs to another user. Use `sudo`.
- **It hangs, or takes very long.** Without `-n` it looks up the name of every address. Add `-n`.
- **The port isn't there.** Then nothing listens on it: the service didn't start, or uses another port.
- **`netstat -tulpn` on a Mac** fails, because `-p` means something else there. Use
  `lsof -nP -iTCP -sTCP:LISTEN`. `netstat -an` and `netstat -rn` work.
