---
title: Run something on a schedule with cron
description: "Start a script every night or every five minutes with cron: write the line, avoid the usual traps, and find out why a job doesn't run."
category: Work on servers
keywords: [cron job, cron jobs, crontab syntax, schedule script, run every 5 minutes, crontab not working, cron environment, nightly backup, systemd timer, cron not running, works in terminal but not in cron, script not running in cron]
related: [commands/crontab, guides/systemd-timers, commands/flock, guides/script-template, guides/read-logs]
exercises: [every-night-at-three, works-here-not-there, cron-never-runs]
setup: |
  mkdir -p site bin .cache
  printf 'hello\n' > site/index.html
  cat > bin/nightly <<'EOF'
  #!/bin/bash
  tar -czf site.tar.gz site
  echo "backup done"
  EOF
  chmod +x bin/nightly
---

cron is a service that starts commands at fixed times. It runs whether you're logged in or not. You
give it a table with one line for each job, the *crontab*.

## The first job

```sh
crontab -e
```

This opens your table in an editor. (The first time, Debian and Ubuntu ask which one; 1 is `nano`, the easiest.) Add
one line, save, and leave the editor:

```
0 3 * * * /home/ada/bin/nightly
```

Every day at 3:00. There's nothing to restart. `crontab -l` shows the table.

You can also load it from a file or a pipe. That **replaces** the whole table, so keep the file:

```run
echo '0 3 * * * /home/learner/bin/nightly' > jobs.cron
crontab jobs.cron
crontab -l
```

```output
0 3 * * * /home/learner/bin/nightly
```

`crontab -r` deletes the whole table without asking, and on the keyboard, `r` is next to `e`.
Another reason to have it in a file. (This machine and Fedora keep a copy in `~/.cache/crontab`.
Debian and Ubuntu don't.)

## The five fields

```
┌ minute (0-59)
│ ┌ hour (0-23)
│ │ ┌ day of the month (1-31)
│ │ │ ┌ month (1-12)
│ │ │ │ ┌ day of the week (0-7, Sunday is 0 and 7)
0 3 * * 1  /path/to/command
```

| Line | Runs |
|---|---|
| `*/5 * * * *` | Every 5 minutes |
| `15 * * * *` | At 15 minutes past every hour |
| `0 3 * * *` | Every day at 3:00 |
| `30 7 * * 1-5` | Monday to Friday at 7:30 |
| `0 9,17 * * *` | At 9:00 and at 17:00 |
| `0 0 1 * *` | On the first of each month at midnight |
| `@reboot` | Once, when the machine starts |

`*` means "each". For other lines, [this page](/cron/) says in words when they run, and shows the next dates.
The usual mistake is `* 3 * * *`: that's every minute from 3:00 to 3:59, sixty
times.

If you set both the day of the month and the day of the week, the job runs when **either** fits.

cron checks the form of the line, and refuses what can't be:

```run
echo '0 25 * * * /home/learner/bin/nightly' | crontab -
```

```output
"-":1: bad hour
Invalid crontab file, can't install.
```

The old table is still there. For the time, cron uses the clock of the server, which is often set to
UTC.

## Why it works for you and not in cron

cron starts your command in another world than your terminal:

| | In your terminal | In cron |
|---|---|---|
| Folder | Where you are | Your home folder |
| `PATH` | Long, with your own folders | Only folders of the system, often just `/usr/bin:/bin` |
| `~/.bashrc` | Read | Not read: no aliases, no variables |
| Shell | Bash | `sh` |
| Output | On the screen | Sent as a mail, or lost |

You can imitate it. `env -i` starts with an empty environment:

```run
env -i HOME="$HOME" PATH=/usr/bin:/bin sh -c 'echo "PATH is $PATH"'
```

```output
PATH is /usr/bin:/bin
```

Run your script like that before you give it to cron. What fails here will also fail at night.

## A script that is ready for cron

`bin/nightly` packs a folder `site`, and expects it to be in the current folder. Make it independent
of that:

```run
cat > bin/nightly <<'END'
#!/bin/bash
set -euo pipefail
PATH=/usr/local/bin:/usr/bin:/bin
cd /home/learner
today=$(date +%F)
tar -czf "backup-$today.tar.gz" site
echo "$(date '+%F %T') wrote backup-$today.tar.gz"
END
cd /tmp
env -i /home/learner/bin/nightly
cd
```

```output
… wrote backup-….tar.gz
```

It ran from another folder and without any environment, so cron can run it.

## Keep the output

Send both kinds of output to a log, and add to it:

```
0 3 * * * /home/ada/bin/nightly >> /home/ada/nightly.log 2>&1
```

Without this, cron sends the output by mail to the user, if the server has a mail system at all.
Many haven't, and then the only trace of an error is lost: Ubuntu's log says
`No MTA installed, discarding output`. `MAILTO=ada@example.com` in the first
line of the table sends it elsewhere, and a job that prints nothing sends nothing.

## Watch it work

Don't wait until 3:00. Set the job to every minute, look at the log, then set the real time:

```sh
* * * * * /home/ada/bin/nightly >> /home/ada/nightly.log 2>&1
```

Did cron start it at all? On systems with systemd, ask the journal. This practice machine has none; the output
comes from an Ubuntu server:

```sh
sudo journalctl -u cron --since today
```

```
Dec 23 11:53:01 web01 CRON[4012]: pam_unix(cron:session): session opened for user ada…
Dec 23 11:53:02 web01 CRON[4023]: (ada) CMD (/home/ada/bin/nightly >> /home/ada/nightly.log 2>&1)
Dec 23 11:53:03 web01 CRON[4012]: pam_unix(cron:session): session closed for user ada
```

The line with `CMD` means that cron has started it. It says nothing about whether it worked.

The service is called `crond` on Fedora and Red Hat. Older systems write to `/var/log/syslog` or
`/var/log/cron`.

## Not twice at the same time

If a job runs every five minutes and once takes seven, two of them work on the same files. `flock`
lets the second one give up:

```
*/5 * * * * flock -n /tmp/import.lock /home/ada/bin/import
```

A job that can hang needs a limit too: `timeout 10m /home/ada/bin/import`.

## A percent sign ends the line

In a crontab, `%` means a new line. For this job, the shell gets only the part before the `%`, and
fails with a syntax error:

```
0 3 * * * tar -czf /backup/site-$(date +%F).tar.gz /srv/site
```

In the log you see where it was cut off: `(ada) CMD (tar -czf /backup/site-$(date +)`. Write `\%`, or better,
keep such things in a script and only the script's name in the table.

## Whose table?

Each user has one. A job in root's table (`sudo crontab -e`) runs with all rights, so give it only
what needs them. Check who may change a script that root runs: whoever can write to it is root the
next night.

System jobs can also be files in `/etc/cron.d/`. They have a sixth field with the user:

```
0 3 * * * backup /usr/local/bin/nightly
```

Without the user, or without a line break at the end, the whole file is ignored, and the log has an `ERROR`.

Scripts in `/etc/cron.daily/` run once a day, without a line of their own. On Debian and Ubuntu, the names in
both folders must not contain a dot: `cleanup.sh` is silently skipped.

## systemd timers

On most servers there's a second way, with two small files instead of one line. What to run is in
`/etc/systemd/system/nightly.service`:

```ini
[Service]
Type=oneshot
User=ada
ExecStart=/home/ada/bin/nightly
```

And when, in `/etc/systemd/system/nightly.timer`:

```ini
[Timer]
OnCalendar=*-*-* 03:00
Persistent=true

[Install]
WantedBy=timers.target
```

`sudo systemctl enable --now nightly.timer` switches it on. The output is in the journal, a job never runs twice at
once, and `Persistent=true` makes up for a run that was missed while the machine was off.
[systemd timers instead of cron](/guides/systemd-timers/) goes through it step by step.

## It doesn't run: a checklist

1. `crontab -l`: is the line there, for the right user?
2. `systemctl status cron`: is the service running?
3. Does the log say that it was started (`CMD`)? Then the script is the problem, not cron.
4. Full paths everywhere, in the line and in the script?
5. Is the script executable, and is its first line right? `ls -l`, `head -n 1`.
6. Is there a `%` in the line?
7. Did you redirect the output, and what does the file say?
8. What does `date` say on this server?

When you've finished trying, take the example job out again:

```run
crontab -r
```

```output
Backup of learner's previous crontab saved to …
```
