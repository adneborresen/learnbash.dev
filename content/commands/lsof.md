---
title: lsof
description: Lists open files and network connections, and the processes that use them.
category: Processes
keywords: [who uses this file, port in use, which process uses port, device is busy, deleted file still open, open files]
usage: lsof [OPTION]... [FILE]...
options:
  - flags: ["-i"]
    arg: ADDRESS
    text: Show network connections, for example -i :80 for port 80 or -i TCP for all of TCP.
  - flags: ["-p"]
    arg: PID
    text: Show what the process with this ID has open.
  - flags: ["-c"]
    arg: NAME
    text: Show what processes have open whose name starts like this.
  - flags: ["-u"]
    arg: USER
    text: Show what the processes of this user have open.
  - flags: ["-t"]
    text: Print only the process IDs.
  - flags: ["-n"]
    text: Show addresses as numbers instead of looking up their names, which is faster.
  - flags: ["-P"]
    text: Show port numbers instead of names such as http.
  - flags: ["-a"]
    text: Only show what matches all conditions. Without it, one is enough.
  - flags: ["+D"]
    arg: FOLDER
    text: Show who uses anything inside this folder. Slow for large folders.
  - flags: ["-s"]
    arg: STATE
    text: Only show connections in this state, as in -sTCP:LISTEN for programs that wait for visitors.
  - flags: ["+L1"]
    text: Show files that have been deleted but are still open, and so still take up space.
related: [commands/ss, commands/ps, errors/device-or-resource-busy, guides/disk-full, commands/kill]
exercises: [who-has-the-file, disk-full, deleted-but-full, log-rotation-broke, port-already-taken]
setup: |
  allow_sudo
  printf 'order 1001\norder 1002\n' > orders.log
  mkdir -p /srv/shop
  echo '<h1>Shop</h1>' > /srv/shop/index.html
  start_web_server /srv/shop 8080
  mkdir -p /mnt/usb
  mount -t tmpfs -o uid=1000 tmpfs /mnt/usb
  echo 'lamp.jpg' > /mnt/usb/photos.txt
---

## Who has this file open?

```run
tail -f orders.log > /dev/null &
sleep 1; lsof orders.log
```

```output
[1] …
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NODE NAME
tail    … learner 3r   REG    …       22 … orders.log
```

`PID` is the process ID. `FD` is the number under which the process has opened the file, and how: `r` for
reading, `w` for writing, `u` for both. `cwd` in that column means the process is *in* that folder.

`lsof -t` prints only the process IDs, for another command: `ps -p "$(lsof -t orders.log)"`.

## Which process uses this port?

The usual reason to look: a server says `Address already in use`.

```run
sudo lsof -nP -i :8080
```

```output
COMMAND   PID   USER FD   TYPE DEVICE SIZE/OFF NODE NAME
busybox-e … nobody 3u  IPv4    …      0t0  TCP 127.0.0.1:8080 (LISTEN)
```

(`busybox-e` is the small web server on this machine.) `-n` and `-P` keep addresses and ports as numbers. Use
`sudo`: without it, you only see your own processes, and nothing at all is printed for the others. All
programs that wait for connections:

```run
sudo lsof -nP -iTCP -sTCP:LISTEN
```

```output
COMMAND   PID   USER FD   TYPE DEVICE SIZE/OFF NODE NAME
busybox-e … nobody 3u  IPv4    …      0t0  TCP 127.0.0.1:8080 (LISTEN)
```

If that program is in the way, end it with `sudo kill` and its PID, or choose another port. `ss -ltnp` answers
the same question and is there on nearly every Linux server.

## The disk is full, but the files are gone

A deleted file takes up space as long as a process has it open. `+L1` finds those:

```run
rm orders.log
lsof +L1
```

```output
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NLINK NODE NAME
tail    … learner 3r   REG    …       22     0 … /home/learner/orders.log (deleted)
```

The space is free again when the process closes the file. So restart the program in question, or end it:

```run
kill %1; sleep 1
lsof +L1
```

```output
[1]+  Terminated              tail -f orders.log > /dev/null
```

## A disk can't be removed because it's busy

`umount` refuses while somebody uses the disk. Give `lsof` the folder where the disk appears, and it lists
everything that's open on the whole disk:

```run
tail -f /mnt/usb/photos.txt > /dev/null &
sudo umount /mnt/usb
sudo lsof /mnt/usb
```

```output
[1] …
umount: can't unmount /mnt/usb: Resource busy
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NODE NAME
tail    … learner 3r   REG   …        9    … /mnt/usb/photos.txt
```

On most systems, `umount` says `target is busy` instead. Often it's a shell that is standing in that folder
(`cwd` under `FD`): `cd` out of it.

## What does a process have open?

```run
lsof -a -p $$ -d cwd,0
```

```output
COMMAND PID    USER  FD   TYPE DEVICE SIZE/OFF NODE NAME
bash    … learner cwd    DIR    … … /home/learner
bash    … learner   0u   CHR   4,64      0t0   … /dev/ttyS0
```

This is a quick way to find a program's log: `sudo lsof -p PID | grep log`. `-a` means that all conditions
must hold. Without it, `lsof` shows whatever matches any of them.

## Usual mistakes

- **Empty output** means "nobody", or "nobody you're allowed to see". Try again with `sudo`.
- **`lsof` alone** prints thousands of lines. Give a file, a port or a process.
- **`lsof -i 8080`** gives `unknown protocol name`: the port needs a colon, `-i :8080`.
- **`lsof /srv/shop`** only looks at the folder itself, unless a disk is mounted there. For everything in it,
  use `lsof +D /srv/shop`.
