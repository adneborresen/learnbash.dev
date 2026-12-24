---
title: pgrep
description: Finds running processes by name and prints their IDs.
category: Processes
keywords: [find process id, get PID by name, is a program running, search processes, pidof]
usage: pgrep [OPTION]... PATTERN
options:
  - flags: ["-a", "--list-full"]
    text: Show the full command next to each process ID.
  - flags: ["-l", "--list-name"]
    text: Show the name of the program next to each process ID.
  - flags: ["-f", "--full"]
    text: Compare the pattern with the whole command line, not only with the name of the program.
  - flags: ["-x", "--exact"]
    text: Only match when the whole name is the same, not just a part of it.
  - flags: ["-c", "--count"]
    text: Print how many processes match instead of their IDs.
  - flags: ["-u", "--euid"]
    arg: USER
    text: Only match processes of this user.
  - flags: ["-n", "--newest"]
    text: Only show the process that was started last.
  - flags: ["-o", "--oldest"]
    text: Only show the process that has been running longest.
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-P", "--parent"]
    arg: PID
    text: Only match processes that were started by this one.
  - flags: ["-v", "--inverse"]
    text: Show the processes that do not match.
  - flags: ["-d", "--delimiter"]
    arg: TEXT
    text: Put this between the process IDs instead of a line break.
related: [commands/pkill, commands/ps, commands/kill, commands/top]
exercises: [find-the-process, what-is-running]
setup: |
  mkdir -p jobs
  printf '#!/bin/bash\nwhile :; do sleep 0.2; done\n' > jobs/sync-orders
  chmod +x jobs/sync-orders
---

## Find a process

```run
jobs/sync-orders website &
pgrep sync-orders
pgrep -a sync-orders
```

```output
[1] …
…
… /bin/bash jobs/sync-orders website
```

Alone it prints the process ID, ready for another command. `-a` adds the full command, so that you can see
whether it's the right one.

The pattern may be a part of the name, and it's a regular expression: `^sync` matches names that start with
`sync`. `-x` wants the whole name.

## Search in the options too

Normally only the program's name counts. To find a process by its options or by the script it runs, use `-f`:

```run
pgrep -a website || echo "nothing by that name"
pgrep -af website
```

```output
nothing by that name
… /bin/bash jobs/sync-orders website
```

You need that for programs that run inside another one, where the name is only `python3` or `java`.

## Is it running?

The exit status is 0 when something matched and 1 when nothing did:

```run
if pgrep -x sync-orders > /dev/null; then echo "running"; fi
pgrep -c sync-orders
```

```output
running
1
```

## Use the ID

```run
ps -o pid,etime,cmd -p "$(pgrep -o sync-orders)"
pkill sync-orders; sleep 1
```

```output
  PID     ELAPSED CMD
… /bin/bash jobs/sync-orders website
[1]+  Terminated              jobs/sync-orders website
```

`-o` makes sure there's only one, the oldest. For services that start helpers, that's usually the main
process. To send a signal to all that match, use [`pkill`](/commands/pkill/) with the same pattern.

## Compared with `ps aux | grep`

`ps aux | grep sync` also finds the `grep` itself, and matches in every column, such as the user's name.
`pgrep` never lists itself.

## Usual mistakes

- **Nothing found, although it runs.** The process has another name than the program you typed. Try
  `pgrep -af PATTERN`, or look through `ps aux`.
- **Names over 15 characters** are cut off by Linux, so a longer pattern never matches. `pgrep` prints a
  warning. Use `-f`.
- **`pgrep -f` in a script finds the script**, when the pattern is part of its own command line.
- **On a Mac, `-a` doesn't show the commands.** Use `pgrep -fl PATTERN` there.
