---
title: groups
description: Lists the groups a user belongs to, which decide what shared files that user can reach.
category: Permissions and users
keywords: [list groups, which groups am I in, user groups, group membership, all groups]
usage: groups [USER]...
options: []
related: [commands/id, commands/usermod, commands/groupadd, commands/chgrp, guides/permissions]
exercises: [who-am-i, a-new-colleague]
setup: |
  allow_sudo
  groupadd shopteam
  groupadd accounts
  useradd -m -s /bin/bash ada
  usermod -aG shopteam ada
---

## Your groups

```run
groups
```

```output
learner
```

You are in one group here. On a work machine it's often a longer list, such as
`ada adm sudo shopteam`. The first is your main group: new files you create belong to it. The others
give you extra access, for example to a folder a team shares, or the right to use `sudo`.

## Another user's groups

```run
groups ada
```

```output
ada shopteam
```

GNU's version, used on most servers, puts the name in front: `ada : ada shopteam`. In a script
`id -Gn ada` is the safer choice, because it prints only the groups everywhere.

## Which groups exist, and who is in them?

`groups` can't answer that. `getent group` lists all groups; with a name it shows one:

```run
getent group shopteam
```

```output
shopteam:x:1001:ada
```

The fields are the name, an unused password field, the group's number and its members. People whose
*main* group it is aren't listed there, only the additional members.

## Join a group

`usermod -aG` adds a user to a group. Existing sessions don't notice:

```run
sudo usermod -aG accounts learner
groups
groups learner
```

```output
learner
learner accounts
```

`groups` without a name shows what this session was given at login. With a name, it reads the current
list. The new group counts after the next login.

## Usual mistakes

- **"I was added to the group and still get Permission denied."** Log out and in again; closing one
  window isn't always enough on a desktop. On most systems, `newgrp accounts` starts a shell that has the
  group already.
- **Losing groups.** `usermod -G accounts ada`, without `-a`, removes Ada from every other additional
  group. Check with `groups ada` before and after.
