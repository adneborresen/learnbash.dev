---
id: cannot-write-together
title: We can't both edit it
kind: fix
level: Medium
topics: [permissions]
check: state
---

## Task

Kim and Noor write the shop's catalogue together, in `/srv/catalogue`. Kim writes:

> I made the folder and copied Noor's texts into it. Now she can't change mine, I can't change hers,
> and she can't even add a new page. We mail each other the files instead. Can you fix it once and
> for all, please?

Both have an account on this machine, `kim` and `noor`, and both are in the group `catalogue`. Their
settings make sure that what they create is writable for the file's group. You may use `sudo`, and
`sudo -iu kim COMMAND` runs a command as Kim, with her settings. In the end:

- both can change every file in `/srv/catalogue` and in its folder `pictures`, and add new ones,
- that is also true for files and folders that one of them creates **tomorrow**,
- everybody else on the machine can read the catalogue, but not change it,
- the contents of the files are the same as before.

## Hint 1

Look at the list with `ls -l`: who is the owner of each file, which group does it belong to, and what
may that group do? Then try it as one of them, for example `sudo -iu noor touch /srv/catalogue/test`.

## Hint 2

Three steps: give everything to the group `catalogue`, give the group write permission, and make sure that
new files get this group by themselves. The last one is a permission of the **folders**, all of them:
`chmod g+s FOLDER`.

## Explanation

```sh
ls -l /srv/catalogue
```

```
-rw-rw-r-- 1 noor noor 37 … 'desk lamp.txt'
-rw-rw-r-- 1 kim  kim  28 …  mugs.txt
drwxr-xr-x 2 kim  kim  80 …  pictures
```

The group of each file may write, but it's the wrong group: each user has one of their own, with
nobody else in it. And only Kim may create or remove files in the folders.

```sh
sudo chgrp -R catalogue /srv/catalogue                    # everything belongs to the shared group
sudo chmod -R g+w /srv/catalogue                          # which may write
sudo find /srv/catalogue -type d -exec chmod g+s {} +     # and new files get it too
```

With the first two lines everything works, until somebody creates a new file. It gets the main
group of the person who creates it, `kim` or `noor`, and the mails start again. **`g+s`** (setgid) on a
folder changes that: new files get the group of the folder, and new folders in it get the setgid
permission too. `ls -l` shows it as an `s`: `drwxrwsr-x`. In numbers it is the `2` in front of `2775`.

It has to be set on every folder that exists already, `pictures` included. That's what
`find … -type d` is for.

New files also have to be writable for the group. Here they are, because Kim and Noor have
`umask 002` in their settings (`~/.profile`). With the usual `022`, new files would be read-only for the
group. That's also what you get with `sudo -u kim`, without the `i`: her settings aren't read then.

Usual mistakes:

- **`chmod -R 777`** works for Kim and Noor, and for every other user and program on the machine.
- **Changing the owner** back and forth. A file has one owner, and two people need it: that's what
  groups are for.
- **Making it private with `770`.** Then the web server, which is "everybody else", can't read it.

Somebody who has just been added to a group has to log in again before it counts. `id` shows the
groups of the current session.
