---
title: strace
description: Shows what a program asks the system to do, such as opening files, so that you find out why it fails or hangs.
category: Processes
keywords: [trace system calls, which files does a program open, program hangs, debug without source code, "ENOENT", "ptrace operation not permitted", syscall]
usage: strace [OPTION]... COMMAND [ARGUMENT]... | -p PID
options:
  - flags: ["-e", "--trace"]
    arg: CALLS
    text: Show only these calls, such as openat, or a group such as %file or %network.
  - flags: ["-p", "--attach"]
    arg: PID
    text: Watch a process that is already running. Ctrl+C stops watching and leaves it running.
  - flags: ["-f", "--follow-forks"]
    text: Also watch the processes that the program starts.
  - flags: ["-o", "--output"]
    arg: FILE
    text: Write the lines to this file, apart from the program's own output.
  - flags: ["-Z", "--failed-only"]
    text: Show only the calls that failed.
  - flags: ["-y", "--decode-fds"]
    text: Show the file behind each number.
  - flags: ["-s", "--string-limit"]
    arg: LENGTH
    text: Show this many characters of each text instead of 32.
  - flags: ["-T", "--syscall-times"]
    text: Show how long each call took.
  - flags: ["-tt"]
    text: Show the time of day in front of each line, with fractions of a second.
  - flags: ["-c", "--summary-only"]
    text: Count the calls and add up their times instead of showing them.
  - flags: ["-w", "--summary-wall-clock"]
    text: Together with -c, also count the time spent waiting, not only the work of the system.
related: [commands/lsof, commands/ps, commands/pstree, guides/server-is-slow, errors/no-such-file-or-directory]
exercises: []
setup: |
  cat > import-stock <<'EOF'
  #!/bin/bash
  exec 9>> import.lock
  flock 9
  echo "stock imported"
  EOF
  chmod +x import-stock
  setsid flock "$PWD/import.lock" sleep 1000 > /dev/null 2>&1 &
---

`strace` isn't on this practice machine; the examples come from a server. On most systems, the package has the same name.

## It fails and doesn't say why

`shopd` only says that it couldn't start. Every program has to ask the system to open a file, and `strace` shows these requests
with their answers:

```sh
strace -e trace=openat shopd
```

```
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libc.so.6", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/etc/shop/shop.conf", O_RDONLY) = 3
openat(AT_FDCWD, "/etc/shop/keys/payment.key", O_RDONLY) = -1 EACCES (Permission denied)
shopd: startup failed
+++ exited with 1 +++
```

Each line is a request (a *system call*), its arguments and, after the `=`, the answer. `-1` and a name in capitals mean that it
failed. So `shopd` may not read its key, and you know what to repair. The first lines belong to every program, which loads its
libraries first.

| Answer | Meaning |
|---|---|
| `ENOENT` | there's no such file |
| `EACCES`, `EPERM` | not allowed |
| `ECONNREFUSED` | nothing listens at that address |
| `EAGAIN` | nothing there yet; the program tries again |

Not every failure is a problem. Programs look for a file in several places, so many `ENOENT` are normal. The interesting one is
usually among the last lines before the end.

## Which settings file does it read?

The same command answers that too. Its lines are error output, so `2>&1` comes before the pipe:

```sh
sudo strace -f -e trace=openat nginx -t 2>&1 | grep conf
```

`-f` matters for scripts and services: they start other processes, which you'd miss without it.

## It hangs

Look for its ID with [`pgrep`](/commands/pgrep/) and watch it while it runs:

```sh
sudo strace -f -y -p 2154
```

```
strace: Process 2154 attached
flock(9</srv/shop/import.lock>, LOCK_EX
```

The line isn't finished: this is the request it's waiting for. Here it waits for a lock that another process holds. Ctrl+C stops
watching, and the program goes on.

| The last line starts with | It waits for |
|---|---|
| `read(0` | something you type |
| `connect(` | an answer from another machine |
| `flock(`, `fcntl(` | a lock |
| `wait4(` | a process it has started; look at that one |
| `futex(` | another part of itself; use `-f` to see all |
| `epoll_wait(`, `poll(`, `select(` | new work, which is normal for a service |

If lines run through without an end, it doesn't hang: it's working, or repeating something that fails.

## It's slow

`-c` counts the calls instead of showing each one, and adds up their times. Add `-w`: without it, the time spent waiting for the
disk or the network is left out. `-T` shows how long each call took, in `< >` at the end of the line:

```sh
strace -c -w -f ./report.sh
strace -f -T -e trace=%network ./report.sh
```

All of this is only about the time in the system. A program that calculates a lot is hardly visible here;
[`top`](/commands/top/) shows that it uses the processor.

## Without strace

Two questions can be answered with what every Linux has. What has the process started, and which files are open?

```run
./import-stock &
sleep 1; pstree $!
readlink /proc/$!/fd/9
```

```output
[1] …
import-stock---flock
/home/learner/import.lock
```

It waits for `flock`, and the lock is on `import.lock`. In `/proc/PID/fd` there's a link for every open file, and
[`lsof -p PID`](/commands/lsof/) lists them in a table.

## Usual mistakes

- **`ptrace(PTRACE_SEIZE, …): Operation not permitted`**: on many systems you may only watch what you start with `strace` itself.
  For a running process use `sudo`. In a container it can be forbidden altogether.
- **Sharing the output without reading it.** It contains what the program reads and sends, passwords included.
- **On a busy server.** The program runs many times slower while it's being watched. Limit it with `-e`, and don't leave it
  attached.
- **The interesting part is cut off** with `"..."`. Use `-s 200`.
- **On a Mac there's no `strace`.** `dtruss` is similar, but needs root and parts of the system protection switched off.
