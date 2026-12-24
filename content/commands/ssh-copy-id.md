---
title: ssh-copy-id
description: Puts your public SSH key on a server, so that you can log in there without the server's password.
category: Network
keywords: [ssh login without password, install public key, authorized_keys, add ssh key to server, copy ssh key, passwordless login]
usage: ssh-copy-id [OPTION]... [USER@]HOST
options:
  - flags: ["-i"]
    arg: FILE
    text: Copy this public key. If the name doesn't end in .pub, that is added.
  - flags: ["-p"]
    arg: PORT
    text: Connect to this port instead of 22.
  - flags: ["-n"]
    text: Only show which keys would be copied.
  - flags: ["-f"]
    text: Copy the key without testing whether it's on the server already.
  - flags: ["-o"]
    arg: OPTION
    text: Pass an option on to ssh, such as IdentityFile=~/.ssh/old_key.
  - flags: ["-F"]
    arg: FILE
    text: Read the settings for ssh from this file instead of ~/.ssh/config.
  - flags: ["-s"]
    text: Copy with SFTP, for servers where you may not run commands.
  - flags: ["-t"]
    arg: PATH
    text: Add the key to this file on the server instead of .ssh/authorized_keys.
related: [commands/ssh-keygen, commands/ssh, commands/ssh-agent, guides/ssh-keys, errors/permission-denied-publickey]
exercises: [log-in-with-a-key]
setup: |
  start_ssh_server
  host_names web01
  mkdir -p .ssh
  ssh-keygen -q -t ecdsa -N '' -C ada@laptop-2019 -f .ssh/id_ecdsa
  cp .ssh/id_ecdsa.pub .ssh/authorized_keys
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f .ssh/id_ed25519
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
  chmod 700 .ssh
  chmod 600 .ssh/id_ecdsa .ssh/id_ed25519 .ssh/authorized_keys
---

## Put your key on a server

You need a key pair (if there's none yet: [`ssh-keygen`](/commands/ssh-keygen/)), and once a password for the
server:

```sh
ssh-copy-id ada@web01.example.com
```

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/ada/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
ada@web01.example.com's password:

Number of key(s) added: 1

Now try logging into the machine, with: "ssh 'ada@web01.example.com'"
and check to make sure that only the key(s) you wanted were added.
```

It asks for the password of `ada` **on the server**. Nothing appears while you type it. Afterwards,
`ssh ada@web01.example.com` lets you in with the key.

Only the public half, the file ending in `.pub`, goes to the server. The private key stays with you.

## Which key does it take?

Without `-i`, the keys in your [`ssh-agent`](/commands/ssh-agent/) if there are any, otherwise the newest file
`~/.ssh/id*.pub`. If you have several keys, name the right one with `-i`. `-n` shows what would be copied, and
changes nothing:

```run
ssh-copy-id -n -i ~/.ssh/id_ed25519.pub web01
```

```output
...
Would have added the following key(s):

ssh-ed25519 AAAA… ada@laptop
=-=-=-=-=-=-=-=
```

`web01` is this practice machine under a second name.

## Replace an old key

If you can still log in with an old key, no password is needed: `ssh` uses the old one to bring over the new
one. That's the situation here:

```run
cut -d ' ' -f 1,3 ~/.ssh/authorized_keys
ssh-copy-id -i ~/.ssh/id_ed25519.pub web01 2> /dev/null
cut -d ' ' -f 1,3 ~/.ssh/authorized_keys
```

```output
ecdsa-sha2-nistp256 ada@laptop-2019

Number of key(s) added: 1

Now try logging into the machine, with: "ssh -i /home/learner/.ssh/id_ed25519 'web01'"
and check to make sure that only the key(s) you wanted were added.

ecdsa-sha2-nistp256 ada@laptop-2019
ssh-ed25519 ada@laptop
```

Test the new key alone, before you delete the line of the old one:

```run
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes web01 hostname
```

```output
learnbash
```

If your old key has an unusual name, add `-o IdentityFile=~/.ssh/old_key`.

## What it does on the server

It adds the key as a new line at the end of `~/.ssh/authorized_keys`, and creates the folder and the file with
the right permissions if they're missing. Keys that are there already stay. A second time, it notices that the
key works and adds nothing:

```run
ssh-copy-id -i ~/.ssh/id_ed25519.pub web01 2>&1 | grep WARNING
```

```output
/usr/bin/ssh-copy-id: WARNING: All keys were skipped because they already exist on the remote system.
```

Where the command is missing, such as in the `ssh` that comes with Windows, this does nearly the same:

```sh
cat ~/.ssh/id_ed25519.pub | ssh ada@web01.example.com 'mkdir -p -m 700 ~/.ssh && cat >> ~/.ssh/authorized_keys'
```

Mind the `>>`. With a single `>`, all other keys would be gone.

## Usual mistakes

- **"Permission denied (publickey)"**: the server accepts no passwords, so there's no way in for
  `ssh-copy-id` either. Somebody who has access must add your public key, or you paste it into the form of your
  provider. GitHub and GitLab have such a page too; `ssh-copy-id` doesn't work with them.
- **"No identities found"**: there's no public key in `~/.ssh`. Create a pair with `ssh-keygen -t ed25519`.
- **"failed to open ID file"**: the file after `-i` doesn't exist. The message shows the name it looked for.
- **The wrong user.** The key counts only for the user before the `@`. Without one, your own name on this
  computer is used.
- **It still asks for a password afterwards.** Look at the question. "Enter passphrase for key" is about your own
  key, on your side, and [`ssh-agent`](/commands/ssh-agent/) helps. If it's the server's password,
  [find out why](/guides/ssh-keys/#it-still-asks-for-a-password).
- **With `sudo`**, it looks for root's keys instead of yours, and usually says "No identities found". Leave it out.
