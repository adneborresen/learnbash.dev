---
title: "Too many open files"
description: A program has reached its limit of open files and connections. Find what doesn't get closed, or raise the limit with ulimit -n.
category: Running commands
keywords: [EMFILE, "ulimit -n", "errno 24", "accept4() failed (24: Too many open files)", "OSError: [Errno 24] Too many open files", "No file descriptors available", "inotify cannot be used, reverting to polling", "nofile limit", "file descriptor limit", LimitNOFILE]
related: [commands/lsof, errors/bad-file-descriptor, syntax/redirect-input, errors/argument-list-too-long, guides/run-a-script-as-a-service, commands/ulimit]
exercises: []
setup: |
  mkdir -p orders logs
  for i in $(seq 101 130); do printf 'lamp;2\n' > "orders/$i.csv"; done
  printf 'started\n' | tee logs/shop.log > logs/mail.log
---

## What it means

Every program may have only a certain number of files open at the same time. Network connections and pipes count
as files too. The limit is often 1,024:

```run
ulimit -n
```

```output
1024
```

The script below opens one file after the other and never closes any. With a limit of 20, it doesn't get far:

```run
cat > first-lines.sh <<'END'
#!/bin/bash
for file in orders/*.csv; do
  exec {in}< "$file" || exit 1
  read -r line <&"$in"
  echo "$file: $line"
done
END
(ulimit -n 20; bash first-lines.sh 2>&1 | tail -n 2)
```

```output
first-lines.sh: redirection error: cannot duplicate fd: No file descriptors available
first-lines.sh: line 3: orders/….csv: No file descriptors available
```

This machine says `No file descriptors available`, most others say `Too many open files`. The files themselves are fine.
There are 30 of them, and it stopped before the end only because the first ones were still open.

## In your own program, close what you don't need

Whatever a program opens in a loop, it should close there. In Bash, `exec {in}<&-` closes the file:

```run
cat > first-lines.sh <<'END'
#!/bin/bash
for file in orders/*.csv; do
  exec {in}< "$file" || exit 1
  read -r line <&"$in"
  echo "$file: $line"
  exec {in}<&-
done
END
(ulimit -n 20; bash first-lines.sh | tail -n 1)
```

```output
orders/130.csv: lamp;2
```

Even better, don't use `exec` at all. A redirection that belongs to one command is closed when that command is done:
`read -r line < "$file"`.

In Python, `with open(name) as file:` closes the file by itself. In `awk`, call `close(name)` if you write to a new file
for every line.

## What does a running program have open?

Every process has a folder in `/proc` with its open files. Here, `tail` watches two logs:

```run
tail -f logs/*.log > /dev/null &
sleep 1
ls -l /proc/$!/fd | grep -o '[0-9]* -> .*'
```

```output
[1] …
0 -> …
1 -> /dev/null
2 -> …
3 -> /home/learner/logs/mail.log
4 -> /home/learner/logs/shop.log
5 -> anon_inode:inotify
```

For another program, put its process ID in place of `$!`, and `sudo` in front if it isn't yours.
`sudo lsof -p PID` shows more details.

Count them several times: `ls /proc/PID/fd | wc -l`. If the number grows and never falls, the program has a leak: it
forgets to close something. Look at which name appears again and again. A higher limit only delays the message then.
Restarting the program helps until next time.

The limit that counts for a running program is in the same place:

```run
grep 'open files' /proc/$!/limits
kill $!; sleep 1
```

```output
Max open files            1024                 4096                 files
...
```

The first number is the limit now, the second the highest that the program may ask for.

## Raise the limit

A web server or a database with thousands of visitors really needs more. For everything you start from this
terminal:

```run
ulimit -n 4096
ulimit -n
```

```output
4096
```

You can't go beyond the second number. Bash says `cannot modify limit: Operation not permitted`. Where to change it for
good depends on who starts the program:

| Started by | Where to set it |
|---|---|
| systemd, as a service | `LimitNOFILE=65536` under `[Service]`, by `sudo systemctl edit shop`, then restart it |
| You, after logging in | A line `ada - nofile 65536` in `/etc/security/limits.conf`, then log in again |
| Docker | `docker run --ulimit nofile=65536:65536` |

`Too many open files in system` is another limit, the one for all programs together: [`sysctl fs.file-max`](/commands/sysctl/) shows it. It's
rarely reached.

nginx has its own setting on top: `worker_rlimit_nofile`. On a Mac, terminals start with only 256; `ulimit -n 10240` in
`~/.zshrc` is enough for most tools.

## It's about watching files

```
tail: inotify cannot be used, reverting to polling: Too many open files
```

This message, and similar ones from editors and `kubectl logs -f`, is about something else. Programs can ask Linux to
tell them when a file changes, and each user may only have a certain number of programs that do so, often 128. Raise it:

```sh
echo 'fs.inotify.max_user_instances = 512' | sudo tee /etc/sysctl.d/60-inotify.conf
sudo sysctl --system
```

## Usual mistakes

- **Changing `limits.conf` for a service.** It only counts for people who log in, and on Debian and Ubuntu for their cron jobs. A
  service needs `LimitNOFILE`.
- **Raising the limit first.** Look at what is open. Twenty times the same log file is a bug, not a lack of files.
- **Confusing it with `Argument list too long`.** That's about [too many names on one line](/errors/argument-list-too-long/).
