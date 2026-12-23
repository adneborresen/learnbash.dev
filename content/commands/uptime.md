---
title: uptime
description: Shows how long the system has been running and how busy it has been in the last 15 minutes.
category: Disk and system
keywords: [load average, how long running, last reboot, server load, cpu load, when was it restarted]
usage: uptime [OPTION]
options:
  - flags: ["-p", "--pretty"]
    text: Show only how long the system has been running, in words.
  - flags: ["-s", "--since"]
    text: Show the date and time when the system was started.
related: [commands/top, commands/free, commands/who, commands/shutdown, guides/server-is-slow]
exercises: []
---

## How long, and how busy?

```run
uptime
```

On a server that has been running for a while:

```
 14:02:11 up 23 days,  4:51,  2 users,  load average: 0.42, 1.37, 3.90
```

That's the time now, how long the system has been up, how many people are logged in, and the load.

## Read the load

The three numbers are averages over the last 1, 5 and 15 minutes: how many processes were running,
waiting for a processor, or waiting for a disk. Read them from right to left. Here the load was 3.90
and has fallen to 0.42, so whatever it was is over.

Whether a load is high depends on the number of processors:

```run
nproc
```

```output
1
```

With 1 processor, a load of 1 means fully busy, and 4 means that three processes are always waiting.
With 8 processors, 4 is half busy.

A high load with idle processors usually means waiting for a slow disk or network drive. `top` shows
both.

## When was it restarted?

```run
uptime -s
uptime -p
```

For the server above:

```
2025-02-07 09:11:05
up 3 weeks, 2 days, 4 hours, 51 minutes
```

`-s` gives the date and time of the start, `-p` the duration in words. Useful when a service
"suddenly" behaves differently: perhaps the machine was restarted last night.

## In scripts

The numbers are easier to read from `/proc/loadavg`, without cutting up a sentence:

```run
read -r one five fifteen rest < /proc/loadavg
if [[ $one == *.* ]]; then echo "the last minute was measured"; fi
```

```output
the last minute was measured
```

To compare them, remember that Bash only calculates with whole numbers: `${one%.*}` drops the part
after the dot.

## Usual mistakes

- **Alarm at any load above 1.** Divide it by the number from `nproc` first.
- **Being proud of 900 days.** Kernel updates only take effect after a restart, unless they're patched
  in while running.
- **In a container**, `uptime` shows the machine underneath, not when the container was started.
