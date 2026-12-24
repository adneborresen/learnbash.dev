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

> We've put your home folder back from an old backup. Everything looks fine, but neither `ssh web01`
> nor `ssh backup01` lets you in now: `Permission denied (publickey)`. I've looked at both servers.
> Your key is on them, and nothing is wrong there. The list of servers in your home folder is up to
> date.

Repair it, on your side only. In the end, both of these work without a question and without any
options:

```sh
ssh web01 cat version.txt       # prints which version of the shop is installed
ssh backup01 cat last.txt       # prints when the last copy was made
```

## Hint 1

Try both servers, and read **everything** they print, not only the last line. The two don't fail for the
same reason. Each last line also starts with the user that `ssh` tried to log in as.

## Hint 2

A private key may only be readable by its owner: look at it with `ls -l ~/.ssh`. And `ssh web01` tries a
user who may not exist any more: `~/.ssh/config` says who that is, `~/servers.txt` says who it should be.
`web01` needs both repairs.

## Explanation

There are two problems, and `web01` has both of them.

**The key is too open.** `ssh backup01` says so, above the last line:

```
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
Permissions 0644 for '/home/learner/.ssh/shop_key' are too open.
It is required that your private key files are NOT accessible by others.
This private key will be ignored.
```

Whoever can read a private key can use it, unless it has a passphrase. So `ssh` refuses one that others
may read, and goes on without it. Copying files out of a backup often changes permissions like that.

```sh
chmod 600 ~/.ssh/shop_key
```

**The user is wrong.** Now `ssh backup01` works. `web01` has the same key, and still says no:

```
admin@web01: Permission denied (publickey).
```

A key isn't simply valid for a server, but for **one user** on it: it is listed in that user's
`~/.ssh/authorized_keys`. The restored `~/.ssh/config` says `User admin` for this server, but the login
is `deploy` now, as `~/servers.txt` shows. Change the line in `~/.ssh/config`:

```
Host web01
    User deploy
```

Why did `web01` never show the warning? `ssh` first asks the server whether it would take the key, and
only then opens the private one. For `admin`, the server had already said no. If you repair the user
first, the warning appears there as well.

- **`ssh -v web01`** shows every step: as whom `ssh` logs in, which keys it offers, and what the server
  answers.
- **`ssh -G web01`** prints the settings for a server without connecting. `ssh -G web01 | grep '^user '`
  is the quickest check here.
- **`ssh deploy@web01`** works once the key is repaired. It's a good test, but `scp`, `rsync` and scripts
  that only say `web01` would still use the wrong user.
- The server gives the same answer for a wrong user, a wrong key and a missing one, on purpose:
  it doesn't tell strangers which part was right.

If everything is fine on your side, look at the server's: it ignores an `authorized_keys` that other
users may change.
