---
title: flock
description: Makes sure that only one copy of a script or command runs at a time, with a lock file.
category: Processes
keywords: [lock file, only one instance, prevent running twice, cron overlap, mutex, single instance]
usage: flock [OPTION]... FILE COMMAND [ARGUMENT]...
options:
  - flags: ["-n", "--nonblock"]
    text: Give up at once if somebody else holds the lock, instead of waiting for it.
  - flags: ["-w", "--timeout"]
    arg: SECONDS
    text: Wait at most this long for the lock, then give up.
  - flags: ["-E", "--conflict-exit-code"]
    arg: NUM
    text: Use this exit status instead of 1 when the lock was taken.
  - flags: ["-s", "--shared"]
    text: Take a shared lock, which several readers can hold at the same time.
  - flags: ["-x", "--exclusive"]
    text: Take a lock that only one can hold, which is what flock does anyway.
  - flags: ["-u", "--unlock"]
    text: Give the lock back early.
  - flags: ["-c", "--command"]
    arg: COMMAND
    text: Run this text as a shell command while holding the lock.
related: [commands/crontab, commands/exec, commands/timeout, guides/cron, commands/lsof]
exercises: [one-at-a-time]
setup: |
  cat > import.sh <<'EOF'
  #!/bin/bash
  echo "importing orders"
  sleep "${1:-0}"
  EOF
  cat > nightly.sh <<'EOF'
  #!/bin/bash
  exec 9> /tmp/nightly.lock
  flock -n 9 || { echo "already running" >&2; exit 1; }

  echo "nightly job at work"
  sleep 4
  EOF
  chmod +x import.sh nightly.sh
---

## Don't run it twice

A job that runs every five minutes and once takes six would run twice at the same time. Put `flock -n` and a
lock file in front:

```run
flock -n import.lock ./import.sh 5 & sleep 1
flock -n import.lock ./import.sh || echo "still running, skipped"
```

```output
[1] …
importing orders
still running, skipped
```

`flock` creates the file `import.lock` if needed, locks it and runs the command. As long as that runs, nobody
else gets the lock. With `-n`, the second one gives up at once, with exit status 1.

In a crontab, that's one line:

```sh
*/5 * * * * flock -n /tmp/import.lock /home/ada/import.sh
```

## Or wait your turn

Without `-n`, the second one waits until the lock is free. `-w` limits how long:

```run
flock -w 10 import.lock ./import.sh
```

```output
...
importing orders
...
```

## Inside a script

Then the script protects itself, however it's started. Open the lock file under a number, and lock that
number:

```run
cat nightly.sh
./nightly.sh & sleep 1
./nightly.sh; wait
```

```output
#!/bin/bash
exec 9> /tmp/nightly.lock
flock -n 9 || { echo "already running" >&2; exit 1; }

echo "nightly job at work"
sleep 4
[1] …
nightly job at work
already running
[1]+  Done                    ./nightly.sh
```

The lock is gone when the script ends, even after a crash or `kill -9`, because the system closes its files.
That's the advantage over checking for a file you create yourself: such a file stays behind and blocks the
next run.

## Good to know

- **The lock file stays, and it's empty.** That's normal. Its existence means nothing; only the lock counts.
  Don't delete it: a script that starts at that moment would lock a new file while the old one is still in
  use.
- **It only works between programs that use `flock`** on the same file. Everybody else can still read and
  write as they like.
- **Everybody must use the same path.** With `/tmp/import.lock` the folder you start from doesn't matter.

## Usual mistakes

- **The lock stays although the script has ended.** A program it left in the background has inherited the open
  file. Close it for that program: `./server 9>&- &`.
- **`flock: failed to execute`**: after the file comes a program with its arguments. For several commands or a
  pipe, use `-c 'cmd1 | cmd2'`.
- **`Permission denied`** on a lock file in `/tmp` that another user created. Use a file name for each user,
  or a folder both may write to.
- **`flock: command not found` on a Mac.** It belongs to Linux.
