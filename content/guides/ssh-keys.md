---
title: Log in with SSH keys
description: "Create an SSH key, put it on a server, log in without a password, give the server a short name, and find out why it still asks for one."
category: Work on servers
keywords: [ssh login without password, ssh-keygen, authorized_keys, id_ed25519, public key, private key, ssh config, ssh agent, permission denied publickey, ssh config file]
related: [commands/ssh, commands/ssh-keygen, commands/scp, errors/permission-denied-publickey, errors/too-many-authentication-failures, errors/host-key-verification-failed, howto/stop-password-guessing-on-ssh]
exercises: [your-own-key, log-in-with-a-key, a-name-for-the-server, copy-across, key-refused]
setup: |
  host_names web01
  start_ssh_server
  printf '<h1>Shop</h1>\n' > index.html
---

A password can be guessed, and somebody tries all day long. A key can't. It comes in two halves:

- The **private key** stays on your computer. Whoever has it can log in as you.
- The **public key** goes to every server you use. It's no secret: with it, a server can check that
  you have the private half.

In the examples, the server is called `web01`. On this page that's another name for the same
machine, but everything works the same over a network.

## 1. Create a key

```run
ssh-keygen -q -t ed25519 -N '' -C 'ada@laptop' -f ~/.ssh/id_ed25519
ls ~/.ssh
```

```output
id_ed25519  id_ed25519.pub
```

On your own computer, type only this, and answer the questions:

```sh
ssh-keygen -t ed25519
```

- **Where to save it?** Press Enter for the usual place. If it says that a file exists already,
  stop: you have a key. Use that one.
- **Passphrase?** Choose one. It protects the key if somebody gets the file. (The example leaves it
  empty with `-N ''`, because nobody is there to type it.)

`ed25519` is the kind of key. It's short, fast and secure, and the default in current versions. The
comment after `-C` only helps you to recognise the key later.

The file that ends in `.pub` is the public half, one line of text:

```run
cat ~/.ssh/id_ed25519.pub
```

```output
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA… ada@laptop
```

This is the one you copy, send and paste into web forms. Never give away the other.

## 2. Put it on the server

```sh
ssh-copy-id ada@web01
```

It asks for your password once more, and adds the key to the file `~/.ssh/authorized_keys` on the
server. That file has one public key per line, and whoever has a matching private key gets in. The
`ssh` that comes with Windows has no `ssh-copy-id`: use WSL, or do it by hand.

`Permission denied (publickey)` means that this server accepts no passwords, as is usual in a cloud. Then somebody
who can log in has to add the line for you, or you paste the key into the form of your hosting provider. By hand,
it's this, on the server:

```run
mkdir -p ~/.ssh
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

Use `>>`, not `>`: other people's keys may be in there. The permissions matter. OpenSSH ignores the
file if others can write to it, or to your home folder.

## 3. Log in

The first time, `ssh` doesn't know the server, and asks:

```
The authenticity of host 'web01 (203.0.113.10)' can't be established.
ED25519 key fingerprint is SHA256:nu3Uc6Jt7/XX+wH1Y46oqkzxutfzeCBYZipz6QKgFfE.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

A server has a key too, so that you can tell it from an impostor. Compare the fingerprint with the
one your provider shows, or that a colleague reads to you, then type `yes`. `ssh` remembers it in
`~/.ssh/known_hosts` and never asks again. The example says yes in advance:

```run
ssh -o StrictHostKeyChecking=accept-new web01 hostname
```

```output
Warning: Permanently added 'web01' (ED25519) to the list of known hosts.
learnbash
```

No password. With a command after the name, `ssh` runs only that command and comes back. Without
one, you get a prompt on the server, and `exit` brings you back.

If the question comes *again* one day, or a large warning says that the host key has changed, stop
and find out why: see [host key verification failed](/errors/host-key-verification-failed/).

## 4. Give the server a name

Put what you type every time into `~/.ssh/config`:

```run
cat > ~/.ssh/config <<'END'
Host shop
  HostName web01
  User learner
  IdentityFile ~/.ssh/id_ed25519
END
chmod 600 ~/.ssh/config
ssh shop pwd
```

```output
/home/learner
```

`scp`, `rsync`, `sftp` and [Git](/guides/git-basics/#github-and-gitlab) read the same file, so the short name works there too:

```run
scp -q index.html shop:copy-of-index.html
ls
```

```output
copy-of-index.html  index.html
```

`Port 2222` in this file is for a server that listens on another port, and `ProxyJump gate` goes
through another server first.

## 5. Type the passphrase only once

An agent keeps the unlocked key in memory until you log out. On macOS and most Linux desktops one is
running already:

```sh
ssh-add ~/.ssh/id_ed25519
```

If it says `Could not open a connection to your authentication agent`, start one first:
`eval "$(ssh-agent)"`.

## 6. Switch passwords off

When your key works, the server doesn't need to accept passwords any more. Keep your present
connection open, and log in a second time to be sure that the key works. Then on the server, as
administrator, create the file `/etc/ssh/sshd_config.d/10-keys-only.conf` with:

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
```

`prohibit-password` still lets root in with a key. Once you have a user of your own who may use
`sudo`, write `PermitRootLogin no` instead.

Check it and load it, still with the first connection open. The second line shows what is in force now:

```sh
sudo sshd -t && sudo systemctl reload ssh
sudo sshd -T | grep -E '^(passwordauth|permitroot)'
```

```
permitrootlogin without-password
passwordauthentication no
```

`without-password` is the old name of `prohibit-password`. If it still says `passwordauthentication yes`, a file that
comes earlier in the alphabet, or a line further up in `sshd_config`, says so: the first one counts.
[How to stop password guessing](/howto/stop-password-guessing-on-ssh/) has more about it.

On Fedora and Red Hat the service is called `sshd`. Try a new login before you close the old one. A login without a
key now ends with `Permission denied (publickey)`.

## It still asks for a password

`-v` shows what `ssh` tries:

```run
ssh -v web01 true 2>&1 | grep -E 'Offering|Authenticated'
```

```output
debug1: Offering public key: /home/learner/.ssh/id_ed25519 ED25519 SHA256:…
Authenticated to web01 ([127.0.0.1]:22) using "publickey".
```

| You see | Cause |
|---|---|
| Your key isn't offered | It's in another file. Use `-i FILE` or `IdentityFile` |
| `UNPROTECTED PRIVATE KEY FILE` | Others can read it: `chmod 600` |
| It's offered and refused | The public key isn't in `authorized_keys` of *this* user, or the line was broken when it was pasted |
| Offered, refused, and the line is there | Permissions on the server: home folder, `~/.ssh`, `authorized_keys`. The server's log says so: `sudo journalctl -u ssh` has `bad ownership or modes for …` |
| `Too many authentication failures` | An agent offers many keys. Set `IdentitiesOnly yes` for this host |

## Keep order

- **One key for each computer**, not one for each server. If the laptop is stolen, remove its line
  from every `authorized_keys`.
- **Don't copy a private key** to a server to go on from there. `ProxyJump` or `ssh -J gate web01`
  does it without.
- **A key for a script** shouldn't open everything. In `authorized_keys`, put
  `restrict,command="/usr/local/bin/backup"` in front of it, and it can do only that.
- **Lost key?** It can't be restored. Create a new one, and put it on the servers in another way.
