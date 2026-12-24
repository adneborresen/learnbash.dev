---
title: "Bad file descriptor"
description: A redirection such as >&3 uses a number that isn't open, was closed already, or was opened only for reading.
category: Scripts
keywords: [EBADF, "bash: 3: Bad file descriptor", "write error: Bad file descriptor", "read error: 0: Bad file descriptor", "flock: Bad file descriptor", "errno 9", "OSError: [Errno 9] Bad file descriptor", "exec 3>", ">&3", "file descriptor bash"]
related: [commands/exec, syntax/redirect-output, syntax/redirect-errors, commands/flock, errors/ambiguous-redirect]
exercises: [two-kinds-of-output, everything-in-one-log, one-at-a-time]
setup: |
  allow_sudo
  printf 'lamp 4\nchair 9\n' > stock.txt
---

## What it means

Every open file of a program has a number, its *file descriptor*. Three are always there: 0 for input, 1 for output, 2 for
errors. All others have to be opened first. Here nobody has opened number 3:

```run
echo "backup started" >&3
```

```output
-bash: 3: Bad file descriptor
```

The number in front is the one that's missing. The command wasn't started.

If you meant a file with this name, the `&` is too much: `> 3`. `>&` always means "to the same place as number …".

## Open it first

`exec` with nothing but a redirection opens a file for all commands that follow:

```run
exec 3>> backup.log
echo "backup started" >&3
echo "backup done" >&3
exec 3>&-
cat backup.log
```

```output
backup started
backup done
```

`3>&-` closes it. After this line, `>&3` gives the message again. In a longer script, look for a place that closes it too
early, or for an `exec` inside `( … )`: what is opened between brackets ends with them.

What is open right now? Every process has a list:

```run
exec 3< stock.txt
ls -l /proc/$$/fd | grep -o '[0-9]* -> .*'
```

```output
0 -> …
1 -> …
2 -> …
255 -> …
3 -> /home/learner/stock.txt
```

(Bash uses 255 for itself.)

## The wrong direction

Number 3 is open now, but only for reading, because it was opened with `<`. Writing to it fails:

```run
echo "desk 2" >&3
exec 3<&-
```

```output
-bash: echo: write error: Bad file descriptor
```

Open it with `>` or `>>` to write. The other way round, `read -r line <&3` says `read error` when 3 was opened for writing.

## The wrong order

Bash works through redirections from left to right. In the first line, 3 is used before it's opened:

```run
ls missing 2>&3 3> errors.log
ls missing 3> errors.log 2>&3
cat errors.log
```

```output
-bash: 3: Bad file descriptor
ls: cannot access 'missing': No such file or directory
```

## flock

`flock -n 9` locks the file that is open as number 9. The redirection that opens it stands at the end of the block, and is
easily forgotten:

```run
(
  flock -n 9 || exit 1
  echo "only one copy runs"
)
(
  flock -n 9 || exit 1
  echo "only one copy runs"
) 9> /tmp/backup.lock
```

```output
flock: 9: Bad file descriptor
only one copy runs
```

## A variable instead of the number

With `{log}`, Bash chooses a free number and stores it in the variable `log`. That avoids using one twice:

```run
exec {log}>> backup.log
echo "checked" >&"$log"
exec {log}>&-
tail -n 1 backup.log
```

```output
checked
```

If the message shows the name of the variable, `"$log": Bad file descriptor`, then the variable was empty. (Without the
quotes, it's `$log: ambiguous redirect`.) Look for a typo, or for a function that runs before the file is opened.

## With sudo

`sudo` closes everything but 0, 1 and 2, before it starts the command:

```run
sudo bash -c 'echo "restarted" >&3' 3>> backup.log
echo "restarted" | sudo tee -a backup.log
```

```output
bash: line 1: 3: Bad file descriptor
restarted
```

Let the command write to its normal output, as in the second line. `sudo -C 4` would keep number 3 open, but most systems
don't allow that. Over `ssh`, only 0, 1 and 2 exist as well.

## The normal output is closed

`write error: Bad file descriptor` from an ordinary command such as `date` means that it had no output at all:

```run
date >&-
```

```output
date: write error: Bad file descriptor
```

To throw the output away, use `> /dev/null`. `>&-` closes it, and many programs take that for an error.

## In other languages

In Python, `OSError: [Errno 9] Bad file descriptor` mostly means that a file or a connection was closed, and then used or
closed again somewhere else. The same goes for C.
