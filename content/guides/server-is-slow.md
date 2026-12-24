---
title: "The server is slow: what to check"
description: "A checklist for a slow Linux server: load, processor, memory, disk, network, in the order that finds the cause quickly."
category: Work on servers
keywords: [high load average, high cpu usage, performance troubleshooting, out of memory, swap, iowait, top, vmstat, slow linux]
related: [commands/top, commands/ps, commands/free, commands/uptime, guides/processes-and-signals, howto/was-my-server-hacked, guides/monitor-a-server, commands/iostat]
exercises: [who-is-hungry, runaway-service]
setup: |
  cat > recount.sh <<'EOF'
  #!/bin/bash
  while true; do :; done
  EOF
---

"Slow" can have four causes on the machine itself: not enough processor, memory, disk or network.
The first three commands tell you which one it is. Only then look for the program.

If the server hardly answers, restarting it is tempting. Take one minute first to save `top`,
`free -h` and `df -h` into a file. After the restart, the evidence is gone.

## 1. Is it the server at all?

Measure it from the server itself. A quick answer there means that the way to you is slow, or your
own computer:

```sh
curl -s -o /dev/null -w '%{http_code} in %{time_total} s\n' http://localhost/
```

If it's slow there too, go on. If one page is slow and the others aren't, the machine is fine: look
at that page, its database query and the log of the application.

## 2. The load

```run
uptime
nproc
```

```output
 … up …,  load average: …, …, …
1
```

The three numbers are averages over the last 1, 5 and 15 minutes. The load is the number of
processes that are running or want to, plus those waiting for a disk. Compare it with `nproc`, the
number of processors:

| Load on a machine with 4 processors | Means |
|---|---|
| 1 | Plenty of room |
| 4 | Busy, nothing waits yet |
| 20 | Five times more to do than it can manage |

The first number larger than the last: it's getting worse. The other way round: it's over, look into
the logs.

## 3. What is it waiting for?

`vmstat 1 5` prints a line each second. Ignore the first line, which is an average since the start:

```run
vmstat 1 2
```

```output
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
...
```

| Column | High means | Go to |
|---|---|---|
| `us`, `sy` | Programs, the kernel are calculating | [Processor](#4-processor) |
| `si`, `so` | Memory is short, the machine swaps | [Memory](#5-memory) |
| `wa`, `b` | Waiting for the disk | [Disk](#6-disk) |
| `st` | A virtual machine: others on the same hardware take the time | Your provider |
| `id` near 100 | Nothing to do | [Something else](#7-nothing-of-this) |

`top` shows the same numbers in the line that begins with `%Cpu(s)`.

## 4. Processor

Here's a script that got stuck in a loop:

```run
bash recount.sh &
sleep 2
ps -eo pid,user,%cpu,etime,args --sort=-%cpu | grep -m 1 recount
```

```output
[1] …
… learner  … bash recount.sh
```

`etime` is how long it has been running. A process at 100% for three days is usually a mistake. One
that started a minute ago may be doing its job.

The percentage in `ps` is an average since the program was started. One that was quiet for days and
went wild ten minutes ago still shows a small number there. `top` shows the last few seconds. In it,
press `P` to sort by processor, `M` by memory, `c` to see whole command lines, `q` to leave.

What to do with it:

- **It shouldn't run:** `kill PID`, and find out who starts it.
- **It should, but not now:** `renice -n 19 -p PID` puts it behind the others.
- **It's the website, and there are many visitors:** look into the access log. Is it people, or [one
  address with thousands of requests](/guides/one-liners/#logs)?

```run
kill $!
sleep 1
```

```output
[1]+  Terminated              bash recount.sh
```

## 5. Memory

```run
free -h
```

```output
               total        used        free      shared  buff/cache   available
Mem:            …
Swap:           …
```

Look at **available**, not at `free`. Linux uses spare memory to remember files, and gives it back
when a program needs it. A small number under `free` is normal.

If `available` is close to zero and `si` and `so` in `vmstat` aren't, the machine moves memory to
the disk and back. Everything gets slow at once. The largest users:

```run
ps -eo rss,pid,user,comm --sort=-rss | head -n 4
```

```output
  RSS   PID USER     COMMAND
...
```

`RSS` is in kilobytes. Restarting the largest service helps for the moment. If it grows again over
days, it has a leak.

When there's nothing left, the kernel kills a process. It writes that down:

```sh
sudo dmesg -T | grep -i 'out of memory'
sudo journalctl -k --since yesterday | grep -i 'out of memory'
```

A database or an application that "restarted by itself" was often its victim.

## 6. Disk

A high `wa`, or processes in the state `D`, mean waiting for the disk ([more about `iostat`](/commands/iostat/)):

```sh
ps -eo pid,stat,args | awk '$2 ~ /^D/'
iostat -x 1 3          # package sysstat: %util close to 100 is a busy disk
sudo iotop -o          # package iotop: which program reads and writes
```

Usual reasons: a backup running in the daytime, a database query without an index, a log that writes
every trifle, [a failing disk](/howto/is-the-disk-failing/). For the last one, look for `I/O error` in `sudo dmesg -T`.

Check the space as well. A [full disk](/guides/disk-full/) makes many programs slow before it makes
them stop:

```run
df -h /
```

```output
Filesystem      Size  Used Avail Use% Mounted on
rootfs           … /
```

## 7. Nothing of this

The processor is idle, memory is free, the disk is quiet, and it's still slow. Then the program
waits for something else:

- **Another server.** A database, a payment service, a name server that doesn't answer. Measure it
  from here: `time getent hosts db01`, `curl -w '%{time_total}\n' …`.
- **A limit in its settings.** All workers of the web server or all connections to the database are
  taken, and the rest queue up. `ss -s` counts connections, and the error log often says it.
- **A lock.** Two programs wait for each other. Databases can list what is waiting for what.

`sudo strace -f -p PID` shows what a process is doing right now. If it always stops at the same
line, that's what it waits for. Use it briefly: it slows the process down.

## 8. When did it begin?

Everything gets easier once you know the time. Compare with what happened then:

- `last reboot`, `sudo journalctl --since '09:50' --until '10:10'`
- Updates: `/var/log/apt/history.log`, `dnf history`
- The last new version of the application
- Jobs that start at that time: `crontab -l`, `ls /etc/cron.d`, `systemctl list-timers`

[`sar`](/commands/iostat/), if the package `sysstat` collects data, shows load, memory and disk of the past days:
`sar -u`, `sar -r`, `sar -d`.

## Quick help, then the real one

| Now | Later |
|---|---|
| Restart the service that uses everything | Find out why it does |
| Block the address that floods you | Set a limit in the web server |
| Move the backup to the night | Give it `nice` and `ionice` |
| Stop the runaway job | Give it a `timeout` and a lock |

Write down what you saw and what helped. The next time, you'll begin at the right line.
