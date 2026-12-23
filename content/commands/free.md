---
title: free
description: Shows how much memory is used and how much is available for programs.
category: Disk and system
keywords: [memory usage, ram, free memory, available memory, swap, out of memory, check ram, ram usage]
usage: free [OPTION]...
options:
  - flags: ["-h", "--human"]
    text: Show sizes in units such as Mi and Gi.
  - flags: ["-m", "--mebi"]
    text: Show all sizes in mebibytes, without a unit.
  - flags: ["-g", "--gibi"]
    text: Show all sizes in whole gibibytes, rounded down.
  - flags: ["-s", "--seconds"]
    arg: NUMBER
    text: Show it again every so many seconds, until you press Ctrl+C.
  - flags: ["-c", "--count"]
    arg: NUMBER
    text: Together with -s, stop after showing it this many times.
  - flags: ["-t", "--total"]
    text: Add a line with memory and swap together.
  - flags: ["-w", "--wide"]
    text: Show buffers and cache in separate columns.
related: [commands/top, commands/ps, commands/uptime, commands/df, guides/server-is-slow]
exercises: []
---

## How much memory is left?

```run
free -h
```

On a web server with 8 GB the answer looks like this:

```
               total        used        free      shared  buff/cache   available
Mem:           7.7Gi       3.1Gi       312Mi       140Mi       4.6Gi       4.6Gi
Swap:          2.0Gi        12Mi       2.0Gi
```

Look at **available**: that's how much programs can still get. Here it's 4.6 GB, so all is well.

## Why "free" is always small

Linux uses idle memory to keep copies of files it has read, because reading them again from there is
much faster. That's the column `buff/cache`. When a program needs memory, most of this is given up at
once. A small number under `free` is normal and good.

| Column | Meaning |
|---|---|
| `total` | all the memory the system can use |
| `used` | taken by programs and the system |
| `free` | used by nothing at all |
| `shared` | mostly files kept in memory (`tmpfs`) |
| `buff/cache` | copies of files, given up when needed |
| `available` | what new programs can get without swapping |

## Swap

Swap is disk space used when memory runs short. A little in use is harmless. If it's full, or if it
grows while `available` is close to zero, the machine becomes very slow, and in the end Linux stops a
program to save the rest. `sudo dmesg | grep -i 'out of memory'` shows whether that has happened.

This practice machine has no swap:

```run
free | grep Swap
```

```output
Swap:              0           0           0
```

## Who uses it?

`free` only shows the total. The programs with the most memory:

```sh
ps aux --sort=-%mem | head -n 6
```

## Watch it, or use it in a script

`free -h -s 5` shows it every five seconds. In a script, take the last column of the second line, in
mebibytes:

```run
available=$(free -m | awk '/^Mem:/ { print $NF }')
if (( available > 10 )); then echo "enough memory"; fi
```

```output
enough memory
```

## Usual mistakes

- **Reading `free` instead of `available`**, and buying memory that isn't needed.
- **`free -g` shows 0.** It rounds down to whole gibibytes. Use `-h` or `-m`.
- **In a container** you see the memory of the whole machine, not the container's own limit.
- **macOS has no `free`.** Use `vm_stat`, or the Activity Monitor.
