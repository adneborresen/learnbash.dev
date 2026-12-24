---
id: wait-for-port
title: Wait until it's up
kind: script
level: Medium
topics: [network, loops]
check: state
edit: [wait-for-port.sh]
---

## Task

A server doesn't answer the moment you start it. Scripts that go on too early fail, and a fixed
`sleep 30` is too long on most days and too short on the bad one. Write `~/wait-for-port.sh`, so
that `./wait-for-port.sh PORT SECONDS` waits until something on this machine accepts connections on
that port:

- **As soon as the port answers**, the script prints `Port 8080 is up.` (with the real number) and
  ends with exit status 0. If the port answers right away, there is no waiting at all.
- While it doesn't, the script tries again about once a second.
- **When SECONDS have passed** without success, it says `Port 8080 is still down after 10 seconds.`
  on the error output and ends with exit status 1.
- Nothing else comes out, neither here nor there. In particular, no messages about the single
  attempts.
- If an argument is missing, there is a message on the error output, and exit status 2.

It has to work for every kind of server, not only for websites, and it must not take one port for
another: if only 18080 is open, 8080 is down.

To try it, start the shop's web server in the background. It takes about five seconds to come up on
port 8080, and `kill %1` stops it:

```sh
./start-shop.sh &
./wait-for-port.sh 8080 20
```

## Hint 1

First find a command that tries one connection and shows with its exit status whether it worked.
Test it at the prompt, with a port that is open and one that isn't. Then build a loop around it
which ends for one of two reasons: success, or no time left.

## Hint 2

`nc -z localhost 8080` only tests the connection. Bash can do it alone:
`(: < /dev/tcp/localhost/8080)` succeeds if the port is open. Send the error message of an attempt
to `/dev/null`. For the time, set `SECONDS=0` at the start: Bash counts it up by itself, once a
second. Then use `until …; do … sleep 1; done`.

## Explanation

```sh
SECONDS=0
until nc -z localhost "$port" 2> /dev/null; do
  if ((SECONDS >= limit)); then
    echo "Port $port is still down after $limit seconds." >&2
    exit 1
  fi
  sleep 1
done
echo "Port $port is up."
```

`until` runs its body as long as the command fails. The order matters: the script tries first and
sleeps afterwards. If the server is already there, nobody waits.

`SECONDS` is a variable that Bash counts up itself. That is more honest than counting the attempts,
because an attempt can take time too. If a firewall silently drops the packets, a single one may
last minutes. For such cases, limit each attempt as well: `nc -w 2 -z`, or `timeout 2` in front.

Which tool asks the question?

| Command | Good for |
|---|---|
| `nc -z HOST PORT` | any server, if `nc` is installed |
| `(: < /dev/tcp/HOST/PORT)` | any server, in nearly every Bash; it isn't a real file, only Bash knows the name |
| `curl -sf URL` | web servers only, but it can tell you whether the page is there, not just the port |
| `ss -ltn` | servers on this machine only; look for `:8080 ` with the colon and the space, or 18080 fits as well |

An open port means that something is listening, not that it is ready to work. A database may accept
connections and still be reading its files. If there is a better question, such as a status page,
ask that one, in the same loop.

And why a limit? Without one, a server that never comes up is a script that never ends, and nobody
gets a message.
