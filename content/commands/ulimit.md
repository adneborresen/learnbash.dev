---
title: ulimit
description: "Shows and sets the limits of the shell and the programs it starts: open files, processes, memory, computing time, file size."
category: Shell built-ins
keywords: [ulimit -n, ulimit unlimited, limits.conf, LimitNOFILE, open files limit, prlimit, soft limit, hard limit, core dump size, limit memory, cpu time limit, max user processes]
usage: ulimit [-SH] [-a | -LETTER [LIMIT]]
options:
  - flags: ["-a"]
    text: Show all limits, with their units and the letter for each.
  - flags: ["-n"]
    text: How many files and connections a program may have open at the same time.
  - flags: ["-u"]
    text: How many processes the user may have, in all sessions together.
  - flags: ["-c"]
    text: How large a core file may be, the copy of its memory that a crashed program leaves behind. 0 means none.
  - flags: ["-f"]
    text: How large a file may become that a program writes, in KB.
  - flags: ["-v"]
    text: How much memory a program may ask for, in KB.
  - flags: ["-t"]
    text: How many seconds of computing time a program may use. Waiting doesn't count.
  - flags: ["-S"]
    text: Show or set the soft limit, the one that counts now.
  - flags: ["-H"]
    text: Show or set the hard limit, the highest value the soft one may be raised to.
related: [errors/too-many-open-files, errors/cannot-fork, commands/timeout, commands/nice, errors/killed, guides/run-a-script-as-a-service, commands/umask]
exercises: [endless-loop]
---

## Look at the limits

Linux gives every program limits, so that one of them can't take the whole machine. `ulimit` with a letter shows one limit, here how many
files a program may have open. `-a` shows all of them, with the letter for each:

```run
ulimit -n
ulimit -a | grep -E 'core|file size|open|cpu|proc|virtual'
```

```output
1024
core file size              (blocks, -c) 0
file size                   (blocks, -f) unlimited
open files                          (-n) 1024
cpu time                   (seconds, -t) unlimited
max user processes                  (-u) …
virtual memory              (kbytes, -v) unlimited
```

The limits belong to the shell, and every program that you start from it inherits them. Other terminals and running programs don't change.

## For one command only

A new limit stays until the shell ends. Put it into parentheses, and it ends with them: they start a [subshell](/syntax/subshell/).
Here, `yes` would write the same line without end, but its file can't grow beyond 100 KB:

```run
(ulimit -f 100; yes "order 1041 paid" > orders.log); echo "status $?"
ls -lh orders.log
```

```output
status 153
-rw-r--r-- 1 learner learner 100K … orders.log
```

A [status](/syntax/exit-status/) above 128 means that the system ended the program. `-t` does that after so many seconds of computing time.
`-v` limits the memory, and the program says in its own words that it gets no more:

```run
(ulimit -t 1; while :; do :; done); echo "status $?"
(ulimit -v 50000; awk 'BEGIN { while (1) s = s "lamp " s }')
```

```output
Killed
status 137
awk: …: Out of memory
```

A program that only waits uses no computing time. To limit the time on the clock, use [`timeout`](/commands/timeout/).

## Soft and hard

Every limit has two values. The **soft** one counts. The **hard** one says how far you may raise the soft one:

```run
ulimit -Sn
ulimit -Hn
ulimit -n 5000
```

```output
1024
4096
-bash: ulimit: open files: cannot modify limit: Operation not permitted
```

`ulimit -Sn 4096` would work. Without `-S`, `ulimit` sets both values, and that's a trap: after `ulimit -n 500` the hard limit is 500 too, and
only root can raise it again. With `ulimit -Sn 500`, the way back stays open.

## The limits of a running program

They are in `/proc`, under the process ID. `$!` is the ID of the last program that you started with `&`:

```run
sleep 100 &
grep -E 'Limit|open files' /proc/$!/limits
kill $!; sleep 1
```

```output
[1] …
Limit                     Soft Limit           Hard Limit           Units     
Max open files            1024                 4096                 files     
[1]+  Terminated              sleep 100
```

This also works for programs of other users. `prlimit` changes the limits of a running program, until its next restart. It isn't on this
practice machine. This is from an Ubuntu server, where 3543 was the ID of a service:

```
$ sudo prlimit --pid 3543 --nofile=8192:65536
$ sudo prlimit --pid 3543 --nofile
RESOURCE DESCRIPTION              SOFT  HARD UNITS
NOFILE   max number of open files 8192 65536 files
```

## For good

**A service of systemd** has its limits in its own settings. `sudo systemctl edit shop` opens a file for them. Between the two comments at the
top, write `[Service]` and, on the line below, `LimitNOFILE=65536`. Then run `sudo systemctl restart shop`.

**People who log in** get theirs from `/etc/security/limits.conf`, or from a file ending in `.conf` in `/etc/security/limits.d`. They count from
the next login, on Ubuntu also for cron jobs. **Keep your connection open, and try a second login.** On Rocky Linux, a relative of Red Hat, a
limit that the system can't set locks the user out: `cannot open session: Permission denied`. For `nofile`, the open files, the highest
possible value is in `/proc/sys/fs/nr_open`.

```
ada   soft   nofile   4096
ada   hard   nofile   65536
```

## Usual mistakes

- **Changing `limits.conf` for a service.** Nothing happens, because a service doesn't log in. It needs `LimitNOFILE=`.
- **`sudo ulimit -n 65536`** says `sudo: ulimit: command not found`. `ulimit` is part of the shell, not a program. Start a shell as root:
  `sudo bash -c 'ulimit -n 65536; ./import.sh'`. The script then runs as root as well.
- **`ulimit` without a letter** shows the limit for the size of files, usually `unlimited`. It doesn't mean that there are no limits.
- **Other units in `sh`.** For `-f`, Bash counts in KB, and `sh` in blocks of 512 bytes. The same number allows half as much.
- **Raising a limit without looking first.** Often a program forgets to [close its files](/errors/too-many-open-files/), or
  [too many processes](/errors/cannot-fork/) are left over. Then a higher limit only delays the message.
