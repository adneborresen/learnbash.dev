---
title: nice
description: Starts a command with a lower priority, so that it doesn't slow down everything else.
category: Processes
keywords: [priority, renice, slow down a program, cpu priority, background work, niceness]
usage: nice [-n NUM] COMMAND [ARGUMENT]...
options:
  - flags: ["-n", "--adjustment"]
    arg: NUM
    text: Add this number to the niceness, 10 if you don't say. Higher means less important; 19 is the most.
related: [commands/top, commands/ps, commands/nohup, commands/crontab, guides/server-is-slow]
exercises: []
setup: |
  cat > report.sh <<'EOF'
  #!/bin/bash
  sleep 60
  echo "report finished"
  EOF
  chmod +x report.sh
---

## Start heavy work politely

```run
nice -n 15 ./report.sh &
ps -o ni,cmd -p $!
```

```output
[1] …
 NI CMD
 15 /bin/bash ./report.sh
```

Every process has a **niceness** from -20 to 19. The nicer it is to others, the less processor time it gets
when several want it at once. Normal is 0.

A nice process isn't slowed down when the processor has nothing else to do. It only steps back when somebody
else needs it. That makes `nice` a good habit for backups, reports and compressing files on a server that has
visitors:

```sh
nice -n 19 tar -czf backup.tar.gz /srv/shop
```

`nice` alone prints the current value. A command inherits it from the shell that starts it:

```run
nice
nice -n 10 bash -c 'nice'
```

```output
0
10
```

## Change a running process

`renice` takes the new value and the process ID:

```run
renice -n 19 -p $!
kill $!; sleep 1
```

```output
… (process ID) old priority 15, new priority 19
[1]+  Terminated              nice -n 15 ./report.sh
```

Here `-n` is the new value itself; for `nice`, it's added to the current one. (On a Mac, `renice -n` adds as
well.)

## Only root can be less nice

You may lower the priority of your own processes, but not raise it, not even back to where it was:

```run
nice -n -5 echo "it runs anyway"
```

```output
nice: cannot set niceness: Permission denied
it runs anyway
```

The niceness stays as it was. As an administrator, use `sudo nice -n -5 COMMAND`.

## The disk is the problem, not the processor

`nice` is about processor time. For a command that reads and writes a lot, add `ionice`, which does the same
for the disk:

```sh
ionice -c 3 nice -n 19 rsync -a /srv/shop/ /backup/shop/
```

`-c 3` means: only when nobody else uses the disk. Whether it has an effect depends on how the disk is managed
by the system.

## Usual mistakes

- **`nice -10 COMMAND` means *plus* 10**, an old way to write `-n 10`. Minus 10 would be `-n -10`.
- **Expecting a limit.** `nice` doesn't keep a program below 50 %. When the machine is otherwise idle, it
  still uses everything.
- **`nice` in front of a pipeline** only counts for the first command. Use `nice bash -c 'cmd1 | cmd2'`.
