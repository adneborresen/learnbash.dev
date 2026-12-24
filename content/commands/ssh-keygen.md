---
title: ssh-keygen
description: Creates an SSH key pair, so that you can log in to servers and Git without a password.
category: Network
keywords: [generate ssh key, create key pair, public key, id_ed25519, github ssh key, passphrase, known_hosts, fingerprint]
usage: ssh-keygen [OPTION]...
options:
  - flags: ["-t"]
    arg: TYPE
    text: Create a key of this type; use ed25519, or rsa for old servers.
  - flags: ["-C"]
    arg: COMMENT
    text: Store a comment in the public key, usually your e-mail address or your machine's name.
  - flags: ["-f"]
    arg: FILE
    text: Use this key file.
  - flags: ["-N"]
    arg: PASSPHRASE
    text: Set this passphrase; '' means none. Without it, ssh-keygen asks.
  - flags: ["-p"]
    text: Change the passphrase of an existing key.
  - flags: ["-l"]
    text: Show the fingerprint of a key.
  - flags: ["-y"]
    text: Print the public key that belongs to a private key.
  - flags: ["-R"]
    arg: HOST
    text: Forget this machine, by removing it from known_hosts.
  - flags: ["-F"]
    arg: HOST
    text: Look up this machine in known_hosts.
  - flags: ["-b"]
    arg: BITS
    text: Set the length of an RSA key, such as 4096.
  - flags: ["-a"]
    arg: NUMBER
    text: Protect the passphrase with this many rounds; more make guessing slower.
  - flags: ["-q"]
    text: Print nothing while the key is created.
related: [commands/ssh, commands/scp, commands/chmod, guides/ssh-keys, errors/permission-denied-publickey]
exercises: [your-own-key, log-in-with-a-key]
setup: |
  mkdir -p .ssh
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
---

## Create a key

```sh
ssh-keygen -t ed25519 -C "ada@example.com"
```

It asks two things. For the file, press Enter: `~/.ssh/id_ed25519` is where `ssh` looks. For the
passphrase, choose one: it protects the key if somebody gets hold of the file. Nothing appears while you
type it.

If the file exists already, `ssh-keygen` asks whether to overwrite it. **Answer `n`** unless you're sure:
the old key can't be brought back, and every server that knows it stops letting you in.

The same without questions, here into a file of its own and without a passphrase:

```run
ssh-keygen -q -t ed25519 -C "deploy@web01" -N '' -f ~/.ssh/deploy
ls -l ~/.ssh/deploy*
```

```output
-rw------- 1 learner learner … /home/learner/.ssh/deploy
-rw-r--r-- 1 learner learner … /home/learner/.ssh/deploy.pub
```

## The two halves

| File | What it is | Who may have it |
|---|---|---|
| `id_ed25519` | the private key: it proves who you are | nobody but you, never copy it to a server |
| `id_ed25519.pub` | the public key: the lock that fits it | everybody |

The public key is one line. That's what you paste into GitHub, or give to the administrator:

```run
cat ~/.ssh/deploy.pub
```

```output
ssh-ed25519 AAAA… deploy@web01
```

## Put it on the server

```sh
ssh-copy-id ada@web01.example.com
```

That adds the public key to `~/.ssh/authorized_keys` on the server. It needs another way in once, such as
a password. After that, `ssh ada@web01.example.com` uses the key.

## A passphrase, but not every time

An agent keeps the unlocked key in memory, so that you type the passphrase only once. Most desktops start
one for you; then `ssh-add` alone is enough.

```sh
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

To add or change a passphrase later, without a new key: `ssh-keygen -p -f ~/.ssh/id_ed25519`.

## Look things up

`-l` shows the fingerprint, a short form to compare keys with. `-y` recreates a lost public key from the
private one:

```run
ssh-keygen -l -f ~/.ssh/deploy.pub
ssh-keygen -y -f ~/.ssh/deploy
```

```output
256 SHA256:… deploy@web01 (ED25519)
ssh-ed25519 AAAA… deploy@web01
```

When a server was reinstalled, `ssh` warns that its identification has changed. If you know that's the
reason, forget the old one:

```run
ssh-keygen -R web01
```

```output
# Host web01 found: line 1
/home/learner/.ssh/known_hosts updated.
Original contents retained as /home/learner/.ssh/known_hosts.old
```

## Usual mistakes

- **Giving out the wrong file.** The public key ends in `.pub` and begins with `ssh-ed25519` or
  `ssh-rsa`. If a private key ever got out, make a new one and remove the old one from all servers.
- **"UNPROTECTED PRIVATE KEY FILE"**: `chmod 600 ~/.ssh/id_ed25519`.
- **The key isn't used.** With another file name than the usual ones, `ssh` has to be told:
  `ssh -i ~/.ssh/deploy web01`, or `IdentityFile` in `~/.ssh/config`.
- **An old guide says `-t rsa` or `-t dsa`.** Ed25519 keys are shorter and at least as safe. DSA isn't
  accepted any more.
