---
title: "fork: retry: Resource temporarily unavailable"
description: The shell can't start another program, because you have too many processes or no memory is left. How to look, and how to get out.
category: Running commands
keywords: ["fork: Cannot allocate memory", "bash: fork: retry: no child processes", "cannot fork", "fork failed", EAGAIN, "ulimit -u", "too many processes", "max user processes", "fork bomb", "unable to create native thread", "pthread_create failed"]
related: [commands/ps, commands/pkill, commands/free, errors/killed, guides/server-is-slow, commands/ulimit]
exercises: [endless-loop, runaway-service]
setup: |
  mkfifo -m 644 /srv/answer
  printf '#!/bin/sh\nread -r answer < /srv/answer\n' > check-stock.sh
  chmod 755 check-stock.sh
  su -s /bin/sh learner -c 'for i in $(seq 25); do ./check-stock.sh & done' < /dev/null > /dev/null 2>&1
---

## What it means

To run a program, the shell first makes a copy of itself. That is called a *fork*, and Linux refused it. The
command you typed never started. In this example, one single Bash gets a limit of one process, so it can't start
`ls`:

```run
timeout -s KILL 2 bash -c 'ulimit -u 1; ls; echo'
```

```output
bash: fork: retry: Resource temporarily unavailable
...
Killed
```

`retry` means that Bash waits and tries again. It does so for 15 seconds altogether, then gives up. (Here,
`timeout` ends it after two.)

The end of the message gives the reason:

| Message | Reason |
|---|---|
| `Resource temporarily unavailable` | Too many processes: yours, those of the service or container, or of the whole machine |
| `No child processes`, after `retry` | The same, in the words of older versions of Bash |
| `Cannot allocate memory` | Usually no memory left. Continue with [free memory](#no-memory-left) |

Other programs use other words for the same thing: `pthread_create failed`, or in Java
`unable to create native thread`.

## Who has so many processes?

On a machine that still works, this counts them for every user. `-L` counts the threads too, because the limit
does so:

```run
ps -eLo user= | sort | uniq -c | sort -rn
```

```output
...
     … learner
...
```

And these are your own, by name:

```run
ps -u "$USER" -o comm= | sort | uniq -c | sort -rn | head -n 1
```

```output
     25 check-stock.sh
```

25 times the same script is the usual picture. Something starts it again and again, and the old ones never
end: a cron job that hangs, a loop with `&`, a script that calls itself. Compare the number with the limit:

```run
ulimit -u
```

Look at one of them before you end them. `-o etime` shows how long it has been running, `args` the whole command:

```run
ps -C check-stock.sh -o pid,etime,args | head -n 2
```

```output
  PID     ELAPSED COMMAND
…:… /bin/sh ./check-stock.sh
```

```run
pkill check-stock.sh
sleep 1
pgrep -c check-stock.sh
```

```output
0
```

## When nothing starts any more

Then `ps` and `pkill` don't start either. The commands that are built into Bash still work, because they need no new
process: `echo`, `cd`, `kill`, `jobs`, `exit`.

First close other windows and programs. Each one you end makes room for a command. This lists your processes with the
shell alone:

```run
for dir in /proc/[0-9]*; do
  [ -O "$dir" ] && read -r name < "$dir/comm" && echo "${dir#/proc/} $name"
done
```

```output
… bash
```

`-O` keeps only what belongs to you. `kill 4711` then ends the one with this number.

If that isn't enough:

- **Trade the shell for a tool.** `exec top` turns this shell into `top`, without a new process. In `top`,
  <kbd>k</kbd> asks for a process ID to end. When you leave it, the terminal closes.
- **As root**, you often still get in, since the limit is per user. There, `pkill -u ada -f check-stock.sh` ends the
  processes of `ada`.

## No memory left

`fork: Cannot allocate memory` appears when Linux can't promise the memory for one more process. `available` is
the number to look at:

```run
free -m
```

```output
               total        used        free      shared  buff/cache   available
Mem: …
Swap: …
```

End what uses the most: `ps -eo pid,rss,args --sort=-rss | head` shows it. More about this is on the page
[Killed](/errors/killed/).

## Keep it from happening again

A cron job that runs every minute and sometimes takes longer needs two things: a time limit, and a lock, so that a second
copy doesn't start next to the first:

```sh
* * * * * flock -n /tmp/check-stock.lock timeout 50 /home/ada/check-stock.sh
```

In a script that starts jobs with `&`, start only a few at once, for example with `xargs -P 4`. See [Do several
things at once](/guides/parallel/).

If a program really needs more, raise the limit. For people who log in, that's a line such as `ada - nproc 8192` in
`/etc/security/limits.conf`. A service has `TasksMax=`, a Docker container `--pids-limit`.

## Usual mistakes

- **Typing the command again and again**, or opening more terminals. That needs even more processes.
- **Pasting `:(){ :|:& };:` from a web page.** It's a function that starts itself twice, without end, a "fork bomb". It
  brings a machine to a standstill if there is no limit. See [what a joke never does](/guides/fun-in-the-terminal/#what-a-joke-never-does).
- **Only ending the processes.** Find out who starts them: `crontab -l`, or `ps -o ppid= -p PID` for the parent.
