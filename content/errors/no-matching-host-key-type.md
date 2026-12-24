---
title: "no matching host key type found"
description: "Your ssh is new, the router or server is old, and they know no common method. How to allow the old one for this machine only, also for key exchange and ciphers."
category: Running commands
keywords: ["Unable to negotiate with port 22", "no matching host key type found. Their offer: ssh-rsa", "no matching key exchange method found", "Their offer: diffie-hellman-group14-sha1", "no matching cipher found", "ssh old router", "ssh old switch", "HostKeyAlgorithms +ssh-rsa", "PubkeyAcceptedAlgorithms", "ssh-dss", "no mutual signature algorithm"]
related: [commands/ssh, howto/shortcuts-for-ssh, errors/permission-denied-publickey, errors/host-key-verification-failed, errors/connection-closed-by-remote-host]
exercises: []
---

## What it means

```
$ ssh admin@192.168.1.1
Unable to negotiate with 192.168.1.1 port 22: no matching host key type found. Their offer: ssh-rsa
```

Before the login, both sides agree on methods for proving who they are and for encrypting. The machine over there, often an old router,
switch, NAS or server, only knows `ssh-rsa`, and newer versions of `ssh` no longer use it unless you ask. (`ssh-rsa` uses SHA-1, which is
too weak today.) Your password and your key have nothing to do with it: it didn't get that far.

(The examples ran between two programs on Ubuntu 24.04, one of them set to know only the old methods. Ubuntu 26.04 gives the same messages.)

## First: can the other side be updated?

That's the real solution. Look for a newer firmware or system. On a server that you can still reach, install the updates, and make a new host
key if it has only the old one: `sudo ssh-keygen -A`, then restart `sshd`.

## Allow the old method, for this machine only

Look what stands behind `Their offer:`, and allow exactly that:

```sh
ssh -o HostKeyAlgorithms=+ssh-rsa admin@192.168.1.1
```

The `+` means: as well as the others. If another message of the same kind comes next, it names the next method:

| Message | Option |
|---|---|
| `no matching host key type found. Their offer: ssh-rsa` | `-o HostKeyAlgorithms=+ssh-rsa` |
| `no matching key exchange method found. Their offer: diffie-hellman-group14-sha1` | `-o KexAlgorithms=+diffie-hellman-group14-sha1` |
| `no matching cipher found. Their offer: aes128-cbc` | `-o Ciphers=+aes128-cbc` |

If `Their offer:` lists several, separated by commas, take one of them.

When it works, write it into `~/.ssh/config`. Then `ssh old-router` is enough, and `scp` knows it too:

```
Host old-router
    HostName 192.168.1.1
    User admin
    HostKeyAlgorithms +ssh-rsa
    PubkeyAcceptedAlgorithms +ssh-rsa
    KexAlgorithms +diffie-hellman-group14-sha1
```

Leave out the lines that you don't need.

## 'Permission denied (publickey)' comes after that

With an RSA key, an old server also wants the old method for *your* key. Without the option, `ssh` can't use the key and goes on to the password,
or says `Permission denied`. That's what the line `PubkeyAcceptedAlgorithms +ssh-rsa` above is for. Very old versions of `ssh` on your side call it
`PubkeyAcceptedKeyTypes`.

## Usual mistakes

- **`Host *` in front of these lines.** Then every connection may use the weak method. Name the one machine.
- **Reaching such a machine over the internet.** What it uses is weak, and probably it has other old holes. Use it only in your own network, or through
  [a VPN](/guides/wireguard/).
- **`Bad SSH2 cipher spec` or `Bad key types`.** Your `ssh` doesn't have this method at all any more. `ssh -Q HostKeyAlgorithms`, `ssh -Q kex` and
  `ssh -Q cipher` list what it has. Then only another machine with an older system helps, or the web page of the device.
