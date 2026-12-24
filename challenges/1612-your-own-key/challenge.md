---
id: your-own-key
title: Your own key
module: servers
concept: "A key in two halves: one to keep, one to give away"
introduces: [ssh-keygen]
reuses: [cp, cat, permissions, "ls -l"]
check: state
---

## Story

From next week you will log in to the shop's servers from this machine. They don't accept passwords,
because strangers try out passwords on them day and night. They want to see a **key**.

Siobhan looks after the servers. She has set up the folder `/srv/keys`, where everybody leaves a key for
her with their name on it. Two are there already. "But the right half, please", she says. "If you give
me the other one, I can log in everywhere as you, and so can anyone who walks past."

## Goal

You need a pair of files that belong together: a private key that never leaves this machine, and a
public one for everybody else.

- Create a key pair of the kind `ed25519` in the usual place: `~/.ssh/id_ed25519` and
  `~/.ssh/id_ed25519.pub`.
- Put a copy of the **public** half into `/srv/keys`, under the name `learner.pub`.
- The private half stays where it is, and only you may read it.

Everybody on this machine can read what is in `/srv/keys`. Look at what the others have put there with
`cat`: one line of text each, ending with a name.

## Hint 1

One command makes both halves at once, and it knows the usual place. The public half is the file with
`.pub` at the end of its name. If you are not sure which one you have in front of you, look at the first
line: it says so.

## Hint 2

`ssh-keygen -t ed25519` makes the pair. It asks three questions, and <kbd>Enter</kbd> is a good answer
to each: the usual place for the file, and no passphrase, twice. (A passphrase is a password for the key
itself. If you like, set one.)

It also sets the permissions, so there is nothing to change. Then copy the right one of the two files.

## Hint 3

```sh
ssh-keygen -t ed25519
cp ~/.ssh/id_ed25519.pub /srv/keys/learner.pub
```

Look at both files with `ls -l ~/.ssh`. The private one should begin with `-rw-------`.

## Explanation

**`ssh-keygen`** makes two files that belong together:

| File | | Who may have it |
|---|---|---|
| `~/.ssh/id_ed25519` | the private key | you, on this machine, nobody else |
| `~/.ssh/id_ed25519.pub` | the public key | everybody |

Think of a padlock and its key. You can give away as many open padlocks as you like, and everybody can
lock something with them. Only you can open them. The public key is the padlock: Siobhan puts it on the
servers. When you log in, the server makes sure that you have the other half, without ever seeing it. So
nothing secret travels through the network, and nobody can guess it.

That is why the usual mistake is a serious one. Whoever reads the **private** key can log in as you, on
every server that knows the public half. Sending it by mail, putting it into a shared folder or a Git
repository, even for a minute: after that, the key is worthless. Make a new pair and have the old public
key removed everywhere. How to tell them apart:

```
-----BEGIN OPENSSH PRIVATE KEY-----        private, never show it to anyone
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA…      public, one line
```

**Permissions.** The private key is made with `-rw-------`. If others may read it, `ssh` refuses to use
it, with a large warning that says `UNPROTECTED PRIVATE KEY FILE`. `chmod 600` repairs that.

**A passphrase** protects the file if somebody steals the computer: the key can't be used without it. On
a laptop you should have one. A program called `ssh-agent` remembers it, so that you type it once a day.
Only for scripts that run at night, you leave it empty.

`-t ed25519` is the kind of key: short, fast and safe. Newer versions make this kind without being
asked. In older instructions you will find `-t rsa -b 4096`, which is fine too, only longer. The name at
the end of the public line is a comment, for you and Siobhan. You can choose it with
`-C "yours, laptop"`.

If `ssh-keygen` says that the file exists already and asks `Overwrite (y/n)?`, say no. You have a key,
and every server that knows it would lock you out.
