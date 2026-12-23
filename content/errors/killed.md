---
title: "Killed"
description: Something ended the program by force. If it wasn't you, Linux probably did it because the memory ran out.
category: Running commands
keywords: ["exit code 137", "zsh: killed", "Killed: 9", "out of memory", "OOM killer", "oom-kill", "process killed", "Terminated", "exit code 143", "Segmentation fault (core dumped)", SIGKILL]
related: [commands/kill, commands/free, commands/dmesg, guides/server-is-slow, guides/processes-and-signals]
exercises: [it-wont-listen, who-is-hungry]
---

## What it means

The word stands alone, because the shell writes it, not the program. The program got the signal KILL,
which can't be refused and leaves no time to say anything:

```run
bash -c 'kill -KILL $$'
echo "exit status: $?"
```

```output
Killed
exit status: 137
```

On a Mac, the message is `zsh: killed` and the command, or `Killed: 9` in Bash. 137 is 128 plus 9, the
number of the signal KILL. Tools that only report a number, such as Docker or a build server, show the
same thing as "exit code 137".

In a script, the message shows the line, the process id and the command:

```run
cat > import.sh <<'END'
#!/bin/bash
bash -c 'kill -KILL $$'
echo "the script goes on"
END
bash import.sh
```

```output
import.sh: line 2: … Killed                  bash -c 'kill -KILL $$'
the script goes on
```

## Was it the memory?

If nobody ran `kill -9`, memory is the first thing to suspect. When it runs out, Linux picks a process
that uses a lot of it and kills it, so that the rest can go on. It writes that to the kernel's log:

```sh
sudo dmesg | grep -i 'killed process'
sudo journalctl -k | grep -i 'killed process'
```

```
[ 3193.855041] Out of memory: Killed process 10182 (python3) total-vm:1258880kB, anon-rss:1237248kB, …
```

The name in brackets is the program that was killed, and `anon-rss` is the memory it used, here about
1.2 GB. If the line begins with `Memory cgroup out of memory`, it wasn't the machine that was full: a service or a
container had reached a limit of its own. `systemctl status` then shows `failed (Result: oom-kill)`.

See how much there is. The column that counts is `available`:

```run
free -m
```

```output
               total        used        free      shared  buff/cache   available
Mem: …
Swap: …
```

The program with the most memory comes first here:

```run
ps -eo pid,rss,comm --sort=-rss | head -n 3
```

```output
  PID   RSS COMMAND
…
…
```

`RSS` is in kilobytes.

## What to do

- **Give the program less at once.** Many programs load a whole file into memory. Split it, or use one
  that works line by line, such as `grep`, `sed` or `awk`.
- **Run fewer things at the same time**, for example with `make -j2` instead of `make -j`.
- **Raise the limit**, if there is one. A container or a service can have less than the machine:
  `docker run --memory`, or `MemoryMax=` in a systemd service.
- **Add memory or swap.** Swap is slow, but it turns a kill into a wait.

If it happens again and again after a few hours, the program probably keeps asking for memory and never
gives it back. Restarting it helps for a while; only its authors can repair it.

## It wasn't the memory

Somebody may have used `kill -9`, or a tool that stops programs after a time limit: `timeout -s KILL`, a
build server, a service manager that got no answer to a polite request to stop.

## Related messages

| Message | Exit status | What happened |
|---|---|---|
| `Killed` | 137 | Ended by force: `kill -9` or no memory left |
| `Terminated` | 143 | Asked to stop, by `kill` without an option |
| `Segmentation fault`, often with `(core dumped)` | 139 | A bug: the program used memory that isn't its own |
| nothing, or `^C` | 130 | Ctrl+C |
