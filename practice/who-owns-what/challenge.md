---
id: who-owns-what
title: Files without an owner
kind: drill
level: Medium
topics: [permissions, search]
check: state
---

## Task

Jonas has left the shop and his account was deleted. His files are still in `/srv/shop`, but they
belong to nobody now: where the owner's name should be, there is only a number. Priya takes over his
work.

Make `priya` the owner of every file and every folder under `/srv/shop` that has no owner any more.

- The group stays as it is, `shop`, for everything.
- Files that belong to somebody else keep their owner.

You can use `sudo` here, without a password.

## Hint 1

`ls -l` shows the number where others have a name. You don't have to know it: there is a way to
search for files whose owner doesn't exist. One of the folders isn't open to you, so think about who
should do the searching.

## Hint 2

`find` has the test `-nouser`. Run `find` itself with `sudo`, look at the list, then change the
owner with `-exec`. `chown NAME` changes only the owner; `chown NAME:GROUP` changes both.

## Explanation

```sh
sudo find /srv/shop -nouser -exec chown priya {} +
```

The disk doesn't store names, only numbers. `ls` looks up the name for each number in `/etc/passwd`.
When the account is gone, there is no name to be found, and `ls` shows the number itself, here
`1007`. `-nouser` finds exactly those files.

`sudo` stands in front of `find`, so `chown` runs with it too. Two reasons make it necessary: only
root can give files to somebody else, and the folder `letters` is open to its owner only. With
`find … -exec sudo chown …`, the search runs as you, says `Permission denied` for that folder, and
what is in it is left out.

`chown` knows a shortcut for "only what belongs to this one":

```sh
sudo chown -R --from=1007 priya /srv/shop
```

`sudo chown -R priya /srv/shop` without `--from` gives her everything, including the files of
Tomasz. Who owned what is then gone for good.

It is better not to leave such files lying around. The numbers get used again: the next new account
may get `1007`, and its owner would suddenly own all of Jonas's files. Search for them before you
delete an account, with `-user jonas`.
