---
id: as-someone-else
title: As someone else
module: users-permissions
concept: "Testing what another user can do"
introduces: [sudo -u]
reuses: [sudo, id, folder permissions, /dev/null, "*", cat]
check: answer
answer_label: File name
expected_answer: receipt.txt
other_ways:
  find-as-checkout: "`find` has a test for this: `! -readable`. It names the folder that `checkout` can't get into, and `ls` shows you what is in it."
---

## Story

Like most programs on a server, the checkout of the online shop has a user of its own, `checkout`. Since
yesterday, customers don't get a receipt after they have paid. In the program's log there is only one
line: `cannot read a file in /etc/checkout`.

Arjun has had a look as root. "I can read all nine of them", he says. "There's nothing wrong with the
files."

## Goal

Which file in the folders of `/etc/checkout` can the user `checkout` **not** read? Enter its name,
without the folder.

You can use `sudo`. Only find out what's wrong; don't change anything yet.

## Hint 1

Arjun tested what root can read, and root can read everything. Your own test wouldn't help either,
because there are files that you may not read and the program may. The only one whose answer counts is
`checkout`. You need to do the test as that user.

## Hint 2

`sudo -u USER COMMAND` runs a command as that user instead of root. Try `sudo -u checkout id`.

Now let `checkout` read all nine files, for example with `cat`. You don't want to see what's in them,
only the error messages, so throw the normal output away.

## Hint 3

```sh
sudo -u checkout cat /etc/checkout/*/* > /dev/null
```

What's left on the screen is the error message of the one file that `checkout` can't read.

## Explanation

**`sudo -u USER`** runs a command with the rights of any user. That's the honest way to answer "can the
program read this?", because it doesn't guess: it tries. Here the same test has three different answers:

| Tested as | Files that can't be read |
|---|---|
| you | `prices.txt`, `zones.txt`, `bank.txt`: but they aren't meant for you |
| root | none, as always |
| `checkout` | `receipt.txt` |

You could have worked it out from `ls -l`, but look at what you'd have needed: the owner and the group
of each file, the groups of `checkout` from `id checkout`, and the permissions of each folder on the
way.

And there it was. `receipt.txt` itself is `-rw-r--r--`, so everybody may read it. But its folder is
closed:

```
drwx------ 2 learner learner  60 Dec 22 17:40 /etc/checkout/mail
```

The folder was made yesterday under your user name, with a `umask` of 077, and then the file was moved
into it. It works for its owner, it works for root, and for nobody else. That's behind many cases of
"but it works for me". `chmod 755 /etc/checkout/mail` would repair it.

Some more ways to use it:

- `sudo -u checkout test -r FILE` only asks whether the file can be read, without reading it. `test` is
  the same as `[ ]`, and `-w` asks about writing.
- `sudo -u checkout ls /etc/checkout/mail` shows whether that user gets into a folder.
- `sudo -u checkout bash` starts a shell as `checkout`, for a longer search. `exit` brings you back.
  This works even though nobody can log in as `checkout`.

The usual mistakes are to forget the `-u`, which makes you root again, and to overlook what your own
shell does before `sudo` starts. It fills in the `*` and opens the file behind `>`, both as you. In a
folder that you can't look into yourself, use `sudo -u checkout bash -c 'cat /etc/checkout/*/*'`.
