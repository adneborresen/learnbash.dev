---
title: pstree
description: Draws the running processes as a tree, so that you see which process started which.
category: Processes
keywords: [process tree, parent process, child processes, PPID, who started this process, ps forest]
usage: pstree [OPTION]... [PID|USER]
options:
  - flags: ["-p", "--show-pids"]
    text: Show the process IDs in brackets.
  - flags: ["-a", "--arguments"]
    text: Show the options and arguments of each command.
  - flags: ["-s", "--show-parents"]
    text: Also show the parents of the chosen process, up to the first process of the system.
  - flags: ["-u", "--uid-changes"]
    text: Show the user where it differs from that of the parent process.
  - flags: ["-h", "--highlight-all"]
    text: Highlight the current process and its parents.
  - flags: ["-n", "--numeric-sort"]
    text: Sort processes with the same parent by their ID instead of by name.
  - flags: ["-c", "--compact-not"]
    text: Draw identical branches one by one instead of combining them.
  - flags: ["-T", "--hide-threads"]
    text: Leave out threads and show only processes.
  - flags: ["-l", "--long"]
    text: Don't cut off long lines.
related: [commands/ps, commands/pgrep, commands/kill, commands/top, guides/processes-and-signals]
exercises: []
setup: |
  printf '#!/bin/bash\nsleep 300\n' > resize
  cat > make-thumbs <<'EOF'
  #!/bin/bash
  ./resize lamp.jpg &
  ./resize desk.jpg &
  wait
  EOF
  chmod +x resize make-thumbs
---

## Who started what?

Every process was started by another one, its parent. `pstree` draws that from left to right:

```run
./make-thumbs &
sleep 1; pstree $$
```

```output
[1] …
bash-+-make-thumbs---2*[resize---sleep]
     `-pstree
```

This shell (`$$` is its process ID) has started `make-thumbs` and `pstree`. `2*[…]` means two identical branches:
`make-thumbs` has started `resize` twice, and each of them is running `sleep`.

Without a number you get the whole system, from its first process on:

```run
pstree
```

```output
init-+-agent
     `-login---bash-+-make-thumbs---2*[resize---sleep]
                    `-pstree
```

On most servers the first process is `systemd`, and below it are dozens of services. `pstree | less` helps there.
`pstree ada` starts at the processes of the user `ada`.

## With process IDs

`-p` adds the numbers that [`kill`](/commands/kill/) needs. Identical branches are then drawn one by one:

```run
pstree -p $!
```

```output
make-thumbs(…)-+-resize(…)---sleep(…)
                 `-resize(…)---sleep(…)
```

## Where does this process come from?

You found something in `top` and want to know what started it. `-s` shows its parents:

```sh
pstree -s 2154
```

```
systemd---sshd---sshd---sshd---bash---make-thumbs---resize---sleep
```

So somebody started it by hand, over SSH. Below `cron` it would be a scheduled job, and directly below `systemd` it's usually a
service.

The version on this machine only knows `-p`. The usual one, from the package `psmisc`, has `-s` as well as `-a`, which
shows the arguments of each command.

`ps` draws a tree too, with the commands in full. `ppid` is the ID of the parent:

```run
ps -o pid,ppid,cmd --forest
```

```output
  PID  PPID CMD
… -bash
…  \_ /bin/bash ./make-thumbs
…  |   \_ /bin/bash ./resize desk.jpg
…  |   |   \_ sleep 300
…  |   \_ /bin/bash ./resize lamp.jpg
…  |       \_ sleep 300
…  \_ ps -o pid,ppid,cmd --forest
```

These are the processes of your terminal. `ps -ef --forest` shows those of the whole system.

## The parent ends, the children don't

Ending `make-thumbs` this way doesn't end what it has started:

```run
kill $!; sleep 1
pstree
```

```output
[1]+  Terminated              ./make-thumbs
init-+-agent
     |-login---bash---pstree
     `-2*[resize---sleep]
```

The two `resize` go on and now belong to the first process (on many desktops, to a `systemd` of your own). `$!` was the ID of
one process only. The number of the *job* stands for the whole branch:

```run
./make-thumbs &
sleep 1; pstree $!
kill %1; sleep 1; pstree $!
```

```output
[1] …
make-thumbs---2*[resize---sleep]
[1]+  Terminated              ./make-thumbs
```

The last `pstree` prints nothing, because the branch is gone.

For something that wasn't started in this shell, use its process group: all processes that were started together share the
number of one. A minus in front of that number means the whole group. First look at who is in it:

```sh
ps -o pgid= -p 2154       # prints the number of the group, here 2150
pgrep -a -g 2150          # everything in this group
kill -- -2150
```

## Usual mistakes

- **Names in braces**, such as `{mysqld}`, are threads: parts of a process that work at the same time. `-T` leaves them out.
- **Strange signs instead of lines.** The terminal doesn't use UTF-8. `pstree -A` draws with plain characters.
- **`pstree: command not found`**: install `psmisc`, or use `ps -ef --forest`.
- **Nothing is printed.** There's no process with this ID any more.
