---
title: "Permission denied (publickey)"
description: The SSH server accepts only keys, and none of yours fits. Check the user name, which key is sent, and authorized_keys on the server.
category: Running commands
keywords: ["git@github.com: Permission denied (publickey)", "Permission denied (publickey,password)", "Permission denied (publickey,gssapi-keyex,gssapi-with-mic)", "Permission denied, please try again", "ssh key not accepted", "authorized_keys", "UNPROTECTED PRIVATE KEY FILE", "bad permissions"]
related: [commands/ssh, commands/ssh-keygen, guides/ssh-keys, errors/host-key-verification-failed]
exercises: [your-own-key, log-in-with-a-key, key-refused]
setup: |
  host_names web01
  dropbear -s -p 127.0.0.1:22 -r /etc/dropbear/dropbear_ed25519_host_key
  mkdir -p .ssh
  chmod 700 .ssh
  printf 'web01 %s\n' "$(cut -d ' ' -f 1,2 /etc/dropbear/dropbear_ed25519_host_key.pub)" > .ssh/known_hosts
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f .ssh/id_ed25519
---

## What it means

```run
ssh web01
```

```output
learner@web01: Permission denied (publickey).
```

You reached the server, but it didn't let you in. The brackets list the ways to log in that it accepts:
here only a key, and it knows none of yours. With `(publickey,password)`, a password is possible too, and
the one you typed was wrong or that user may not log in.

## Is it the right user?

The message starts with the user name. Without one in the command, `ssh` takes your name on this
computer, and that's often not the one on the server:

```sh
ssh ada@web01
ssh ubuntu@web01        # cloud servers: ubuntu, debian, ec2-user, admin, root
ssh -T git@github.com   # always "git", never your account name
```

## Do you have a key, and is it sent?

The public half ends in `.pub`:

```run
ls ~/.ssh
```

```output
id_ed25519  id_ed25519.pub  known_hosts
```

If there is none, create a pair with `ssh-keygen -t ed25519`. `ssh -v` shows which keys are tried:

```run
ssh -v web01 2>&1 | grep Offering
```

```output
debug1: Offering public key: /home/learner/.ssh/id_ed25519 ED25519 SHA256:…
```

If nothing is printed, no key was sent at all. If the right one isn't in the list, it probably has another
name or is in another folder. By itself, `ssh` tries only standard names such as `id_ed25519` and
`id_rsa`, and the keys that `ssh-agent` holds.
Name the file with `-i`, or for good with `IdentityFile` in `~/.ssh/config`:

```sh
ssh -i ~/.ssh/shop_key ada@web01
```

## Does the server know the key?

It must be a line in the file `~/.ssh/authorized_keys` of the user you log in as, on the server. If you
can still get in with a password, `ssh-copy-id ada@web01` puts it there. Otherwise, somebody who has
access adds the contents of your `.pub` file.

On this page, the server and your computer are the same machine, so you can do it yourself:

```run
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
ssh web01 hostname
```

```output
learnbash
```

For GitHub or GitLab, paste the contents of the `.pub` file into the SSH keys page of your account.

## Permissions that are too open

If others can read your private key, `ssh` refuses to use it, and says so above the message:

```run
chmod 644 ~/.ssh/id_ed25519
ssh web01 hostname
```

```output
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
Permissions 0644 for '/home/learner/.ssh/id_ed25519' are too open.
It is required that your private key files are NOT accessible by others.
This private key will be ignored.
Load key "/home/learner/.ssh/id_ed25519": bad permissions
learner@web01: Permission denied (publickey).
```

```run
chmod 600 ~/.ssh/id_ed25519
ssh web01 hostname
```

```output
learnbash
```

The server is strict as well: it ignores `authorized_keys` when others could change the file, the `.ssh`
folder or the home folder. It doesn't tell you, but its log does. On the server:

```sh
chmod go-w ~
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

## Usual mistakes

- **`sudo ssh` or `sudo git`.** Then root's keys are used, not yours. Leave out `sudo`.
- **The private key in `authorized_keys`.** Only the `.pub` file belongs there. The private one never
  leaves your computer.
- **A key broken into several lines** by copying it. In `authorized_keys`, each key is one line.
- **A key with a passphrase in a script or cron job.** Nobody can type it there, so the key can't be
  used. Give the job a key of its own, without a passphrase, that may do no more than it needs.
