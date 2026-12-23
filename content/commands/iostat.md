---
title: iostat
description: "Shows for each disk how much is read and written, and how long programs wait for it, so that you see whether the disk makes a machine slow."
category: Disk and system
keywords: [disk io linux, disk performance, slow disk, "%util 100", disk latency, iops, iotop, which process uses the disk, sysstat, sar, pidstat, iowait high]
usage: iostat [OPTION]... [DEVICE]... [SECONDS [COUNT]]
options:
  - flags: ["-x"]
    text: Show the extended statistics, with waiting times, queue and %util.
  - flags: ["-z"]
    text: Leave out disks on which nothing happened.
  - flags: ["-y"]
    text: Leave out the first report, which is an average since the machine was started.
  - flags: ["-d"]
    text: Show only the disks, without the line about the processor.
  - flags: ["-m"]
    text: Show megabytes per second instead of kilobytes.
  - flags: ["-h"]
    text: Print the numbers in a form that is good to read, such as 9.2M.
  - flags: ["-p"]
    arg: DEVICE
    text: Also show the partitions of this disk.
  - flags: ["-t"]
    text: Print the time before each report.
related: [guides/server-is-slow, commands/vmstat, commands/top, howto/is-the-disk-failing, commands/lsblk, guides/disk-full]
exercises: []
---

## Is the disk the bottleneck?

```sh
iostat -xz 1
```

This prints a report every second until you press Ctrl+C. `iostat` is in the package `sysstat`: `sudo apt install sysstat`, or `dnf`.

**Ignore the first report.** It's an average since the machine was started. The second one says what's happening now. Here four programs
write at the same time to `sdb`, a slow disk that manages 150 requests per second:

```
avg-cpu:  %user   %nice %system %iowait  %steal   %idle
           0.56    0.00   11.17   88.27    0.00    0.00

Device            r/s     rkB/s …     w/s     wkB/s … w_await wareq-sz … aqu-sz  %util
sdb              0.00      0.00 …  151.00   9664.00 …   25.24    64.00 …   3.81  86.70
```

And this is the same disk, before we slowed it down, with one program that writes ten times as much:

```
Device            r/s     rkB/s …     w/s     wkB/s … w_await wareq-sz … aqu-sz  %util
sdb              0.00      0.00 … 1619.61 103654.90 …    0.22    64.00 …   0.36  37.16
```

The first disk is the bottleneck. Every write waits 25 milliseconds, and about four are always in the queue. The second one has time left.

(The output comes from an emulated Ubuntu server. We left out some columns, marked with `…`. This practice machine has no disk, and only a
small `iostat` without `-x`.)

## The columns that matter

There are two kinds of disks: a *magnetic disk* has turning parts and is slow, an *SSD* has none and is fast.

| Column | Meaning | A problem when |
|---|---|---|
| `r_await`, `w_await` | Milliseconds that a read or a write takes, with the time in the queue | It stays far above that of a quiet day |
| `aqu-sz` | How many requests are waiting or being worked on, on average | It stays high together with the times above |
| `%util` | The part of the time in which the disk had something to do | It stays near 100 on a magnetic disk. On an SSD, see below |
| `r/s`, `w/s` | Reads and writes per second | Close to what the disk can do: a magnetic disk manages 100 to 200 |
| `rkB/s`, `wkB/s` | Kilobytes per second | Close to the limit of the disk, or of your contract in a cloud |

Usual waiting times are below 1 on an SSD, and about 10 on a magnetic disk. Many small requests can fill a disk although the kilobytes look
harmless. A single high number means nothing: watch ten reports or more.

The columns with `d` are about space that is given back to an SSD (discard), and those with `f` about writing the disk's own memory (flush).
You rarely need them.

## 100% isn't always full

`%util` only says how often the disk had *something* to do. A magnetic disk does one thing at a time, so 100% is the end. An SSD
does many at once. We read from one with 1, 32 and 256 requests at a time:

| At a time | `r/s` | `r_await` | `aqu-sz` | `%util` |
|---|---|---|---|---|
| 1 | 25,850 | 0.03 | 0.72 | 63 |
| 32 | 203,683 | 0.10 | 19.98 | 88 |
| 256 | 259,214 | 0.82 | 213.79 | 100 |

At 63%, it did only a tenth of what it can. Between the last two lines, the waiting time grew eight times and the work by a quarter:
there, the disk is full. So look at `r_await` and `w_await`, and compare them with those from a quiet day.

## Which program is it?

`iostat` knows only disks. `pidstat`, from the same package, shows the programs:

```
$ pidstat -d 1
17:29:11      UID       PID   kB_rd/s   kB_wr/s kB_ccwr/s iodelay  Command
17:29:12     1000      5776      0.00   2501.82      0.00       0  dd
17:29:12     1000      5777      0.00   2443.64      0.00       0  dd
```

With `sudo`, it shows those of all users. `sudo iotop -o`, from the package `iotop`, does the same as a list that is always up to date,
with the whole command line. It may show `?unavailable?` in two columns: newer kernels don't measure these unless you tell them to. The
others are right.

## What happened last night?

`sar`, from the same package too, reads what was collected every 10 minutes:

```
$ sar -d --dev=sdb
17:20:01          DEV       tps     rkB/s     wkB/s     dkB/s   areq-sz    aqu-sz     await     %util
17:30:00          sdb    425.47      0.09  27215.06      0.00     63.96      0.51      1.20     22.00
```

`sar -u` shows the processor, `sar -r` the memory. Another day is in another file: `sar -d -f /var/log/sysstat/sa22` for the 22nd. (On Red
Hat, the folder is `/var/log/sa`.) Ubuntu keeps seven days.

If it says `Cannot open /var/log/sysstat/sa23: No such file or directory`, nothing is collected yet. Switch it on:

```sh
sudo sed -i 's/^ENABLED="false"/ENABLED="true"/' /etc/default/sysstat    # only Debian and Ubuntu
sudo systemctl enable --now sysstat
```

It takes up to 20 minutes until `sar` has the first numbers to show.

## Usual mistakes

- **`iostat` without a number.** You see only the average since the start, which hides everything that's going on now.
- **Judging by `%iowait`.** On a machine with many processors, it stays low although a program does nothing but wait for the disk.
- **Trusting `%util` alone** on an SSD, a RAID (several disks that work as one) or a disk in the cloud.
- **Buying a faster disk at once.** Often the memory is too small, and the machine uses the disk as extra memory: check `si` and `so` with
  [`vmstat`](/commands/vmstat/). Or it's a backup that runs in the daytime.
- **Looking in a container.** There, `iostat` shows the disks of the whole machine, with everybody's work on them.
- **High waiting times and little to do.** Perhaps the disk is failing: `sudo dmesg | grep -i 'i/o error'`, and
  [is the disk failing?](/howto/is-the-disk-failing/)
