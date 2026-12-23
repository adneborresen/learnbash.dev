---
title: nproc
description: Prints how many processors a program can use. lscpu shows which kind they are, with cores and threads.
category: Disk and system
keywords: [number of cores, cpu count, how many processors, lscpu, cpu info, cpu model, threads per core, /proc/cpuinfo, parallel jobs]
usage: nproc [OPTION]...
options:
  - flags: ["--all"]
    text: Count all processors of the machine, even those that this process may not use.
  - flags: ["--ignore"]
    arg: NUM
    text: Print this many fewer, but at least 1, to leave some for other work.
related: [guides/parallel, commands/uptime, commands/xargs, commands/top, guides/server-is-slow]
exercises: []
setup: |
  mkdir -p photos
  for i in 1 2 3 4; do head -c 20000 /dev/zero > "photos/lamp-$i.raw"; done
---

## How many processors?

```run
nproc
```

```output
1
```

This practice machine has one. A laptop often shows 8 to 16, a small server 2 to 4.

The number tells you how many programs can really calculate at the same time. That's what the load in
[`uptime`](/commands/uptime/) is compared with: 4 is much for one processor and little for sixteen.

## As many jobs as processors

This is the usual reason to ask in a script. `xargs -P` runs that many programs at a time, here `gzip`:

```run
find photos -name '*.raw' -print0 | xargs -0 -n 1 -P "$(nproc)" gzip
ls photos
```

```output
lamp-1.raw.gz  lamp-2.raw.gz  lamp-3.raw.gz  lamp-4.raw.gz
```

Programs that can do it themselves take the number as an option. Some count by themselves: for `xz`, 0 means
all processors.

```sh
make -j "$(nproc)"
xz -T 0 backup.tar
```

On a server that has other work to do, leave one free. `--ignore` never goes below 1:

```run
nproc --ignore=1
```

```output
1
```

For jobs that mostly wait, such as downloads, the number of processors doesn't matter: you can run more
of them. See [Do several things at once](/guides/parallel/).

## Which processor is it?

`lscpu` shows the model and how the number comes about. It's on nearly every Linux, but not on this
machine:

```sh
lscpu | grep -E 'Model name|Thread|Core|Socket|^CPU\(s\)'
```

```
CPU(s):                                  8
Model name:                              Intel(R) Core(TM) i7-8565U CPU @ 1.80GHz
Thread(s) per core:                      2
Core(s) per socket:                      4
Socket(s):                               1
```

One chip (*socket*) with 4 cores, each of which can work on 2 things at once: 1 × 4 × 2 = 8. Two threads of
the same core share its parts. So 8 heavy jobs are usually faster than 4, but far from twice as fast.

`lscpu` alone also shows the architecture, such as `x86_64` or `aarch64`, the size of the caches, and
whether the machine is a virtual one.

Without `lscpu`, the kernel's own list has the most important part:

```run
grep 'model name' /proc/cpuinfo | sort | uniq -c
```

```output
      1 model name	: …
```

It has one line per processor. On ARM machines, such as a Raspberry Pi, this line is often missing.

## Limits

`nproc` counts what this process may use. That can be less than the machine has, if somebody limited it to
certain processors, for example with `taskset` or `docker run --cpuset-cpus`. `nproc --all` counts the rest
as well.

`docker run --cpus 2` is another kind of limit: the container may use all processors, but only for a part of
the time. `nproc` takes that into account since version 9.8 of coreutils, from 2025. Older ones, as on
Debian 13 and Ubuntu 24.04, show all processors of the host, and a build in such a container starts far too
many jobs. Then set the number yourself: `make -j 2`.

## Usual mistakes

- **Always running `nproc` jobs.** Each needs memory too. If the machine begins to swap, fewer are faster.
- **`make -j` without a number** starts everything at once and can bring a machine to a standstill.
- **A strange answer.** `nproc` obeys the variable `OMP_NUM_THREADS`. If it's set, that number is printed.
- **On a Mac**, there's no `nproc`. `sysctl -n hw.ncpu` prints the number, and
  `getconf _NPROCESSORS_ONLN` works on both.
