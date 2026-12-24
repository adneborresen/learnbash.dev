---
id: wrong-host
title: The wrong server answers
kind: fix
level: Medium
topics: [network]
check: state
---

## Task

The new shop has been online since 1 December, at `http://shop.test/`. A colleague writes:

> On my phone I see the new shop. But when I open `http://shop.test/` on this machine, I get the old
> one, with last year's prices! I've checked the new server three times, it's fine.

`~/servers.txt` lists the servers. (On this machine they are all played by the machine itself, but
each has its own address.) Repair it. In the end:

- `http://shop.test/` shows the new shop on this machine too,
- all other names, such as `web01` and `db01`, lead to the same address as before,
- the pages on the servers are unchanged.

You may use `sudo` on this machine.

## Hint 1

A name has to be turned into an address before anything can be sent. `curl -v http://shop.test/`
shows which address that was. Is it the one from `~/servers.txt`? Then find out where this machine
gets it from. It doesn't have to ask the network.

## Hint 2

`/etc/hosts` is read first. `grep shop.test /etc/hosts` shows two lines, and the first one wins.
Take the name out of that line with `sudo nano /etc/hosts`, but look at what else is in the line:
it's still needed.

## Explanation

Follow the request. Is it the wrong page, or the wrong server?

```sh
curl -v http://shop.test/ 2>&1 | grep Connected    # Connected to shop.test (127.0.0.11) port 80
cat ~/servers.txt                                  # the new shop is 127.0.0.12
```

So the new server is never asked. Something tells this machine a wrong address:

```sh
grep shop.test /etc/hosts
```

```
127.0.0.11	web01 shop.test	# for the test in October
127.0.0.12	shop.test
```

**`/etc/hosts`** is a list of names and addresses for this machine alone, and it is asked before the
network's name servers (DNS). Somebody used it for a test and forgot the line. When a name is
there twice, the first line counts, so the correct entry further down never had a chance. The phone
doesn't have this file, and that's why it showed the right shop.

```sh
sudo nano /etc/hosts             # remove shop.test from the first line, keep web01
getent hosts shop.test           # 127.0.0.12
```

**`getent hosts NAME`** answers the way programs on this machine do: first the file, then the
network. `dig` and `nslookup` only ask the network, so they'd have shown the right address and
left you puzzled.

Usual mistakes:

- **Deleting the whole line.** `web01` is on it too, and would lose its address.
- **Adding a line at the end.** The first match still wins.
- **Changing the address of the line** sends `web01` to the new server as well.
- **`sudo echo … >> /etc/hosts`** says `Permission denied`: `sudo` only applies to `echo`, and the `>>` is
  done by your own shell. `echo … | sudo tee -a /etc/hosts` works.

If a repaired name still leads to the old place in a browser, restart the browser: it remembers
addresses for a while.
