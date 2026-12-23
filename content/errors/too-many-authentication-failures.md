---
title: "Too many authentication failures"
description: ssh offered the server one key after another until it hung up. Name the right key and set IdentitiesOnly yes for this server.
category: Running commands
keywords: ["Received disconnect from port 22:2: Too many authentication failures", "Disconnecting authenticating user", "ssh too many keys", "ssh wrong key offered", IdentitiesOnly, MaxAuthTries, "maximum authentication attempts exceeded", "ssh -i still uses other keys", "ssh-copy-id too many authentication failures"]
related: [commands/ssh-agent, howto/shortcuts-for-ssh, errors/permission-denied-publickey, commands/ssh, guides/ssh-keys]
exercises: [a-name-for-the-server, key-refused]
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh
  for name in backup github gitlab laptop office test web01; do
    ssh-keygen -q -t ed25519 -N '' -C "$name" -f ".ssh/$name"
    chmod 600 ".ssh/$name"
  done
  cp .ssh/web01.pub .ssh/authorized_keys
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/authorized_keys
---

## What it means

```sh
ssh ada@web01
```

```
Received disconnect from 203.0.113.10 port 22:2: Too many authentication failures
Disconnected from 203.0.113.10 port 22
```

You haven't typed anything wrong, perhaps nothing at all. By itself, `ssh` offers the server every key it can find, one after
the other. The server counts each one it doesn't know as a failure, and after six it hangs up. The right key would have been
the seventh, or the question for your password would have come next.

It happens to people with many keys, because `ssh` offers all those in [`ssh-agent`](/commands/ssh-agent/). Some desktops, such
as GNOME on Ubuntu, put every key from `~/.ssh` in there by themselves. Password managers that keep SSH keys offer all of theirs.

## Send only the right key

Name the key, and forbid all others:

```run
ssh -o IdentitiesOnly=yes -i ~/.ssh/web01 web01 hostname
```

```output
learnbash
```

That's for one login. For good, put it into `~/.ssh/config`:

```run
cat >> ~/.ssh/config <<'END'
Host web01
  IdentityFile ~/.ssh/web01
  IdentitiesOnly yes
END
chmod 600 ~/.ssh/config
ssh web01 hostname
```

```output
learnbash
```

`scp`, `rsync` and Git read this file too. For GitHub, write `Host github.com` and the key you use there.

## Which keys were sent?

On this page, six keys are in the agent, and the seventh is the right one:

```run
eval "$(ssh-agent)"
cd ~/.ssh
ssh-add -q backup github gitlab laptop office test
cd
ssh-add -l | wc -l
```

```output
Agent pid …
6
```

`ssh -v` tells what it offers. `-F none` makes it ignore the settings from above:

```run
ssh -v -F none -i ~/.ssh/web01 web01 hostname 2>&1 | grep Offering
```

```output
debug1: Offering public key: backup ED25519 SHA256:… agent
debug1: Offering public key: github ED25519 SHA256:… agent
debug1: Offering public key: gitlab ED25519 SHA256:… agent
debug1: Offering public key: laptop ED25519 SHA256:… agent
debug1: Offering public key: office ED25519 SHA256:… agent
debug1: Offering public key: test ED25519 SHA256:… agent
debug1: Offering public key: /home/learner/.ssh/web01 ED25519 SHA256:… explicit
```

So **`-i` alone isn't enough**: it adds a key, but the ones in the agent come first. (If the named key is in the agent
itself, it goes to the front.) The small SSH server of this machine doesn't count offered keys. The usual one, OpenSSH, would
have hung up after `test`.

With the settings, only one is left:

```run
ssh -v web01 hostname 2>&1 | grep Offering
```

```output
debug1: Offering public key: /home/learner/.ssh/web01 ED25519 SHA256:… explicit
```

## Empty the agent

If you no longer need most of those keys, remove them from the agent. The files stay where they are:

```run
ssh-add -D
ls ~/.ssh/github
```

```output
All identities removed.
/home/learner/.ssh/github
```

`ssh-add -d ~/.ssh/github` removes only one. If the keys come back after the next login, your desktop loads them. Then the
lines in `~/.ssh/config` are the better way.

## You want to log in with a password

Tell `ssh` to leave out the keys. The second line is for the day on which you bring your key to the server:

```sh
ssh -o PubkeyAuthentication=no ada@web01
ssh-copy-id -i ~/.ssh/web01.pub -o PubkeyAuthentication=no ada@web01
```

In the end, `ssh-copy-id` suggests a command to try the login. Leave out `PubkeyAuthentication=no` there, or your new key isn't used.

A wrong password counts as a failure too. After five keys, the first typing mistake is one too many.

## It's your server

The limit is `MaxAuthTries` in `/etc/ssh/sshd_config`. Without that line it's 6; servers that were set up with care often allow
only 3 or 4.

```sh
sudo sshd -T | grep -i maxauthtries
```

You could raise it, but then everybody who guesses passwords gets more attempts at each connection. The login of a person with
many keys is better repaired on that person's side. In the server's log, it looks like this:

```
maximum authentication attempts exceeded for ada from 198.51.100.7 port 55850 ssh2 [preauth]
```

## Usual mistakes

- **`IdentitiesOnly yes` without `IdentityFile`.** Then only keys with the usual names are offered, such as
  `~/.ssh/id_ed25519`, and the answer is [`Permission denied (publickey)`](/errors/permission-denied-publickey/).
- **The private key is only in the agent**, for example in a password manager. Save the public half as a file and name that:
  `IdentityFile ~/.ssh/web01.pub`.
- **`IdentityFile` lines under `Host *`.** They add up: `ssh` offers those in addition to the one of the server.
- **Trying again and again.** Programs such as [`fail2ban`](/howto/stop-password-guessing-on-ssh/) block an address after some failures, and newer SSH servers do it by
  themselves. Then it's `Connection refused`, [`Connection timed out`](/errors/connection-timed-out/) or [`Connection
  closed`](/errors/connection-closed-by-remote-host/) for a while.
