---
id: a-new-colleague
title: A new colleague
module: users-permissions
concept: "Creating an account, and adding a user to a group"
introduces: [useradd, usermod]
reuses: [sudo, id, /etc/passwd, folder permissions]
check: state
---

## Story

Aylin starts in customer service today, and she needs an account on this machine. Oscar, who works in
the warehouse and also drives a van, will help out in customer service from now on. Everything that
customer service needs is in `/srv/service`, and only the group `service` gets in there.

## Goal

1. There is a new user `aylin`. She has a home folder, `/home/aylin`, which belongs to her, and
   `/bin/bash` as her shell.
2. Aylin is in the group `service`.
3. `oscar` is in the group `service` **as well**. He still needs all the groups he is in now.

You can use `sudo`. Aylin will get a password later. Look at `id oscar` before you change anything, so
that you can compare afterwards.

## Hint 1

These are two different jobs: creating an account, and changing one that exists. There is a program for
each. If you only give the first one a name, it writes a line into `/etc/passwd` and leaves it at that:
no home folder, and not necessarily Bash. You have to ask for those.

## Hint 2

`useradd` creates a user. `-m` makes the home folder, `-s` sets the shell, and `-G` names further
groups.

`usermod` changes a user. For it, `-G` alone means "these groups and no others". Together with `-a`, for
"append", the group is added to the ones Oscar already has.

## Hint 3

```sh
sudo useradd -m -s /bin/bash -G service aylin
sudo usermod -aG GROUP USER
```

Put Oscar and his new group into the second line. Then look at `id aylin` and `id oscar`.

## Explanation

**`useradd`** creates an account. What it does depends on the options:

| Command | Result |
|---|---|
| `useradd aylin` | a line in `/etc/passwd` and a group `aylin`, on many systems nothing more |
| `-m` | also the home folder, with the usual first files such as `.bashrc`, and Aylin as its owner |
| `-s /bin/bash` | also the shell. Without it, she gets the system's default, often a very simple one |
| `-G service` | also membership in the group `service` |

Without `-m` you could make the folder yourself with `sudo mkdir /home/aylin`. But then it belongs to
root, and Aylin can't save anything in her own home folder until you use `chown`.

**`usermod`** changes an account that exists. The one thing to remember about it is **`-aG`**:

| Command | Oscar's groups afterwards |
|---|---|
| (before) | `oscar stock vans` |
| `usermod -aG service oscar` | `oscar stock vans service` |
| `usermod -G service oscar` | `oscar service` |

The last one is a famous accident. There is no error message, and nobody notices until Oscar can't open
the warehouse's folder the next morning. On servers, people have thrown themselves out of the group that
may use `sudo` this way, and then they couldn't put it right themselves. So look at `id` before and
after.

The order of the two letters matters, because the name of the group belongs to `-G`. With `-Ga service`,
`usermod` looks for a group called `a`.

If Oscar is logged in at the moment, he has to log out and in again. The groups of a session are fixed
when it begins.

What's still missing is a password. `sudo passwd aylin` sets one, and until then no password opens the
account. (On servers, people often log in with an SSH key instead. A later part shows how.)

A few relatives: `groupadd NAME` creates a new group, and `gpasswd -d oscar vans` takes Oscar out of
one group. `userdel -r NAME` deletes a user together with the home folder. On Debian and Ubuntu there is
also `adduser NAME`, which makes the home folder without being told and asks you for the rest. That's
more pleasant at the keyboard. `useradd` never asks, which suits a script.
