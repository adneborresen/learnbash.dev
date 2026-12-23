---
id: is-anybody-listening
title: "Is anybody listening?"
module: servers
concept: "Ports, and which program is listening on which one"
introduces: [ss]
reuses: [ps, grep, lsof]
check: answer
answer_label: "Port"
expected_answer: "8140"
---

## Story

The new screen in the warehouse is going to show how much of everything is left. The numbers come from
`stock-api`, a program on this server. To ask it, the screen needs a **port**. One machine can offer
many services, and each waits at a number of its own, from 1 to 65535, like the flats in a large
building.

The notice next to the screen, `~/notice.txt`, says 8014. Bjarke has tried that. Now the screen shows
the photos of the summer party.

## Goal

Find the port on which `stock-api` is **listening**, which means waiting for others to connect. Enter
the number.

The program talks to the database too. For that it uses another port, from which it calls out. Nobody
can call it there, so that isn't the one you want.

## Hint 1

You could look for the number in the settings, if you knew where they are. But the system itself always
knows which program is waiting at which port at this moment. There is a command that asks it. Its name
is short: `ss`, for "socket statistics".

## Hint 2

`ss` alone shows connections that exist right now. Four letters make it answer your question: `-l` for
listening, `-t` for TCP, the kind of connection that nearly all services use, `-n` for numbers instead
of names, and `-p` for the program behind each port.

## Hint 3

Run `ss -ltnp` and look for `stock-api` in the last column. The port is in the same line, under
`Local Address:Port`, after the last colon.

## Explanation

**`ss -ltnp`** lists every program that waits for connections:

```
State   Recv-Q  Send-Q   Local Address:Port    Peer Address:Port  Process
LISTEN  0       0            127.0.0.1:5432         0.0.0.0:*
LISTEN  0       0            127.0.0.1:8140         0.0.0.0:*      users:(("stock-api",pid=462,fd=4))
```

| Letter | Means | Without it |
|---|---|---|
| `-l` | listening | you see the connections that are open now |
| `-t` | TCP | others are listed too, such as UDP |
| `-n` | numbers | `8140` would be shown as `puppet`, the service that once reserved it |
| `-p` | program | no last column |

In the line of the database, the last column is empty. It belongs to another user, and only root may see
whose programs are whose: `sudo ss -ltnp` shows all of them.

**The address before the port** says who can reach it. `127.0.0.1` is the machine itself, so nobody
outside can connect to that. `0.0.0.0`, `*` or `[::]` means everyone who can reach the machine. When a
service works on the server and not from anywhere else, look here first. When a database shows
`0.0.0.0`, look twice: it should rarely be open to the world.

**Two ends.** Every connection has a port on both sides. The one that calls gets any free number from
the system for the length of the call. With `ss -tnp` you can see such a pair:

```
ESTAB  0  0  127.0.0.1:34860  127.0.0.1:5432  users:(("stock-api",pid=462,fd=3))
```

Here `stock-api` is the caller: 5432 is the port of the database, and 34860 will be another number next
time.

You will need `ss` for two questions above all. "Is it running at all?" If the port isn't in the list,
nobody is listening, and visitors get `Connection refused`. And "who has taken my port?" Only one
program can listen on the same address and port, and the next one fails with `Address already in use`.

Many instructions use the older `netstat -tlnp`, which prints nearly the same. macOS has no `ss`; there,
`lsof -nP -iTCP -sTCP:LISTEN` does it, and that works on Linux as well.
