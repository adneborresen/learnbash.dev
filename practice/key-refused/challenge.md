---
id: key-refused
title: The key is refused
kind: fix
level: Hard
topics: [ssh, permissions]
check: state
---

## Task

From this machine you look after two servers, `web01` and `backup01`. (Here, both are played by the
machine itself.) A colleague writes:

> We've put your home folder back from Friday's backup. Everything looks fine, only `ssh web01` says
> `Permission denied (publickey)` now. I made a new installation of web01 in December, but your
> key is on it, I'm quite sure. The list of servers in your home folder is up to date.

Repair it, on your side only: the servers are fine. In the end, this works without a question and
without any options, and prints which version of the shop is installed:

```sh
ssh web01 cat version.txt
```

`ssh backup01` has to work as well.

## Hint 1

Read **everything** that `ssh web01` prints, also the lines before `Permission denied`. That is the first
problem. When it's solved, compare the two servers: one of them lets you in. So the key itself is
fine, and it is something about `web01`.

## Hint 2

A private key may only be readable by its owner: `ls -l ~/.ssh`. After that, look at the message once
more: it starts with the user that `ssh` tried to log in as. `~/.ssh/config` says who that is, and
`~/servers.txt` says who it should be.

## Explanation

There are two problems, and the second one hides behind the first.

**The key is too open.**

```
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
Permissions 0644 for '/home/learner/.ssh/shop_key' are too open.
This private key will be ignored.
```

Whoever can read a private key can use it. So `ssh` refuses one that others may read, and goes on
without it. The server never gets to see it. Restoring files from a backup often resets permissions.

```sh
chmod 600 ~/.ssh/shop_key
```

**The user is wrong.** Now `ssh backup01` works, with the same key, and `web01` still says no:

```
admin@web01: Permission denied (publickey).
```

A key isn't valid for a server, but for **one user** on it: it is listed in that user's
`~/.ssh/authorized_keys`. `~/.ssh/config` says `User admin` for this server, but since the new
installation the login is `deploy`, as `~/servers.txt` shows. Change the line in `~/.ssh/config`:

```
Host web01
    User deploy
```

- **`ssh -v web01`** shows every step: which settings are used, which keys are offered, and what the
  server answers.
- **`ssh -G web01`** prints the settings for a server without connecting. `ssh -G web01 | grep '^user '`
  is the quickest check here.
- **`ssh deploy@web01`** works once the key is repaired. It's a good test, but `scp`, `rsync` and scripts
  that only say `web01` would still use the wrong user.
- The server gives the same answer for a wrong user, a wrong key and a missing one, on purpose:
  it doesn't tell strangers which part was right.

If the permissions on your side are fine, look at the server's: it ignores an `authorized_keys` that
other users may change.
