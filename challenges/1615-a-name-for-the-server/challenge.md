---
id: a-name-for-the-server
title: A name for the server
module: servers
concept: "Saving how to reach a server, under a short name"
introduces: [".ssh/config"]
reuses: [ssh, scp, nano, alias]
check: state
---

## Story

The shop's storage server is a little special. It listens on another port than usual, it has a user of
its own, and it wants a key that is used for nothing else. So this is what you type when you want to
have a look at the backups:

```sh
ssh -p 2222 -i ~/.ssh/storage_key backup@storage.shop.test
```

Milica knows it by heart. Nobody else does, and it hangs on a note on every screen, once with `-P`
instead of `-p`.

## Goal

Make `ssh nas` do the same as the long command above, without any options. "nas" is what everybody calls
the machine anyway.

- It has to work for `scp` and `rsync` too: `scp nas:newest.txt .` fetches a file from there.
- `ssh web01` goes on working as before. It has a short name of that kind already.

You don't need `sudo` for this, and you don't have to change anything on the server. Look into the
folder `~/.ssh` first.

## Hint 1

An alias in `~/.bashrc` would help `ssh`, but `scp` and `rsync` would know nothing about it. All three
read a file with settings, though. One server is described in it already. What does its part of the file
look like?

## Hint 2

The file is `~/.ssh/config`. A line with `Host` and a name begins a new part, and the lines below it say
how to get there: `HostName` is the real name of the machine, `User` the user, `Port` the port, and
`IdentityFile` the private key. Everything up to the next `Host` belongs to that name.

## Hint 3

Open `nano ~/.ssh/config` and add this at the end:

```
Host nas
    HostName storage.shop.test
    User backup
    Port 2222
    IdentityFile ~/.ssh/storage_key
```

Then try `ssh nas ls`.

## Explanation

Everything you can say with options, you can also save in **`~/.ssh/config`**:

| Option | Line in the file |
|---|---|
| the name after `ssh` | `Host nas` |
| `storage.shop.test` | `HostName storage.shop.test` |
| `backup@` | `User backup` |
| `-p 2222` | `Port 2222` |
| `-i ~/.ssh/storage_key` | `IdentityFile ~/.ssh/storage_key` |

`nas` exists only in this file. No DNS knows it, and neither does the server. `ssh` looks it up here
before it does anything else.

This beats an alias for one reason: everything that uses SSH reads the same file. `scp nas:newest.txt .`
and `rsync -a nas:orders/ orders/` work now, and so would Git or an editor that opens files on a server.
(With `scp`, you would even have to remember that the port is a capital `-P` there.) When the server
moves, you change one line.

**The order matters.** For each setting, `ssh` takes the first value it finds, from top to bottom. (Only
keys add up: it tries all that it finds.) So what is special comes first, and what is meant for all
servers goes to the end, under `Host *`:

```
Host nas
    HostName storage.shop.test
    User backup

Host *
    ServerAliveInterval 60
```

The usual mistakes:

- **No `Host` line of its own.** Then the new lines belong to the server above. `nas` is still unknown,
  and `ssh web01` suddenly tries port 2222. The indentation is only for your eyes; what counts is the
  `Host` line.
- **`Host storage.shop.test` alone.** That gives settings to the long name. `ssh nas` still fails with
  `Could not resolve hostname nas`.
- **`HostName` forgotten.** Then `ssh` looks for a machine that is really called `nas`.

If something is odd, `ssh -G nas` prints all settings that would be used, without connecting.

Nobody else may be able to change the file, or `ssh` refuses to work and complains about
`Bad owner or permissions`.
