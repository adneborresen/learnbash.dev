---
title: "WARNING: UNPROTECTED PRIVATE KEY FILE!"
description: Other users of your computer could read your private SSH key, so ssh ignores it. Make the file yours alone with chmod 600.
category: Running commands
keywords: ["Permissions 0644 for id_rsa are too open", "Permissions 0644 for .pem are too open", "It is required that your private key files are NOT accessible by others", "This private key will be ignored", "Load key: bad permissions", "chmod 400 pem", "Bad owner or permissions on .ssh/config", "aws pem permissions", "wsl ssh key permissions"]
related: [errors/permission-denied-publickey, commands/chmod, guides/ssh-keys, guides/permissions, commands/umask]
exercises: [key-refused, log-in-with-a-key, permissions-in-numbers]
setup: |
  host_names web01
  dropbear -s -p 127.0.0.1:22 -r /etc/dropbear/dropbear_ed25519_host_key
  mkdir -p .ssh
  chmod 700 .ssh
  printf 'web01 %s\n' "$(cut -d ' ' -f 1,2 /etc/dropbear/dropbear_ed25519_host_key.pub)" > .ssh/known_hosts
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f shop.pem
  mv shop.pem.pub .ssh/authorized_keys
  chmod 600 .ssh/authorized_keys
  chmod 644 shop.pem
---

## What it means

Whoever can read a private key can log in as you. `ssh` looks at the permissions of the file, and doesn't use
the key if anybody but you may open it. Typically it's a key that was just downloaded or copied:

```run
ssh -i shop.pem web01 hostname
```

```output
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
Permissions 0644 for 'shop.pem' are too open.
It is required that your private key files are NOT accessible by others.
This private key will be ignored.
Load key "shop.pem": bad permissions
learner@web01: Permission denied (publickey).
```

The last line is only the consequence. The server never saw this key, so there is nothing to repair on the
server.

## Make the file yours alone

```run
ls -l shop.pem
chmod 600 shop.pem
ls -l shop.pem
ssh -i shop.pem web01 hostname
```

```output
-rw-r--r-- 1 learner learner … shop.pem
-rw------- 1 learner learner … shop.pem
learnbash
```

600 means that you may read and write the file, and all others nothing. The instructions of some cloud providers
say `chmod 400`. That's fine too: then you can't change the file by accident either. What counts is that the
last two digits are 0.

If `chmod` says `Operation not permitted`, the file belongs to another user, often to root because it was copied with
`sudo`. `sudo chown "$USER" shop.pem` makes it yours. Then try again.

A good place for the key is `~/.ssh`, not the downloads folder: `mv shop.pem ~/.ssh/`.

## `chmod` has no effect

Some disks can't store Linux permissions. That's the case for a USB stick with FAT, and for the Windows disk in
WSL, where everything under `/mnt/c` belongs to everybody. Copy the key into your Linux home folder and change it
there:

```sh
cp /mnt/c/Users/ada/Downloads/shop.pem ~/.ssh/
chmod 600 ~/.ssh/shop.pem
ssh -i ~/.ssh/shop.pem ada@web01
```

If you use the `ssh` of Windows itself, in PowerShell, take the inherited permissions away and allow only
yourself to read it:

```
icacls shop.pem /inheritance:r /grant:r "$($env:USERNAME):R"
```

## In a script or a build server

A key that comes from a variable is written to a new file, and new files are normally readable by all. Set the
[umask](/commands/umask/) first, so that the file is private from the start:

```run
DEPLOY_KEY=$(cat shop.pem)
(umask 077; printf '%s\n' "$DEPLOY_KEY" > deploy_key)
stat -c '%a %n' deploy_key
ssh -i deploy_key web01 hostname
```

```output
600 deploy_key
learnbash
```

The brackets keep the changed umask from the rest of the script. `printf '%s\n'` matters as well: a key
without the line break at its end is refused with `error in libcrypto` or `invalid format`.

In Kubernetes, set `defaultMode: 0400` for the secret that contains the key.

## Bad owner or permissions on config

The settings file is checked too, but less strictly: others may read it, not change it.

```run
printf 'Host shop\n  HostName web01\n  IdentityFile ~/shop.pem\n' > ~/.ssh/config
chmod 666 ~/.ssh/config
ssh shop hostname
```

```output
Bad owner or permissions on /home/learner/.ssh/config
```

```run
chmod 600 ~/.ssh/config
ssh shop hostname
```

```output
learnbash
```

If it still complains, the file belongs to another user. `ls -l` shows that; `sudo chown "$USER" ~/.ssh/config`
gives it back to you.

## Has somebody read it?

On a laptop that only you use, a wrong permission did no harm. But if the key lay open on a server with other
users, or was in a Git repository, a chat or a shared folder, others may have a copy. `chmod` doesn't help
against that. Create a new key, put it on your servers, and remove the old line from every `authorized_keys`.

## Usual mistakes

- **`chmod 777`**, because it helps against other permission errors. It's the opposite of what is needed here.
- **`chmod -R 600 ~/.ssh`.** The folder itself needs 700. With 600 you can't open anything in it any more.
- **`sudo ssh -i shop.pem`.** It gets around the check and uses root's settings and known hosts. The next command
  without `sudo` fails again.
- **Changing the `.pub` file.** That's the public half. Everybody may read it.
