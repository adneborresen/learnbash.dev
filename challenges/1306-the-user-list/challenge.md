---
id: the-user-list
title: The user list
module: users-permissions
concept: "The list of accounts in /etc/passwd"
introduces: [/etc/passwd]
reuses: [id, "sort -k", "awk -F", wc, "|"]
check: answer
answer_label: Number of people
expected_answer: "11"
---

## Story

The bookkeeping program costs four euros a month for every person who has an account on this computer.
Its supplier has counted the accounts and sends an invoice for 37 people. Chiara, who has to pay it,
knows nearly everybody here, and she'd say there are about ten.

Programs have accounts too. The web server, the database and the backup each work under a user of their
own, so that they can only reach their own files.

## Goal

How many **people** have an account on this computer? Enter the number.

- On this machine, the accounts of people have user numbers from **1000 to 60000**. Every other number
  belongs to a program or to the system.
- Count your own account as well. It's `learner`, and you know its number from `id`.

An account counts even if its owner is away at the moment.

## Hint 1

`id` knows the number of every user, so it must be written down somewhere. All accounts of a Linux
machine are in one text file in `/etc`, and everybody may read it. Its name is a little misleading:
there haven't been any passwords in it for a long time.

## Hint 2

The file is `/etc/passwd`, with one line for each account. A `:` separates the seven fields:

```
learner:x:1000:1000::/home/learner:/bin/bash
```

The third field is the user number. Names, home folders and shells can deceive you here. Only the number
decides.

## Hint 3

Sort the list by its third field, and the people stand together:

```sh
sort -t : -k 3 -n /etc/passwd
```

Or let `awk` pick them out and count the lines:

```sh
awk -F : '$3 >= 1000 && $3 <= 60000' /etc/passwd | wc -l
```

## Explanation

**`/etc/passwd`** is the list of all accounts. Every line has seven fields:

| Field | Example | Meaning |
|---|---|---|
| 1 | `ilse` | the user name |
| 2 | `x` | once the password. Today it's in `/etc/shadow`, scrambled, and ordinary users can't read that file |
| 3 | `1007` | the user number, the one that `id` shows |
| 4 | `1007` | the number of the main group |
| 5 | `Ilse Brandt` | the full name, or a note |
| 6 | `/home/ilse` | the home folder |
| 7 | `/bin/bash` | the program that starts when the user logs in |

Most lines belong to programs. Each has its own user, so that a program with a security hole can only do
damage to its own files. Many of them have `/sbin/nologin` as their last field (`/usr/sbin/nologin` on
Debian and Ubuntu), which means that nobody can log in under that name.

What were the traps? `frank` is the franking machine, although he has a home folder and Bash like
everybody else. Gwen has `nologin` until she comes back from leave. And `nobody` has the number 65534,
far above 1000. That account exists on nearly every Linux system, for programs that should be allowed as
little as possible. The usual mistake is to ask only for "1000 or more" and to count it as a person.

The border isn't the same everywhere. On nearly all systems today people begin at 1000, on some old ones
at 500. Most distributions write it down in `/etc/login.defs`, as `UID_MIN` and `UID_MAX`. (This small
machine leaves them out.)

For a single account, `getent` is handier than searching the file:

```sh
getent passwd ilse      # the line of one user
getent group            # all groups, and who is in them (from /etc/group)
```

In larger companies that's more than a convenience. The accounts are often on a central server there,
and not in `/etc/passwd` at all. On a machine that is set up for it, `getent passwd ilse` asks that
server as well, while `grep ilse /etc/passwd` finds nothing.
