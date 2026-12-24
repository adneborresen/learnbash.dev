---
title: How do I stop a program by its name?
description: "Stop a program without looking up its process ID: check with pgrep, end it with pkill, and force it only if it doesn't react."
category: Programs and the machine
keywords: [kill process by name, killall, pkill, end program, force quit linux, close program from terminal, kill all, stop service]
related: [commands/pkill, commands/kill, howto/is-a-program-running, guides/processes-and-signals]
exercises: [ask-it-to-stop, it-wont-listen, runaway-service]
setup: |
  printf '#!/bin/bash\nwhile :; do sleep 0.2; done\n' > stock-sync
  printf '#!/bin/bash\ntrap "" TERM\nwhile :; do sleep 0.2; done\n' > label-printer
  chmod +x stock-sync label-printer
---

Look at what you'd hit first, then stop it with the same name:

```run
./stock-sync website &
pgrep -ax stock-sync
pkill -x stock-sync; sleep 1
```

```output
[1] …
… /bin/bash ./stock-sync website
[1]+  Terminated              ./stock-sync website
```

`pkill` stops every process with this name, without asking. `-x` wants the whole name. Without it, `pkill sync` would end
everything that has `sync` somewhere in its name.

## It doesn't react

`pkill` only asks a program to end, so that it can save its data first. Give it some seconds. If it's still there, `KILL`
ends it at once:

```run
./label-printer &
pkill -x label-printer; sleep 2
pgrep -x label-printer > /dev/null && echo "still there"
pkill -KILL -x label-printer; sleep 1
```

```output
[1] …
still there
[1]+  Killed                  ./label-printer
```

In a script, wait as long as necessary, but not longer:

```sh
pkill -x label-printer
for _ in {1..10}; do
  pgrep -x label-printer > /dev/null || break
  sleep 1
done
pkill -KILL -x label-printer
```

## Programs that run inside another one

A Python or Java program is called `python3` or `java` in the list. Look for its file with `-f`, which compares the whole
command:

```sh
pgrep -af 'manage.py runserver'
pkill -f 'manage.py runserver'
```

## Services

If a program comes back a moment later, systemd started it again. Ask systemd to stop it, and it stays away:

```sh
sudo systemctl stop nginx
```

## Usual mistakes

- **`-KILL` (or `-9`) first.** The program can't save anything, and half-written files stay behind.
- **Nothing happens, and there's no message.** Nothing has this name: `pkill` only shows it in its exit status, 1.
  `pgrep -l PART` finds the real name.
- **`process name longer than 15 characters will result in zero matches`**: Linux keeps only the first 15 characters of the
  name. Use `-f`.
- **`ssh web01 "pkill -f 'manage.py runserver'"` breaks off.** The shell that runs this on the server has the same words in
  its command line, so `pkill` ends it too. Brackets around one letter prevent that: `'[m]anage.py runserver'`.
- **`Operation not permitted`**: the process belongs to somebody else. Is it the right one? Then use `sudo pkill`.
