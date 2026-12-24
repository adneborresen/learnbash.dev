---
title: "Segmentation fault"
description: The program touched memory that isn't its own, and Linux ended it. That's a bug, seldom your mistake. How to get past it.
category: Running commands
keywords: ["Segmentation fault (core dumped)", "segfault", "exit code 139", SIGSEGV, "zsh: segmentation fault", "Segmentation fault: 11", "core dumped", "signal 11", "program crashed", "Illegal instruction", "exit code 132"]
related: [errors/killed, commands/dmesg, syntax/functions, guides/processes-and-signals, syntax/exit-status]
exercises: []
setup: |
  allow_sudo
  mkdir -p orders
  touch orders/march.csv orders/april.csv
  (ulimit -s 256; bash -c 'f() { f; }; f') 2> /dev/null || true
---

## What it means

A program may only use the memory that Linux gave it. When it reads or writes anywhere else, Linux ends it at
once. The program itself doesn't get to say anything; the shell writes the message. This example sends a
program the same signal by hand:

```run
bash -c 'kill -SEGV $$'
echo "exit status: $?"
```

```output
Segmentation fault
exit status: 139
```

139 is 128 plus 11, the number of the signal SEGV. Docker and build servers often show only this number: "exit code
139". A Mac writes `Segmentation fault: 11`. In a script, the message also names the line and the command:

```run
cat > export.sh <<'END'
#!/bin/bash
bash -c 'kill -SEGV $$'
echo "the script goes on"
END
bash export.sh
```

```output
export.sh: line 2: … Segmentation fault      bash -c 'kill -SEGV $$'
the script goes on
```

The script goes on, probably with half a result. `COMMAND || exit 1` or `set -e` stops it there.

## It's a program that somebody else wrote

It has a bug, and your command or your data happened to meet it. Whatever you typed, a program shouldn't end like this.

1. **Run it again** with the same data. Does it always crash?
2. **Update it.** Bugs of this kind are repaired first. If it began right after an update, go back to the version before.
3. **Find out what it stumbles over.** Leave out options, use half of the file, then half of that. One damaged picture or
   one odd line is often enough.
4. **Switch off its extensions**, plugins and caches. They run inside the program and can bring it down.
5. **Report it**, with the version, the command, and the smallest file that causes it.

The kernel's log says in which part it happened. On this machine, a Bash crashed shortly before you came:

```run
sudo dmesg | grep segfault
```

```output
[…] bash[…]: segfault at … ip … sp … error … in …
```

In front is the name of the program with its process ID. After `in` comes the file with the faulty code. That's often not
the program itself but a library that it uses: `libpng16.so.16`, for example, reads PNG pictures. Then update that one.
The signal that was sent by hand isn't in the list, because no program did anything wrong there.

## What "core dumped" means

Linux saved the memory of the crashed program to a file, for programmers to examine. Whether it does that is a setting,
and it changes nothing about the crash. On systems with systemd, these commands show what was kept:

```sh
coredumpctl list
coredumpctl info 2071
```

Don't put such a file on the internet. It contains everything the program had in memory, perhaps passwords.

## It's your own Bash script

Bash itself crashes when a function calls itself without end. It happens easily if a function has the name of the
command that it uses:

```run
cat > report.sh <<'END'
#!/bin/bash
ls() {
  ls -r "$@"
}
ls orders
END
(ulimit -s 256; bash report.sh)
```

```output
Segmentation fault
```

The `ls` inside the function doesn't mean the program but the function again, and again, until the memory for
calls, the stack, is used up. (`ulimit -s 256` makes the stack small, so that the example is over sooner.)

`command` skips functions and runs the program:

```run
cat > report.sh <<'END'
#!/bin/bash
ls() {
  command ls -r "$@"
}
ls orders
END
bash report.sh
```

```output
march.csv  april.csv
```

If you don't see where it goes round, let Bash stop early and say so. `FUNCNEST=100 bash report.sh` allows at most
100 calls inside each other. The first version then ends with `report.sh: line 3: ls: maximum function nesting level
exceeded (100)`.

If your terminal closes as soon as you type `cd`, look for such a function in `~/.bashrc`. There, it has to be
`builtin cd "$@"`.

## It's your own C program

Compile it with checks, then run it. It stops at the faulty line and says what's wrong with it:

```sh
gcc -g -fsanitize=address -o invoice invoice.c
./invoice
```

The usual reasons are a pointer that is empty, an index beyond the end of an array, and memory that was already given
back.

## It's many different programs

If now this, now that program crashes, suspect the machine. Test the memory for a few hours, for example with Memtest86+
from a USB stick, and look for disk errors with `sudo dmesg`. Check also whether `LD_PRELOAD` or `LD_LIBRARY_PATH` is
set: these make programs load other libraries than they were built for.

## The relative: "Illegal instruction"

`Illegal instruction (core dumped)`, exit status 132, means that the processor doesn't know a command in the program. The program was built for a newer
processor than yours. That happens with ready-made programs for video, mathematics and AI on old computers, and on cheap virtual servers. Take the package
of your distribution, which also runs on old processors, or a version for `x86-64` without `v2`, `v3` or `avx` in its name. `lscpu | grep -i flags` shows
what your processor can do.

## Usual mistakes

- **Trying it with `sudo`.** It isn't about permissions. A program with a memory bug is more dangerous as root.
- **Taking the output for complete.** The file that was being written has probably stopped in the middle.
