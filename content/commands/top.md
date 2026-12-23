---
title: top
description: Shows which processes use the most processor time and memory, and keeps the list up to date.
category: Processes
keywords: [task manager, cpu usage, memory usage, system monitor, slow computer, load average, htop]
usage: top [OPTION]...
options:
  - flags: ["-b", "--batch-mode"]
    text: Print plain text instead of filling the screen, for files and pipes.
  - flags: ["-n", "--iterations"]
    arg: NUM
    text: Stop after showing the list NUM times.
  - flags: ["-d", "--delay"]
    arg: SECONDS
    text: Wait this long between updates.
  - flags: ["-o", "--sort-override"]
    arg: COLUMN
    text: Sort by this column, such as %MEM or TIME+.
  - flags: ["-p", "--pid"]
    arg: PID
    text: Show only the process with this ID (or several, separated by commas).
  - flags: ["-u", "--filter-only-euser"]
    arg: USER
    text: Show only the processes of this user.
  - flags: ["-c", "--cmdline-toggle"]
    text: Show the full commands instead of only the names.
  - flags: ["-H", "--threads-show"]
    text: Show each thread on its own line.
related: [commands/ps, commands/kill, commands/free, commands/uptime, guides/server-is-slow]
exercises: [who-is-hungry, runaway-service, endless-loop]
setup: |
  # a "database" that keeps a lot in memory
  cat > shopdb <<'EOF'
  #!/bin/bash
  printf -v data '%*s' 8000000 ''
  sleep 1000
  EOF
  chmod +x shopdb
  setsid ./shopdb > /dev/null 2>&1 &
---

## Look, and get out again

Type `top`. The list renews itself every three seconds, with the busiest process first. Press <kbd>q</kbd> to
leave.

| Key | What happens |
|---|---|
| <kbd>q</kbd> | quit |
| <kbd>P</kbd> | sort by processor use |
| <kbd>M</kbd> | sort by memory |
| <kbd>T</kbd> | sort by the processor time used in total |
| <kbd>c</kbd> | show the full commands, or only the names |
| <kbd>u</kbd>, then a name | only this user's processes |
| <kbd>k</kbd>, then a PID | send a signal to a process, to end it |
| <kbd>1</kbd> | one line for each processor |
| <kbd>e</kbd>, <kbd>E</kbd> | change the unit of the memory columns, or of the summary |
| <kbd>h</kbd> | help |

Capital and small letters are different keys here. After <kbd>k</kbd>, type the PID yourself: Enter alone takes
the first process of the list. <kbd>Esc</kbd> goes back without doing anything.

## Read the first lines

```run
top -b -n 1 | head -n 5
```

```output
top - … up …, … load average: …
Tasks: … total, … running, … sleeping, … stopped, … zombie
%Cpu(s): … us, … sy, … ni, … id, … wa, … hi, … si, … st
MiB Mem : … total, … free, … used, … buff/cache
MiB Swap: … total, … free, … used. … avail Mem
```

- **load average:** how many processes were running or waiting on average, over the last 1, 5 and 15 minutes.
  Compare it with the number of processors, which `nproc` prints. A load of 4 is fine on 8 processors and a
  queue on 1.
- **us** and **sy**: processor time for programs and for the system. **id** is idle. A high **wa** means
  waiting for the disk.
- **avail Mem** is what programs can still get. A small `free` is normal: Linux uses spare memory to keep
  files at hand and gives it back when needed.

## Read the list

`PID`, `USER` and `COMMAND` are as in [`ps`](/commands/ps/). `RES` is the memory a process really uses. `%CPU`
counts one processor as 100, so a program that keeps four of them busy shows 400. `NI` is its
[niceness](/commands/nice/).

`VIRT` is often huge and says little: it includes memory that was only reserved.

## In a script or a log

`-b` prints plain text and `-n 1` stops after one list. Lines 1 to 6 are about the system, line 7 has the column
titles, and the processes follow. This shows the titles and the process that uses the most memory:

```run
top -b -n 1 -o %MEM | sed -n '7,8p'
```

```output
  PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM     TIME+ COMMAND
… root … shopdb
```

For the current processor use in a script, take the second list (`top -b -n 2 -d 1`). The first covers only a
moment or, in older versions, the whole time since the start.

## `htop`

`htop` shows the same with colours, bars and function keys, and is easier to use. It isn't installed on this
machine and has to be added on many servers. `top` is there on nearly all of them. More of this kind:
[Modern command-line tools](/guides/modern-tools/).

## Usual mistakes

- **Killing the process at the top.** Something is always first. Look at it for a while: is it still busy, and
  is that unusual for this program?
- **`top | grep nginx`** shows control characters, and nothing for a while. Use `top -b -n 1 | grep nginx`, or
  `pgrep`.
- **The options differ on a Mac**: `top -o mem` sorts by memory, `top -l 1` prints once.
