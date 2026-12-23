---
title: passwd
description: Changes your password, or as root the password of any user. Also locks and unlocks passwords.
category: Permissions and users
keywords: [change password, set password, reset password, forgot password, lock password, expire password]
usage: passwd [OPTION]... [USER]
options:
  - flags: ["-l", "--lock"]
    text: Lock the user's password, so that nobody can log in with it.
  - flags: ["-u", "--unlock"]
    text: Unlock the user's password again.
  - flags: ["-e", "--expire"]
    text: Make the user choose a new password at the next login.
  - flags: ["-S", "--status"]
    text: Show whether the user has a password and how old it is.
  - flags: ["-d", "--delete"]
    text: Remove the password, so that the account has none.
  - flags: ["-x", "--maxdays"]
    arg: DAYS
    text: Require a new password after this many days.
related: [commands/useradd, commands/usermod, commands/sudo, commands/ssh-keygen]
exercises: []
setup: |
  allow_sudo
  useradd -m -s /bin/bash ada
  useradd -m -s /bin/bash ben
  echo 'ada:Kiln-Otter-42' | chpasswd
---

## Change your own password

```sh
passwd
```

It asks for the current password once and for the new one twice. Nothing appears while you type, not
even dots: that's normal. If the new password is refused as too short or too simple, the old one stays.

## Set somebody else's password

As root you aren't asked for the old password. This is also how you help somebody who forgot theirs;
nobody can look the old one up, because only an encrypted form is stored.

```sh
sudo passwd ada
```

Give a temporary password and make Ada replace it at her next login:

```run
sudo passwd -e ada
```

```output
passwd: password changed.
```

## Who has a password?

```run
sudo passwd -S ada | cut -d ' ' -f 1,2
sudo passwd -S ben | cut -d ' ' -f 1,2
```

```output
ada P
ben L
```

`P` means there's a usable password, `L` that it's locked, `NP` that there's none. A new account
starts locked. Red Hat's version writes `PS`, `LK` and `NP`. The fields after that are the date of the
last change and the rules for how long a password is valid.

## Lock a password

```run
sudo passwd -l ada
sudo passwd -S ada | cut -d ' ' -f 2
sudo passwd -u ada
```

```output
passwd: password changed.
L
passwd: password changed.
```

The message is the same for both, although the password itself is kept. Older versions say "password
expiry information changed". Locking stops password logins only. Somebody with an SSH key usually still
gets in; `sudo usermod -e 1 ada` closes the account.

## In scripts

`passwd` asks on the terminal, which suits people, not scripts. `chpasswd` reads `name:password`
lines, so the passwords don't have to appear in a command that others can see in the process list:

```sh
sudo chpasswd < new-passwords.txt
```

Protect that file with `chmod 600` and delete it afterwards.

## Usual mistakes

- **`passwd` for a server you reach with a key** changes the password on that server, not the
  passphrase of your key. The latter is `ssh-keygen -p`.
- **`sudo passwd`** without a name changes *root's* password, not yours.
- **`passwd -d`** doesn't mean "disable". It leaves an account with an empty password.
- **"Authentication token manipulation error"**: the current password was wrong, or the disk is full
  or read-only, so the new one couldn't be saved.
