---
title: logger
description: Writes a message to the system's log, so that your script's messages are in the same place as those of the services.
category: Disk and system
keywords: [write to syslog, log from script, journal, system log message, cron output to log, "journalctl -t", syslog priority]
usage: logger [OPTION]... [MESSAGE]
options:
  - flags: ["-t", "--tag"]
    arg: NAME
    text: Put this name in front of the message instead of the user's name.
  - flags: ["-p", "--priority"]
    arg: LEVEL
    text: Say how serious the message is, such as user.err or user.warning. Normally it's user.notice.
  - flags: ["-s", "--stderr"]
    text: Also print the message as an error message, so that you see it.
  - flags: ["-i"]
    text: Add the process ID of logger to the message.
  - flags: ["-f", "--file"]
    arg: FILE
    text: Write each line of this file to the log.
  - flags: ["-e", "--skip-empty"]
    text: Leave out empty lines.
  - flags: ["-S", "--size"]
    arg: SIZE
    text: Allow messages up to this length, such as 8k, instead of the usual 1024 characters.
  - flags: ["-n", "--server"]
    arg: SERVER
    text: Send the message to the log of this server instead of the local one.
related: [commands/journalctl, howto/write-a-log, guides/read-logs, guides/cron, commands/tail]
exercises: []
setup: |
  syslogd
  until [ -S /dev/log ]; do sleep 0.1; done
  cat > import.sh <<'EOF'
  #!/bin/bash
  echo "214 orders read"
  echo "order 1093 has no address" >&2
  EOF
  chmod +x import.sh
---

## Write a line to the log

```run
logger "backup finished"
tail -n 1 /var/log/messages
```

```output
… user.notice learner: backup finished
```

`logger` prints nothing itself. The system adds the time and the name of the machine, and stores the line with the messages of
all other programs. Where you find it depends on the system:

| System | Look with |
|---|---|
| with systemd, so nearly all servers | `journalctl -e` |
| Debian and Ubuntu, if there's a file as well | `sudo tail /var/log/syslog` |
| Fedora and Red Hat, if there's a file as well | `sudo tail /var/log/messages` |
| Mac | `log show --last 5m` |
| this practice machine, on this page | `tail /var/log/messages` |

For your own script's messages you could just as well [write a file](/howto/write-a-log/). The system's log has advantages on a
server: old entries are removed by themselves, every user may write to it, and it shows what else happened at that moment.

## Give the messages a name

Without `-t`, your user name is in front. With it, you can search for the script:

```run
logger -t shop-backup "214 photos copied"
logger -t shop-backup -p user.err "no space left on /backup"
grep shop-backup /var/log/messages
```

```output
… user.notice shop-backup: 214 photos copied
… user.err shop-backup: no space left on /backup
```

On a server with systemd:

```sh
journalctl -t shop-backup --since today
```

## How serious is it?

`-p` takes two words with a dot. The first says where the message comes from; for your scripts that's `user`. The second is the
level:

| Level | For |
|---|---|
| `user.err` | something failed |
| `user.warning` | it worked, but somebody should look at it |
| `user.notice` | normal and worth knowing; used without `-p` |
| `user.info` | everyday details |
| `user.debug` | only for finding mistakes |

This pays off when you search: `journalctl -t shop-backup -p err` shows only errors and worse. Here the level stands alone,
without `user.` in front.

## Send everything a program prints

Without a message, `logger` reads its input and makes an entry of each line. `2>&1` takes the errors along:

```run
./import.sh 2>&1 | logger -t shop-import
grep shop-import /var/log/messages
```

```output
… user.notice shop-import: 214 orders read
… user.notice shop-import: order 1093 has no address
```

That's a good ending for a line in the [crontab](/commands/crontab/), instead of a log file that grows:

```sh
0 3 * * * /home/ada/backup.sh 2>&1 | logger -t shop-backup
```

## In a script

A small function saves typing. With `-s` the message is also printed, for the person who starts the script by hand:

```run
cat > check.sh <<'END'
#!/bin/bash
log() { logger -s -t shop-check -p "user.$1" "$2"; }
log info "looking at the shop"
log warning "only 3 lamps left"
END
bash check.sh
```

```output
shop-check: looking at the shop
shop-check: only 3 lamps left
```

The usual version for Linux prints the level as a number and the time in front, as in
`<12>Dec 23 12:35:10 shop-check: only 3 lamps left`. The one on this machine is smaller and only knows `-s`, `-t` and `-p`.

## Usual mistakes

- **Passwords in the message.** Every administrator can read the log, it's kept for weeks, and it's often copied to other machines.
- **A message that starts with a dash** is taken for an option. Put `--` in front: `logger -t shop -- "$text"`.
- **Nothing arrives, and there's no error.** In most containers no log service is running. `logger` then throws the message away,
  and its exit status is still 0. With `-s`, the usual version says `socket /dev/log: No such file or directory`.
- **The end is missing.** The usual version cuts a message off after 1024 characters. `--size 8k` allows longer ones.
- **In a pipe, a failure gets lost.** `./backup.sh | logger` reports the success of `logger`. In a script, use
  `set -o pipefail`.
