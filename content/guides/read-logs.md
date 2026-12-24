---
title: Read logs
description: "Find out what happened on a server: where the logs are, how to search and follow them, journalctl, and how to get from thousands of lines to a cause."
category: Work on servers
keywords: [log files, /var/log, journalctl, tail -f, find errors in log, syslog, nginx access log, analyse log, log rotation, dmesg, parse apache log]
related: [commands/grep, commands/tail, commands/journalctl, commands/less, guides/one-liners]
exercises: [which-log-broke, follow-the-log, traffic-report, squeeze-the-logs, busiest-hour, log-rotation-broke, slowest-requests, status-codes]
setup: |
  mkdir -p logs
  cat > logs/shop.log <<'EOF'
  2026-03-05 09:00:02 INFO  start version 4.2
  2026-03-05 09:41:10 INFO  order 1041 paid
  2026-03-05 09:58:31 WARN  database slow: 2.1 s
  2026-03-05 10:02:07 ERROR database: connection refused
  2026-03-05 10:02:07 ERROR order 1042 failed
  2026-03-05 10:02:19 ERROR order 1043 failed
  2026-03-05 10:05:44 INFO  database connected
  2026-03-05 10:06:01 INFO  order 1043 paid
  EOF
  cat > logs/access.log <<'EOF'
  10.0.0.7 - - [05/Mar/2026:09:41:10 +0000] "POST /pay HTTP/1.1" 200 120
  10.0.0.9 - - [05/Mar/2026:10:02:07 +0000] "POST /pay HTTP/1.1" 500 88
  10.0.0.8 - - [05/Mar/2026:10:02:19 +0000] "POST /pay HTTP/1.1" 500 88
  10.0.0.9 - - [05/Mar/2026:10:03:15 +0000] "GET /lamp HTTP/1.1" 200 900
  10.0.0.8 - - [05/Mar/2026:10:06:01 +0000] "POST /pay HTTP/1.1" 200 120
  EOF
  printf '2026-03-04 16:20:55 ERROR payment: card refused\n2026-03-04 17:00:00 INFO  stop\n' | gzip > logs/shop.log.1.gz
---

A program can't show a message to anybody at three in the morning. It writes to a log. When
something goes wrong, the answer is usually there, among many lines that don't matter.

## Where are they?

| What | Where |
|---|---|
| Services on systems with systemd | The journal: `sudo journalctl -u NAME` |
| The system itself | `/var/log/syslog` (Debian, Ubuntu), `/var/log/messages` (Fedora, Red Hat), or the journal |
| Logins | `/var/log/auth.log` or `/var/log/secure`, or the journal |
| nginx, Apache | `/var/log/nginx/`, `/var/log/apache2/`, `/var/log/httpd/` |
| Kernel and hardware | `sudo dmesg -T`, `sudo journalctl -k` |
| Containers | `docker logs NAME` |
| Your own application | Its settings say where |

If you don't know, look at what was written to last:

```sh
sudo ls -lt /var/log | head
```

Most logs can only be read with `sudo`, or as a member of the group `adm`.

## Start at the end

What just happened is in the last lines. `tail` shows them, `less +G` opens the file at the end:

```run
tail -n 3 logs/shop.log
```

```output
2026-03-05 10:02:19 ERROR order 1043 failed
2026-03-05 10:05:44 INFO  database connected
2026-03-05 10:06:01 INFO  order 1043 paid
```

To watch lines as they arrive, use `-F`. Then do what fails, and see what is written:

```sh
tail -F logs/shop.log
```

Ctrl+C ends it. Unlike `-f`, `-F` goes on when the log is replaced by a new file, which happens
every night or every week on most servers. In `less`, press `F` for the same and `/` to search.

## Look for the first error, not the last

One cause often produces many errors. Look for the first:

```run
grep -n -m 1 ERROR logs/shop.log
```

```output
4:2026-03-05 10:02:07 ERROR database: connection refused
```

`-m 1` stops after one match and `-n` shows the line number. Now read what's around it. The lines
just before the first error are the most valuable of all:

```run
grep -m 1 -B 2 -A 2 ERROR logs/shop.log
```

```output
2026-03-05 09:41:10 INFO  order 1041 paid
2026-03-05 09:58:31 WARN  database slow: 2.1 s
2026-03-05 10:02:07 ERROR database: connection refused
2026-03-05 10:02:07 ERROR order 1042 failed
2026-03-05 10:02:19 ERROR order 1043 failed
```

The orders failed because the database refused, and it had been slow four minutes earlier. So the
next log to read is the one of the database.

Not every program writes `ERROR`. Try several words, in any case:

```sh
grep -iE 'error|fail|fatal|denied|refused|timeout|exception' app.log | less
```

## Only a certain time

If you know when it happened, that's the best filter. If the time is at the beginning of the line,
search for it like for any other text:

```run
grep '^2026-03-05 10:0[2-5]' logs/shop.log
```

```output
2026-03-05 10:02:07 ERROR database: connection refused
2026-03-05 10:02:07 ERROR order 1042 failed
2026-03-05 10:02:19 ERROR order 1043 failed
2026-03-05 10:05:44 INFO  database connected
```

Check the time zone. Servers often log in UTC, and you hear about the problem in local time. `date`
on the server tells you what it thinks.

## Count instead of reading

When there are thousands of lines, look for what is frequent. Cut away what differs in every line,
the date and numbers, and count the rest:

```run
grep ERROR logs/shop.log | cut -d' ' -f4- | sed 's/[0-9]\+/N/g' |
  sort | uniq -c | sort -rn
```

```output
      2 order N failed
      1 database: connection refused
```

This turns ten thousand lines into five kinds of problem.

## The log of a web server

nginx and Apache write one line for each request: address, time, request, status code, size. The
status is the ninth word:

```run
awk '$9 >= 500 { print $4, $6, $7, $9 }' logs/access.log
```

```output
[05/Mar/2026:10:02:07 "POST /pay 500
[05/Mar/2026:10:02:19 "POST /pay 500
```

| Status | Means |
|---|---|
| 200, 204 | Fine |
| 301, 302, 304 | Go elsewhere; nothing new |
| 401, 403 | Not logged in; not allowed |
| 404 | No such page |
| 500 | The application behind it failed. Read its own log |
| 502, 503, 504 | The application isn't running, is overloaded, or takes too long |

For 5xx, the reason isn't in this log. It's in the `error.log` next to it and in the log of the
application, at the same time.

## Older logs

So that they don't fill the disk, logs are rotated: `shop.log` becomes `shop.log.1`, then
`shop.log.2.gz`, and the oldest is deleted. `zgrep`, `zcat` and `zless` read the compressed ones
without unpacking:

```run
ls logs
zgrep ERROR logs/shop.log.1.gz
```

```output
access.log  shop.log  shop.log.1.gz
2026-03-04 16:20:55 ERROR payment: card refused
```

If the log you're looking at is empty or starts at midnight, look in `.1`. The program [`logrotate`](/commands/logrotate/)
does this, and its rules are in `/etc/logrotate.d/`.

## The journal

On most current systems, systemd collects the output of all services. This machine doesn't have it.
On a server:

```sh
sudo journalctl -u ssh                   # one service
sudo journalctl -u ssh -f                # follow it
sudo journalctl -u ssh --since '1 hour ago'
sudo journalctl --since '2026-03-05 10:00' --until '2026-03-05 10:10'
sudo journalctl -p err -b                # errors since the last start
sudo journalctl -b -1 -e                 # the last lines before that start
```

The last one is for a server that restarted by itself: it shows what happened just before. If the machine
crashed, the lines break off in the middle of ordinary work. If somebody restarted it, the last ones are
about stopping services. `-e` jumps to the end. In a pipe, all lines are printed, so you can use `grep`.

`sudo systemctl status ssh` shows the last ten lines as well, which is often enough. For nginx, the journal only
has starts and stops: the requests and most errors are in its own files.

## Several logs together

Something passes through three programs, and each has its own log. If the lines start with the same
form of date, `sort` puts them in order:

```sh
sort shop.log database.log | grep '2026-03-05 10:0'
```

Many applications give each request a number and write it into every line. Then
`grep -r THAT-NUMBER /var/log/shop/` shows its whole way.

## In short

1. When did it happen, in the server's time?
2. Which program was it? Start with that log.
3. The **first** error, and the lines before it.
4. Does it name another program or file? Go there, same time.
5. Has it happened before? Count, and look in older logs.
6. What changed just before? An update, a new version, a full disk.
