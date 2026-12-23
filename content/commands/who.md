---
title: who
description: Lists the people who are logged in, where from, and since when.
category: Disk and system
keywords: [logged in users, who is on the server, active sessions, last login, users online, w command]
usage: who [OPTION]...
options:
  - flags: ["-b", "--boot"]
    text: Show when the system was started.
  - flags: ["-u", "--users"]
    text: Also show how long each session has been idle, and its process ID.
  - flags: ["-H", "--heading"]
    text: Print a line with the names of the columns.
  - flags: ["-q", "--count"]
    text: Show only the names and how many there are.
  - flags: ["-m"]
    text: Show only your own session, like "who am i".
related: [commands/whoami, commands/uptime, commands/ps, commands/ssh]
exercises: []
---

## Who is logged in?

```sh
who
```

```
ada      pts/0        2025-03-02 08:51 (203.0.113.25)
ben      pts/1        2025-03-02 09:12 (web02.example.com)
ada      pts/2        2025-03-02 09:30 (203.0.113.25)
```

Each line is one session: the user, the terminal, the start, and where they came from. Ada has two
windows open. On this practice machine the list is empty, because its login isn't recorded.

Look at it before you restart a server that others use.

## What are they doing?

`w` shows the same people with their last command and how long they've been idle, below a line with
the load:

```sh
w
```

```
 09:41:07 up 23 days,  1:12,  3 users,  load average: 0.08, 0.05, 0.01
USER     TTY      FROM             LOGIN@   IDLE   JCPU   PCPU WHAT
ada      pts/0    203.0.113.25     08:51    2:10   0.05s  0.05s -bash
ben      pts/1    web02.example.co 09:12    1.00s  0.21s  0.18s vim shop.conf
ada      pts/2    203.0.113.25     09:30   11:02   0.04s  0.04s -bash
```

## Earlier logins

`last` reads the history of logins and restarts, newest first. `last ada` shows one person's,
`sudo lastb` the failed attempts.

## When was the system started?

```run
who -b
```

```
         system boot  Feb  7 09:11
```

## Usual mistakes

- **`who` or `whoami`?** `whoami` prints the user you're working as now. `who` lists everybody's
  sessions, under the name they logged in with, even after `sudo` or `su`.
- **Taking an empty list as proof.** Only real logins are recorded. Programs, cron jobs and
  `ssh server command` don't appear. `ps aux` shows everything that runs.
- **Old sessions.** A connection that broke off can stay in the list for hours. `who -u` shows how long
  it's been idle; ending its process ID ends it.
