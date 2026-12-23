---
title: journalctl
description: Reads the system's log on systems with systemd, for one service, one day or as it happens.
category: Disk and system
keywords: [service log, system log, read logs, why did the service fail, systemd log, follow log, boot log, journalctl last hour]
usage: journalctl [OPTION]...
options:
  - flags: ["-u", "--unit"]
    arg: UNIT
    text: Show only the messages of this service.
  - flags: ["-n", "--lines"]
    arg: NUMBER
    text: Show only this many of the newest messages.
  - flags: ["-f", "--follow"]
    text: Show new messages as they arrive, until you press Ctrl+C.
  - flags: ["-e", "--pager-end"]
    text: Go straight to the newest messages at the end.
  - flags: ["-x", "--catalog"]
    text: Add explanations to messages where there are any.
  - flags: ["-S", "--since"]
    arg: TIME
    text: Leave out everything before this time, such as '1 hour ago' or '2026-12-23 08:00'.
  - flags: ["-U", "--until"]
    arg: TIME
    text: Leave out everything after this time.
  - flags: ["-p", "--priority"]
    arg: LEVEL
    text: Show only messages at least this serious, such as err or warning.
  - flags: ["-b", "--boot"]
    text: Show only messages since the last start of the system; -b -1 shows the time before it.
  - flags: ["-k", "--dmesg"]
    text: Show only the kernel's messages.
  - flags: ["-g", "--grep"]
    arg: PATTERN
    text: Show only messages that match this pattern.
  - flags: ["-r", "--reverse"]
    text: Show the newest messages first.
  - flags: ["-o", "--output"]
    arg: FORMAT
    text: Print in this form, such as cat for the messages alone or json.
  - flags: ["-t", "--identifier"]
    arg: NAME
    text: Show only messages of the program that calls itself this.
  - flags: ["--no-pager"]
    text: Print everything at once instead of page by page.
  - flags: ["--disk-usage"]
    text: Show how much space the log takes.
  - flags: ["--vacuum-size"]
    arg: SIZE
    text: Delete the oldest messages until the log takes no more than this, such as 500M.
  - flags: ["--vacuum-time"]
    arg: TIME
    text: Delete messages older than this, such as 30d.
  - flags: ["--list-boots"]
    text: List the starts of the system that the log knows.
related: [commands/systemctl, commands/dmesg, commands/tail, guides/read-logs, guides/website-is-down, commands/logrotate]
exercises: []
---

On systems with systemd, most services write their messages to one shared log, the journal.
`journalctl` reads it. This practice machine has no systemd. The output comes from an Ubuntu server.

## Why doesn't my service start?

```sh
sudo journalctl -u shop -n 20
```

```
Dec 23 12:29:22 web01 systemd[1]: Started shop.service - Shop web application.
Dec 23 12:29:23 web01 server[2762]: reading /srv/shop/shop.conf
Dec 23 12:29:23 web01 server[2762]: error: port 8080 is already in use
Dec 23 12:29:24 web01 systemd[1]: shop.service: Main process exited, code=exited, status=1/FAILURE
Dec 23 12:29:24 web01 systemd[1]: shop.service: Failed with result 'exit-code'.
```

`-u` names the service, `-n 20` limits it to the newest 20 messages. The cause usually stands just
above systemd's own "exited" and "Failed" lines. Each line shows the time, the machine, the program
with its process ID, and the message.

When a service fails to start, `systemctl` suggests `journalctl -xeu shop.service`. That's the same log,
opened at the end (`-e`), with explanations (`-x`) for some messages.

## Watch it live

```sh
sudo journalctl -u shop -f
```

New messages appear as they come. Start this in one terminal, repeat what went wrong in another.
Ctrl+C ends it.

## A certain time

```sh
sudo journalctl -u shop --since '1 hour ago'
sudo journalctl --since '2026-12-23 08:00' --until '2026-12-23 08:30'
sudo journalctl --since today -p err
```

Without `-u` you see all services together, which shows what else happened at that moment. `-p err`
keeps only errors and worse.

## Before the last restart

```sh
sudo journalctl -b -1 -e
```

`-b` alone means "since the last start", `-b -1` the time before it. That's where the reason for a crash
may be. It only works if the system keeps its journal on the disk, in `/var/log/journal`. If it doesn't, you
read `no persistent journal was found`. Then `sudo mkdir /var/log/journal` and
`sudo systemctl restart systemd-journald` keep it from now on.

## Search

It opens in `less`: `/word` searches, `G` goes to the end, `q` leaves. Long lines continue to the
right; use the arrow keys. In a pipe, everything works as usual:

```sh
sudo journalctl -u shop --since today | grep -c 'payment refused'
```

## The journal is too large

```sh
journalctl --disk-usage
sudo journalctl --vacuum-size=500M
```

The second command deletes the oldest messages until 500 MB are left. The files that are in use at the
moment stay. To limit it for good, set `SystemMaxUse=500M` in `/etc/systemd/journald.conf`, and restart
`systemd-journald`.

## Usual mistakes

- **Almost nothing is shown.** Without `sudo` you only see your own messages, and a hint about it. Members of
  the groups `adm` or `systemd-journal` see everything.
- **"-- No entries --"**: check the service's name with `systemctl status NAME`. Some programs, such as
  nginx and MySQL, write their own files in `/var/log` instead.
- **Reading from the top.** Without options it starts with the oldest message, maybe months ago. Use
  `-e`, `-n` or `--since`.
- **A script stops and shows a page of text.** On a terminal, `journalctl` opens `less`. Add `--no-pager`.
