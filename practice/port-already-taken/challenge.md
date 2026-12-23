---
id: port-already-taken
title: Port already taken
kind: fix
level: Medium
topics: [processes, network]
check: state
---

## Task

`~/bin/shop` starts and stops the shop's website: `shop start`, `stop`, `restart` or `status`. A
colleague writes:

> I've prepared December's pages, but `http://localhost:8080/` still shows November's prices.
> `~/bin/shop start` doesn't work, and `~/bin/shop stop` says it isn't even running. How can a site
> that isn't running show the wrong prices?

Repair it. In the end:

- `http://localhost:8080/` shows December's prices,
- `~/bin/shop status` says that the shop is running,
- the warehouse's page, `http://localhost:8081/`, still answers. They're packing parcels with it.

`~/bin/shop` itself is fine and needs no change.

## Hint 1

Read what `~/bin/shop start` says. Only one process can listen on a port, so another one must have
it. The shop command only knows the process it started itself. Ask the system instead: which
process listens on port 8080?

## Hint 2

`ss -ltnp` lists the listening ports with the process behind each, and so does `lsof -i :8080`.
`pgrep -a httpd` shows how each was started. Stop that one process with `kill` and its number, then
start the shop.

## Explanation

```sh
~/bin/shop start         # httpd: bind: Address in use
ss -ltnp                 # 127.0.0.1:8080 … users:(("httpd",pid=447,fd=3))
pgrep -a httpd           # 447 httpd -p 127.0.0.1:8080 -h /home/learner/shop/november
```

**"Address in use"**, or "Address already in use" on most systems, means that some process listens on
that port already. Here it is an old copy of the web server, which somebody started by hand in
November and forgot. It answers visitors with November's pages. `shop stop` can't stop it, because that command looks up the process number it
noted when it started the shop, and it never started this one.

```sh
kill 447                 # the number from ss or lsof
~/bin/shop start
```

`pkill -f shop/november` finds the process by its command line instead. `-f` compares the whole line,
not only the program's name. Try such a pattern with `pgrep -af` first, to see what it would hit.

Usual mistakes:

- **`pkill httpd`** stops every process with that name, the warehouse's too.
- **Another port for the shop.** It starts, but visitors still arrive at the old one.
- **Starting the new server by hand.** It works today, and leaves the next person with the same
  puzzle: a server that the shop command doesn't know about.

When `ss -ltnp` lists a port without a process behind it, the process belongs to another user. Only
`sudo ss -ltnp` shows those.
