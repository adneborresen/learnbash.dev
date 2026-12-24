---
title: ps
description: Lists the processes that are running now, with their IDs, users and commands.
category: Processes
keywords: [running programs, list processes, process id, PID, task manager, memory usage, what is running, ps aux, show all processes]
usage: ps [OPTION]...
options:
  - flags: ["-e", "-A"]
    text: Show the processes of all users, not only those of this terminal.
  - flags: ["-f"]
    text: Show more columns, including the parent process and the full command.
  - flags: ["-o", "--format"]
    arg: COLUMNS
    text: Choose the columns, such as pid,user,etime,cmd.
  - flags: ["--sort"]
    arg: COLUMN
    text: Sort by this column. A minus in front puts the largest first, as in --sort=-%mem.
  - flags: ["-p", "--pid"]
    arg: PID
    text: Show only the process with this ID (or several, separated by commas).
  - flags: ["-u", "--user"]
    arg: USER
    text: Show only the processes of this user.
  - flags: ["-C"]
    arg: NAME
    text: Show only processes with exactly this command name.
  - flags: ["--ppid"]
    arg: PID
    text: Show only the processes that were started by this one.
  - flags: ["-t", "--tty"]
    arg: TERMINAL
    text: Show only the processes of this terminal.
  - flags: ["--forest"]
    text: Draw which process started which, as a tree.
  - flags: ["--no-headers"]
    text: Leave out the line with the column titles.
  - flags: ["-w"]
    text: Use wider lines. Given twice, long commands are never cut off.
  - flags: ["-L"]
    text: Show the threads of each process too.
related: [commands/top, commands/pgrep, commands/kill, commands/jobs, guides/processes-and-signals]
exercises: [what-is-running, who-is-hungry]
setup: |
  cat > stock-sync.sh <<'EOF'
  #!/bin/bash
  sleep 90
  echo "stock updated"
  EOF
  chmod +x stock-sync.sh
  # a "database" that keeps a lot in memory
  cat > shopdb <<'EOF'
  #!/bin/bash
  printf -v data '%*s' 8000000 ''
  sleep 1000
  EOF
  chmod +x shopdb
  setsid ./shopdb > /dev/null 2>&1 &
---

## Everything that runs

```run
ps aux | head -n 3
```

```output
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root         1 … /init
root         2 … [kthreadd]
```

Without `head` the list is long. `ps aux | less` lets you scroll and search with `/`.

| Column | Meaning |
|---|---|
| `USER` | who it belongs to |
| `PID` | its number, which `kill` needs |
| `%CPU` | processor time used, averaged over its whole life |
| `%MEM`, `RSS` | memory used now: in percent, in KiB |
| `TTY` | its terminal; `?` for services |
| `STAT` | what it does, see below |
| `START`, `TIME` | when it started; how much processor time it has used |
| `COMMAND` | the command; names in `[ ]` are parts of the Linux kernel |

`ps -ef` shows nearly the same and adds `PPID`, the process that started it. Both spellings are common,
because `ps` understands the options of two old Unix families: `aux` is written without a dash.

`ps` alone only lists what runs in this terminal.

## Find one program

```run
./stock-sync.sh &
ps -ef | grep '[s]tock-sync'
```

```output
[1] …
learner … /bin/bash ./stock-sync.sh
```

With a plain `grep stock-sync` you'd find the `grep` command itself as well. The brackets avoid that:
`[s]tock` matches `stock`, but not the text `[s]tock`. [`pgrep -a stock-sync`](/commands/pgrep/) is shorter
still.

## Choose the columns

```run
ps -o pid,user,etime,cmd -p $!
```

```output
  PID USER         ELAPSED CMD
… learner … /bin/bash ./stock-sync.sh
```

Useful ones: `pid`, `ppid`, `user`, `%cpu`, `%mem`, `rss`, `stat`, `lstart` (when it was started), `etime`
(how long ago), `comm` (the name) and `cmd` (the full command). An `=` behind a name leaves out its title,
which is handy in scripts: `ps -o etime= -p "$pid"`.

## Who uses the most?

The minus puts the largest first:

```run
ps aux --sort=-%mem | head -n 2
```

```output
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root … /bin/bash ./shopdb
```

Of all processes, `shopdb` holds the most memory. For the processor, use `--sort=-%cpu`. That number is an
average since the process started, so for what is busy *right now*, [`top`](/commands/top/) is better.

## Who started whom?

```run
ps -f --forest -u learner
```

```output
...
learner … -bash
learner …  \_ /bin/bash ./stock-sync.sh
learner …  |   \_ sleep 90
learner …  \_ ps -f --forest -u learner
```

## What is it doing?

The first letter of `STAT`:

| Letter | State |
|---|---|
| `R` | running, or waiting for the processor |
| `S` | sleeping until something happens; normal for most processes |
| `D` | waiting for the disk or network storage; can't be interrupted |
| `T` | paused, for example with Ctrl+Z |
| `Z` | a zombie: it has ended, but its parent hasn't taken notice yet |
| `I` | an idle part of the kernel |

More letters behind it are details: `s` is the first process of a session, `l` has several threads, and `+` is
in front in its terminal.

## Usual mistakes

- **`ps` shows almost nothing.** Add `aux` or `-ef` to see more than this terminal.
- **`ps -aux` with a dash** happens to work here, but means something else on other systems. Write `ps aux`.
- **On a Mac there's no `--sort` or `--forest`.** Use `ps aux -m` (memory first) or `ps aux -r` (processor
  first).
- **Passwords on a command line** are visible here to every user of the machine.
