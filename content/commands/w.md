---
title: w
description: Shows who is logged in and what they are doing, how long they have been idle, and how busy the machine is.
category: Permissions and users
keywords: [who is logged in, logged in users, what are users doing, idle time, load average, active sessions, "JCPU PCPU"]
usage: w [OPTION]... [USER]
options:
  - flags: ["-h", "--no-header"]
    text: Leave out the first two lines.
  - flags: ["-s", "--short"]
    text: Leave out the login time and the processor times.
  - flags: ["-f", "--from"]
    text: Switch the column FROM on, or off on systems that show it anyway.
  - flags: ["-i", "--ip-addr"]
    text: Show IP addresses instead of host names.
  - flags: ["-p", "--pids"]
    text: Also show the process IDs.
related: [commands/who, commands/last, commands/uptime, commands/top, guides/server-is-slow]
exercises: []
---

## Who is here, and what are they doing?

```run
w
```

Nobody is listed on this practice machine, because its login isn't recorded. On a server:

```
 11:26:40 up 23 days,  2:57,  3 users,  load average: 1.94, 1.21, 0.48
USER     TTY      FROM             LOGIN@   IDLE   JCPU   PCPU WHAT
ada      pts/0    203.0.113.25     08:51    2:10m  0.05s  0.05s -bash
ben      pts/1    198.51.100.7     09:12    3:45   3:41   3:40  gzip -9 access.log
carla    pts/2    203.0.113.40     Fri14   44:10m  0.09s  0.06s vim shop.conf
```

The first line is that of [`uptime`](/commands/uptime/): the time, how long the system has been running, the number of sessions,
and the load. It has been rising for a few minutes, and Ben's `gzip` is the likely reason.

## Read the columns

| Column | Meaning |
|---|---|
| `TTY` | the terminal, such as `pts/0`; `tty1` is the screen of the machine itself |
| `FROM` | the address they came from |
| `LOGIN@` | since when: `08:51` today, `Fri14` on Friday between 14:00 and 15:00 |
| `IDLE` | how long nothing has been typed |
| `JCPU` | processor time of everything that runs in this terminal |
| `PCPU` | processor time of the command in the last column |
| `WHAT` | the command; `-bash` means that the shell is waiting |

Look twice at the times. `0.05s` are seconds, `3:45` are minutes and seconds, and `2:10m` are **hours and minutes**. So Ada
hasn't typed anything for over two hours. From two days on, you see `2days`.

`w ada` shows only Ada's sessions. On this machine and on some others, the addresses only appear with `w -f`.

## Before you restart a server

Carla has had a file open since Friday. Ask before you restart, or send a message to every terminal:

```sh
sudo wall "Restart at 12:00. Please save your work."
```

To end one forgotten session, use the terminal from the second column. Look first at what's running there, because unsaved work
is lost:

```sh
ps -t pts/2
sudo pkill -HUP -t pts/2
```

## In scripts

Without the two header lines, there's one line per session. This checks that nobody is logged in any more:

```run
if [[ -z $(w -h) ]]; then echo "nobody is logged in"; fi
```

```output
nobody is logged in
```

## Usual mistakes

- **Three users aren't always three people.** Somebody who has logged in twice over SSH counts twice.
  `w -h | awk '{ print $1 }' | sort -u` lists the names once.
- **The command does more than `w` shows.** It names only one process per terminal. `ps -t pts/1` lists all of them.
- **Looking here for the program that slows the machine down.** Services, cron jobs and `ssh server command` have no terminal
  and don't appear. [`top`](/commands/top/) shows everything.
- **`w` or [`who`](/commands/who/)?** `who` only lists the sessions, without what they do. For earlier logins there's
  [`last`](/commands/last/).
