---
title: vmstat
description: "Shows what a machine is busy with, in one line per second: processor, memory, swap and disk."
category: Disk and system
keywords: [iowait, swapping, cpu usage over time, server slow, context switches, steal time, system statistics, monitor performance, si so]
usage: vmstat [OPTION]... [SECONDS [COUNT]]
options:
  - flags: ["-y", "--no-first"]
    text: Leave out the first line, which is an average since the machine was started.
  - flags: ["-S", "--unit"]
    arg: UNIT
    text: Show the memory columns in this unit, such as M for mebibytes.
  - flags: ["-w", "--wide"]
    text: Use wider columns, for machines with a lot of memory.
  - flags: ["-t", "--timestamp"]
    text: Add the date and time to each line.
  - flags: ["-n", "--one-header"]
    text: Print the heading only once, for logs.
  - flags: ["-a", "--active"]
    text: Show active and inactive memory instead of buffers and cache.
  - flags: ["-s", "--stats"]
    text: Print memory figures and counters since the start as a list, once.
  - flags: ["-d", "--disk"]
    text: Show how much was read and written on each disk since the start.
related: [guides/server-is-slow, commands/top, commands/free, commands/uptime, commands/nproc, commands/iostat]
exercises: []
---

## One line per second

The first number is the pause in seconds, the second how many lines you want. Without the second, it goes
on until you press Ctrl+C.

```run
vmstat 1 3
```

```output
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
...
```

**Ignore the first line.** Its percentages and rates are averages since the machine was started. The others
each describe the last second. `-y` leaves the first one out.

## Where to look

Six columns are enough to begin with:

| Column | Meaning | A problem when |
|---|---|---|
| `r` | processes that are running or want to | it stays above the number of [processors](/commands/nproc/) |
| `b` | processes waiting for the disk | it stays above 0 |
| `si`, `so` | memory fetched from swap, and moved to it, per second | both stay above 0 |
| `id` | the processor has nothing to do, in percent | it stays near 0 |
| `wa` | it has nothing to do because the disk isn't ready, in percent | it's often above 20 or so |

A single high number means nothing. Watch ten lines or more.

The rest: `swpd`, `free`, `buff` and `cache` are memory in KiB ([`free -h`](/commands/free/) is easier to
read). `bi` and `bo` are KiB per second read from and written to disks. `in` and `cs` count interrupts and
how often the processor changes from one process to another. `us` is the time spent in programs, `sy` in the
kernel. `st` is time that a virtual machine didn't get, because others on the same hardware had it. `gu`,
missing in older versions, is time spent on virtual machines of its own.

## Three kinds of slow

These lines are from a server with 2 processors.

**Too much to calculate.** Nine processes want to run, `id` is 0, and nobody waits for a disk:

```
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 9  0  28500 1287328   5348  64316    0    0     0     0 1163  647 87 13  0  0  0  0
```

`top` shows which program it is.

**Not enough memory.** `si` and `so` show that the machine keeps moving memory to the disk and back. That
makes the disk busy too, so `b` and `wa` go up as well, but they aren't the cause:

```
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 1  1 566828  73012   1044  57536 17240 17688 17240 17688 2002 1080  1 13 51 35  0  0
```

**A slow or busy disk.** `b` and `wa` are high, but nothing is swapped. [`iostat`](/commands/iostat/) says which disk. Often it's a backup or a database:

```
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 0  4  33580 1279948   1180  58256    0    0     0 19456  158   74  0  3  0 97  0  0
```

What to do in each case is in [The server is slow: what to check](/guides/server-is-slow/).

## See it happen

Here a script keeps the only processor busy. Compare `r`, `us` and `id` with the lines above:

```run
bash -c 'while true; do :; done' &
vmstat -y 1 2
kill $!; sleep 1
```

```output
[1] …
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
...
```

## Write it down for later

A line per minute shows tomorrow what happened at night. `-t` adds the time, `-n` prints the heading only
once:

```sh
nohup vmstat -n -t 60 > vmstat.log &
```

In a script, count the columns: `id` is the 15th, `wa` the 16th.

```run
idle=$(vmstat -y 1 1 | awk 'END { print $15 }')
if (( idle > 10 )); then echo "the processor has time left"; fi
```

```output
the processor has time left
```

## Usual mistakes

- **Judging by `vmstat` without numbers.** It then prints only the average since the start, which hides
  everything that's going on now.
- **Taking a small `free` for a problem.** Linux uses spare memory for the cache. Look at `si` and `so`.
- **Taking a large `swpd` for a problem.** It's memory that was moved out at some time and isn't needed.
  Only movement counts.
- **Ignoring `wa` on a machine with many processors.** One process waiting for the disk is at most 6% on
  16 processors. Look at `b` as well.
- **"vmstat: command not found"** in a container or on a small system: it's in the package `procps`
  (`procps-ng` on Fedora and Red Hat).
- **On a Mac**, the command is `vm_stat`, and it shows something else.
