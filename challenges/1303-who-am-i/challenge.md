---
id: who-am-i
title: Who am I here?
module: users-permissions
concept: "Which user you are, and which groups you belong to"
introduces: [id]
reuses: [permissions, "ls -l"]
check: answer
answer_label: Group
expected_answer: contracts
---

## Story

Until last week, Tamar worked in the warehouse. Now she and Ngozi do the buying together. But the
computer still treats her differently: Ngozi opens a folder in `/srv`, and Tamar gets "Permission
denied" for the same one. "I'm supposed to be in the same groups as her", she writes. "So who am I
here?"

The administrator can put that right, but wants to know exactly which group is missing.

## Goal

Find the one group that Ngozi belongs to and Tamar doesn't. Enter its name.

- Their user names on this machine are `ngozi` and `tamar`.
- Every user also has a group of their own, with the same name as the user. That one doesn't count.

Ask the question about yourself first. Your own answer is short, and it shows you how to read theirs.

## Hint 1

`ls -l /srv` tells you which group each folder belongs to, but not who is in those groups. There is a
small command that tells you who somebody is for this machine: the user, and all their groups.

## Hint 2

The command is `id`. Alone, it's about you. With a user name behind it, it's about that user. All groups
are listed after `groups=`, each with its number and, in brackets, its name.

## Hint 3

```sh
id ngozi
id tamar
```

Go through Ngozi's groups one by one and look for each of them in Tamar's line. One isn't there.

## Explanation

**`id`** shows who somebody is for the machine:

```
uid=1000(learner) gid=1000(learner) groups=1000(learner)
```

| Part | What it is |
|---|---|
| `uid` | the user's number, with the name in brackets |
| `gid` | the **main group**: files you create belong to it |
| `groups` | all groups, the main one included |

Internally, Linux only works with the numbers. On most Linux systems, your main group has the same name
as you, and nobody else is in it. Every further group opens a door. `/srv/suppliers` belongs to the
group `contracts`, so Ngozi can go in and Tamar can't.

This is how the machine decides, each time you open a file. (Only `root`, the administrator, is let in
without these questions.)

1. Are you the owner? Then the first three letters of `ls -l` count.
2. If not, are you in the file's group? Then the middle three count.
3. If not, the last three count.

Only one of the three is ever used, the first that fits. So "Permission denied" nearly always means:
look at `ls -l`, then look at `id`, and compare.

`groups` prints only the names of the groups, which is easier to read: `groups ngozi`. And `whoami`
prints only your user name.

One thing causes a lot of confusion. `id` **without** a name shows the groups this terminal session has,
and it got them when you logged in. `id learner`, **with** a name, looks them up again. When somebody
has just added you to a group, the second already shows it, while the first doesn't, and you still get
"Permission denied". Log out and in again, and the two agree.
