---
id: shared-project
title: "Review: a shared project"
module: users-permissions
concept: "Review: accounts, groups, permissions and files that stay shared"
introduces: []
reuses: [sudo, id, useradd, usermod, chown, chmod octal, folder permissions, setgid, umask, sudo -u, find -exec]
check: state
---

## Story

In March, the shop has a stand at the spring fair in Ghent. Lucia, Tomasz and Nadia prepare it together,
in the folder `/srv/fair`. The files come from three different places, and at the moment nobody can work
with all of them. For Nadia, today is the first day in the shop.

There is a group `fair` already, with Lucia in it. In the folder is also a small script, `new-note.sh`,
for leaving the others a note. It writes the text to a file in `notes`, or adds it if the file exists:

```sh
/srv/fair/new-note.sh hall "The hall opens at 7."
```

## Goal

You can use `sudo`. At the end, this is true:

1. **The people.** Nadia has an account: user name `nadia`, home folder `/home/nadia`, shell
   `/bin/bash`. The group `fair` has the members `lucia`, `tomasz` and `nadia`. Nobody has lost another
   group.
2. **What is there.** Everything in `/srv/fair`, the folder itself included, belongs to the group
   `fair`. Its members can read and change every file, and add and delete files in every folder. Nobody
   else gets into `/srv/fair`.
3. **What will be there.** Whatever anybody creates in `/srv/fair` or in one of its folders belongs to
   the group `fair` by itself.
4. **The notes.** A note that one of the three leaves with `new-note.sh` can be continued by the others
   with `new-note.sh`, whoever wrote it first. The script otherwise does the same as before, and all
   three can run it.

The contents of the files stay as they are. Only the script needs a change inside.

## Hint 1

Go through the four points in this order. For each, look at how things are before you change them: who
is in which group, and what do owner, group and permissions say, also in the folders inside? Remember
that files and folders need different permissions, and that the script is a file that gets run.

## Hint 2

What you repair today doesn't last by itself. New files get their group from one place and their
permissions from another. The first can be arranged once for each folder. The second depends on who
creates the file, unless the script decides it.

## Hint 3

The surest check is to do what the three will do, as those users. Let Nadia leave a note, and let Tomasz
add to it. Then look at the new file: whose is it, which group does it have, and may that group write?
An outsider, such as yourself, shouldn't even be able to list the folder. And look at Tomasz's groups
once more.

## Explanation

Sharing files in a team always comes down to the same questions, and each has its own tool:

| Question | Answer here |
|---|---|
| Who belongs to the team? | a group: `usermod -aG fair tomasz` |
| Whose are the files? | the group's: `chown -R :fair /srv/fair` |
| What may the team do? | everything: `770` for folders, `660` for files |
| What may others do? | nothing: the last digit is 0 |
| Which group do new files get? | the folder's, with `g+s` on **every** folder |
| Which permissions do new files get? | what the `umask` leaves |

The last two are easily mistaken for each other. Setgid takes care of the group, but a new file is still
`-rw-r--r--` with the usual umask of 022. Then Tomasz sees Nadia's note, belongs to the right group, and
may not change it. `umask 007` in the script takes nothing from the group and everything from the
others, so the notes become `-rw-rw----`.

That works for the script. When the three create files with other programs, their own umask counts. So
teams that share a lot put `umask 007` or `umask 002` into the `.bashrc` of every member.

Folders and files need different numbers. `find` keeps them apart:

```sh
sudo find /srv/fair -type d -exec chmod 2770 {} +
sudo find /srv/fair -type f -exec chmod 660 {} +
```

The script is the one file that needs its `x` back afterwards: `chmod 770`. With `chmod -R 770` in one
go, every note would become a "program". That wouldn't stop anybody from working, but it's untidy, and
some day somebody runs `budget.txt`.

It was worth testing as Nadia and as Tomasz. Root can do everything, so a test with plain `sudo` always
looks good. And you, as `learner`, are the outsider here: for you, "Permission denied" is the right
answer.
