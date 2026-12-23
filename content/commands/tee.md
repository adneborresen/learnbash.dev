---
title: tee
description: Saves output to a file and shows it on the screen at the same time.
category: Working with text
keywords: [save output and show it, write to file and screen, log output, sudo echo permission denied, append to file with sudo]
usage: tee [OPTION]... [FILE]...
options:
  - flags: ["-a", "--append"]
    text: Add to the end of the file instead of replacing its contents.
  - flags: ["-i", "--ignore-interrupts"]
    text: Carry on when somebody presses Ctrl+C.
related: [syntax/pipe, syntax/redirect-output, syntax/redirect-errors, commands/sudo, syntax/process-substitution]
exercises: [watch-and-keep]
setup: |
  [ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd
  allow_sudo
  cat > backup.sh <<'XSETUPX'
  #!/bin/bash
  echo "copying photos"
  echo "photos/lamp.jpg: cannot read" >&2
  echo "copying orders"
  XSETUPX
  chmod +x backup.sh
  printf 'lamp\ndesk\nlamp\nchair\n' > sold.txt
---

## Watch and save

`>` sends output to a file, and you no longer see it. `tee` does both: it writes what comes through the
pipe to a file and passes it on.

```run
sort sold.txt | tee sorted.txt
cat sorted.txt
```

```output
chair
desk
lamp
lamp
chair
desk
lamp
lamp
```

The file is replaced each time. `-a` adds to the end instead, as `>>` does:

```run
echo sofa | tee -a sorted.txt > /dev/null
wc -l sorted.txt
```

```output
5 sorted.txt
```

`> /dev/null` behind `tee` switches off the screen part.

## Save error messages too

Errors don't go through a pipe unless you ask for it with `2>&1`:

```run
./backup.sh 2>&1 | tee backup.log
```

```output
copying photos
photos/lamp.jpg: cannot read
copying orders
```

Without `2>&1` the error would appear on the screen, but be missing from `backup.log`.

## In the middle of a pipeline

`tee` can keep a copy of a step in between, while the rest goes on. That helps to see why a long
pipeline gives an unexpected result:

```run
sort sold.txt | uniq -c | tee counts.txt | sort -rn | head -n 1
cat counts.txt
```

```output
      2 lamp
      1 chair
      1 desk
      2 lamp
```

## Write a file as root

`sudo echo … > /etc/file` ends with `Permission denied`: `sudo` applies to `echo`, but it's your own
shell that opens the file. Let `tee`, started with `sudo`, open it:

```run
echo '10.0.0.7 db01' | sudo tee -a /etc/hosts
```

```output
10.0.0.7 db01
```

Mind the `-a`. Without it, everything that was in `/etc/hosts` would be gone.

## Several files

`tee` takes any number of names: `… | tee today.log archive/today.log`. To give the same output to
several commands, use process substitution:

```run
sort sold.txt | tee >(wc -l > lines.txt) | uniq > names.txt
cat names.txt
```

```output
chair
desk
lamp
```

`lines.txt` now holds the number of lines, 4.

## Did the command work?

A pipeline has the exit status of its last command, and `tee` nearly always succeeds. So
`make-backup | tee log && echo ok` says `ok` even after a failure. In a script, put `set -o pipefail` at
the top, or look at `${PIPESTATUS[0]}`:

```run
ls missing.txt 2>&1 | tee ls.log; echo "status: ${PIPESTATUS[0]}"
```

```output
ls: cannot access 'missing.txt': No such file or directory
status: 2
```

## Usual mistakes

- **Reading and writing the same file.** `sort list.txt | tee list.txt` can empty the file before `sort`
  has read it. Use another name.
- **The old log is gone.** `tee` replaces the file. Use `tee -a`.
- **Nothing appears until the command ends.** Many programs save up their output when it goes into a pipe.
  Some have an option against it, such as `grep --line-buffered`, `sed -u` or `python3 -u`. For others, try
  `stdbuf -oL COMMAND | tee FILE`.
- **`command > file | tee`** shows nothing: `>` has already taken the output, and the pipe is empty.
