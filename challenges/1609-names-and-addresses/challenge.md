---
id: names-and-addresses
title: Names and addresses
module: servers
concept: "How a machine finds the address that belongs to a name"
introduces: [/etc/hosts]
reuses: [sudo, tee, nano, curl]
check: state
---

## Story

Machines find each other by address, such as `203.0.113.7`. People prefer names. Usually a server
somewhere in the network, called DNS, knows which address belongs to a name.

On Monday the shop gets a new stock system, under the name `stock.test`. It is running already, and
Chinedu would like to test it today. But its name will only be in the DNS on Monday. Until then,
`curl http://stock.test/` answers `Could not resolve host`: nobody here knows a machine of that name.

## Goal

Teach **this machine** the name `stock.test`. The address is in `~/new-system.txt`. In the end:

- `http://stock.test/` shows the page of the new stock system
- all other names that this machine knows still lead to the same addresses as before

You may use `sudo` here. Try `getent hosts till.test` first: this machine does know the address of the
till, although the DNS has never heard of it. Where did it get that from?

## Hint 1

Before a machine asks the network, it looks into a list of its own, a text file with one address per
line and the names that belong to it. It is a setting of the whole machine, so you know in which folder
it must be. And only the administrator may change it.

## Hint 2

The file is `/etc/hosts`. Every line begins with the address, then come one or more names, with spaces
or tabs in between. You can edit it with `sudo nano`, or add a line with `sudo tee -a`. After that,
`getent hosts NAME` shows what this machine thinks of a name.

## Hint 3

Run `sudo nano /etc/hosts`, and add a line at the end:

```
127.0.0.44 stock.test
```

Save it, and check with `getent hosts stock.test` and `curl http://stock.test/`.

## Explanation

When a program wants to reach `stock.test`, it asks the system for the address. The system looks in two
places, one after the other:

1. **`/etc/hosts`**, a list on this machine, for this machine alone
2. **DNS**, a server in the network that everybody asks

If the name is in the file, the network isn't asked at all. That makes the file handy for three things:
names in a small network without a DNS of its own, a new server that you want to test before its name is
public, and a name that you want to lead somewhere else for a while.

```
127.0.0.41   till.test till
```

The address comes first, then all names for it. If a name is in the file twice, programs begin with the
first line.
What follows a `#` is a comment.

| Command | Asks |
|---|---|
| `getent hosts stock.test` | in the same order as programs do: first the file, then the DNS |
| `dig stock.test` | only the DNS (it isn't installed everywhere) |

For "why does this machine go to the wrong server?", `getent` is the better question, because it gives
the answer that your programs get. `dig` would show the right address and leave you puzzled.

**Three usual mistakes:**

- `sudo echo "127.0.0.44 stock.test" >> /etc/hosts` fails with `Permission denied`. `sudo` only applies
  to `echo`, and your own shell opens the file. With `| sudo tee -a /etc/hosts`, the program that writes
  has the permission.
- `sudo tee /etc/hosts` without `-a` replaces the file. Then all other names are gone, even `localhost`.
  Make a copy first: `sudo cp /etc/hosts /etc/hosts.bak`.
- The line stays. On the day the address changes in the DNS, everybody else gets the new one, and this
  machine alone keeps the old one. Write a comment with a date next to such a line, and remove it when
  it has done its work.

Your own computer has this file as well. On Windows it is `C:\Windows\System32\drivers\etc\hosts`.
