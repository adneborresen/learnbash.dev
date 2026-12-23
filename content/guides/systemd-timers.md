---
title: systemd timers instead of cron
description: "Start a script at fixed times with a systemd timer: the two files, OnCalendar with the cron line for each schedule, missed runs, and a message when it fails."
category: Work on servers
keywords: [systemd timer, cron alternative, OnCalendar, OnCalendar examples, OnBootSec, systemd timer example, list-timers, systemd-run, enable-linger, schedule script systemd, cron vs systemd timer, missed cron job]
related: [guides/cron, guides/run-a-script-as-a-service, commands/systemctl, commands/journalctl, howto/send-a-message-when-it-fails, guides/monitor-a-server]
exercises: [works-here-not-there, every-night-at-three]
setup: |
  mkdir -p /srv/shop
  printf '<h1>Shop</h1>\n' > /srv/shop/index.html
  install -d -o learner /var/backups/shop
  cat > /usr/local/bin/shop-backup <<'END'
  #!/bin/bash
  set -euo pipefail
  file=/var/backups/shop/$(date +%F).tar.gz
  tar -czf "$file" -C /srv shop
  echo "wrote $file"
  END
  chmod 755 /usr/local/bin/shop-backup
---

A timer is systemd's way to start something at certain times. It does the same as a line in a
[crontab](/guides/cron/), and needs two small files instead of one line. If you only look for the right `OnCalendar`,
go on to [the table](#times-oncalendar).

## When is it worth it?

| | cron | Timer |
|---|---|---|
| To set up | One line | Two files |
| Output | By mail, or lost, or in a file that you name | In the journal, with the time and the exit status |
| When does it run next, and when did it last run? | You work it out | `systemctl list-timers` |
| The machine was off at that time | The run is lost | It can be made up for |
| The last run hasn't ended yet | A second one starts | It waits for the end |
| It failed | You have to notice | Another service can tell you |

A small job that has worked in cron for years can stay there. For a backup, or anything else that somebody has
to notice when it's missing, a timer is worth the second file.

## 1. A script that needs nothing from your terminal

This one packs a folder and says what it wrote:

```run
cat /usr/local/bin/shop-backup
```

```output
#!/bin/bash
set -euo pipefail
file=/var/backups/shop/$(date +%F).tar.gz
tar -czf "$file" -C /srv shop
echo "wrote $file"
```

systemd starts it in the folder `/`, with a short `PATH`, and without your `.bashrc` and your variables. You can try that
beforehand:

```run
env -i -C / PATH=/usr/local/bin:/usr/bin:/bin /usr/local/bin/shop-backup
```

```output
wrote /var/backups/shop/….tar.gz
```

`env -i` starts it with an empty environment, `-C /` in that folder. What isn't found here won't be found at night
either. Only the permissions are different: the service runs as root.

## 2. The two files

This practice machine has no systemd. The output from here on comes from an Ubuntu server.

`/etc/systemd/system/shop-backup.service` says **what** to run:

```ini
[Unit]
Description=Back up the shop

[Service]
Type=oneshot
ExecStart=/usr/local/bin/shop-backup
TimeoutStartSec=30min
```

`/etc/systemd/system/shop-backup.timer` says **when**:

```ini
[Unit]
Description=Back up the shop every night

[Timer]
OnCalendar=*-*-* 03:00
RandomizedDelaySec=15min
Persistent=true

[Install]
WantedBy=timers.target
```

They belong together because they have the same name.

| Line | Meaning |
|---|---|
| `Type=oneshot` | The script does its work and ends. It isn't a program that keeps running |
| `TimeoutStartSec` | Stop it if it takes longer. Without this line, a script that hangs blocks all later runs |
| `OnCalendar` | The time, here every day at 3:00 |
| `RandomizedDelaySec` | Wait for a random time on top, at most this long, so that twenty servers don't all start at 3:00 |
| `Persistent=true` | If the machine was off at that time, run it soon after the next start |
| `WantedBy=timers.target` | Start the timer with the machine, once it's enabled |

The service has no `[Install]`, because it's the timer that starts it. It runs as root unless you add a line `User=`.
That line, and variables for the script, are in [the guide about services](/guides/run-a-script-as-a-service/).

## 3. Start the service by hand

Don't wait until 3:00 to find out whether it works:

```sh
sudo systemctl daemon-reload              # read the new files
sudo systemctl start shop-backup.service
sudo journalctl -u shop-backup -n 20
```

```
Dec 23 11:49:01 web01 systemd[1]: Starting shop-backup.service - Back up the shop...
Dec 23 11:49:02 web01 shop-backup[3304]: wrote /var/backups/shop/2026-12-23.tar.gz
Dec 23 11:49:02 web01 systemd[1]: shop-backup.service: Deactivated successfully.
Dec 23 11:49:02 web01 systemd[1]: Finished shop-backup.service - Back up the shop.
```

With `Type=oneshot`, `start` waits until the script has ended, and says so if it failed. Everything the script printed is
in the journal, error messages too.

## 4. Switch on the timer

Enable the **timer**, not the service:

```sh
sudo systemctl enable --now shop-backup.timer
systemctl list-timers shop-backup
```

```
NEXT                        LEFT LAST PASSED UNIT              ACTIVATES
Thu 2026-12-24 03:10:01 UTC  15h -         - shop-backup.timer shop-backup.service
```

`NEXT` is the next run, with the random delay already added. `LAST` is empty until the timer has started it for the
first time; your own test doesn't count. Without a name, the command lists all timers of the machine, and there are
more than you'd think: log rotation, updates, certificates.

If the job was in a crontab before, delete it there now. Otherwise it runs twice.

`sudo systemctl disable --now shop-backup.timer` switches it off again. After that, you can delete the two files.

## Times: OnCalendar

The full form is `Mon..Fri *-*-* 07:30:00`: days of the week, date, time. `*` means "each". You can leave out the
days of the week, the date and the seconds.

| Runs | `OnCalendar=` | In cron |
|---|---|---|
| Every 5 minutes | `*:0/5` | `*/5 * * * *` |
| At 15 minutes past every hour | `*:15` | `15 * * * *` |
| Every hour | `hourly` | `0 * * * *` |
| Every day at 3:00 | `*-*-* 03:00` | `0 3 * * *` |
| At 9:00 and at 17:00 | `09,17:00` | `0 9,17 * * *` |
| Monday to Friday at 7:30 | `Mon..Fri 07:30` | `30 7 * * 1-5` |
| Every Monday at 3:00 | `Mon 03:00` | `0 3 * * 1` |
| On the first of each month at 3:00 | `*-*-01 03:00` | `0 3 1 * *` |
| On the last day of each month at 3:00 | `*-*~01 03:00` | only with a test in the command |
| On the first Monday of each month at 3:00 | `Mon *-*-01..07 03:00` | only with a test in the command |

You have the line of a crontab already? [This page](/cron/) turns it into `OnCalendar`.

Several `OnCalendar` lines in one timer all count. Before you use one, ask systemd how it reads it:

```sh
systemd-analyze calendar --iterations=3 'Mon..Fri 07:30'
```

```
  Original form: Mon..Fri 07:30
Normalized form: Mon..Fri *-*-* 07:30:00
    Next elapse: Thu 2026-12-24 07:30:00 UTC
       From now: 19h left
   Iteration #2: Fri 2026-12-25 07:30:00 UTC
       From now: 1 day 19h left
   Iteration #3: Mon 2026-12-28 07:30:00 UTC
       From now: 4 days left
```

`Next elapse` is the next time. A cron line isn't understood:
`Failed to parse calendar specification '0 3 * * *': Invalid argument`.

## A distance instead of a time

```ini
[Timer]
OnBootSec=2min
OnUnitActiveSec=15min
```

This starts the service two minutes after the machine, and then again 15 minutes after each start of the service. If the
machine has been running for longer when you switch on the timer, the first run comes at once.
`OnUnitInactiveSec` counts from the end of the service instead. You need the first line too. `OnUnitActiveSec`
alone waits for a first run that never comes. A test by hand counts as one, so you only notice after the next restart.

`Persistent=true` has no effect here. It only works with `OnCalendar`.

## A message when it fails

`systemctl --failed` lists what went wrong, if you remember to look. `OnFailure=` starts another service at that moment.
Add it to `shop-backup.service`, under `[Unit]`:

```ini
OnFailure=alert@%n.service
```

`%n` is the full name of the service. The file `/etc/systemd/system/alert@.service` serves all your jobs, because `%i` stands
for what comes after the `@`:

```ini
[Unit]
Description=Report that %i failed

[Service]
Type=oneshot
ExecStart=/usr/local/bin/alert %i
```

And `/usr/local/bin/alert` sends the last lines of the log
[to a chat or a phone](/howto/send-a-message-when-it-fails/#where-to-send-it):

```sh
#!/bin/bash
curl -fsS -m 10 --retry 3 -o /dev/null https://ntfy.example.com/web01 \
  --data-raw "$1 failed on $HOSTNAME: $(journalctl -u "$1" -n 10 -o cat)"
```

The last four or five lines are from systemd and only say that it failed. Ten lines also hold what the script said.

Make the file executable, run `sudo systemctl daemon-reload`, and let the job fail once on purpose. Rename the folder
that it packs, for example, and start the service. The message has to arrive.

## Timers of your own

Without root, put the same two files into `~/.config/systemd/user/`, and add `--user` to each command. In the files,
`%h` is your home folder:

```ini
ExecStart=%h/bin/tidy-downloads
```

```sh
systemctl --user daemon-reload
systemctl --user enable --now tidy-downloads.timer
systemctl --user list-timers
journalctl --user -u tidy-downloads
```

Your own services normally end when you log out, and the timers with them. On a server, allow them to go on:

```sh
loginctl enable-linger
```

From then on they start with the machine, whether you log in or not.

## Once, in two hours

`systemd-run` makes a timer without any file:

```sh
sudo systemd-run --on-active=2h --unit=late-backup /usr/local/bin/shop-backup
```

```
Running timer as unit: late-backup.timer
Will run service as unit: late-backup.service
```

`sudo systemctl stop late-backup.timer` cancels it. With `--on-calendar='23:30'` you name a time. Such a timer is
forgotten when the machine restarts. [`at`](/commands/at/) keeps its jobs.

## Change a timer that came with a package

```sh
sudo systemctl edit apt-daily-upgrade.timer
```

This opens a file of your own, which updates don't overwrite. Write between the two comments at the top, because
everything below them is ignored. `OnCalendar` lines add up, so first clear the old ones with an empty value:

```ini
[Timer]
OnCalendar=
OnCalendar=*-*-* 04:00
```

The other lines still count. This timer has `RandomizedDelaySec=60m`, so it now runs between 4:00 and 5:00.
`systemctl list-timers apt-daily-upgrade` shows when.

## Usual mistakes

- **The service is enabled, or the timer only started.** The first gives `The unit files have no installation config`.
  After the second, everything works until the next restart. It has to be `enable --now NAME.timer`.
- **Edited, but the old time still counts.** `list-timers` shows it. Run `sudo systemctl daemon-reload` after each change to one
  of the files.
- **`inactive (dead)` in the status of the service.** That's right between two runs. `failed` would be wrong.
- **`Job failed`** when you start the timer, and in the journal `Refusing to start, unit shop-backup.service to trigger not
  loaded`: there's no service with the same name as the timer, or it has a mistake. Compare the two names with
  `ls /etc/systemd/system`.
- **`has a bad unit file setting`**: there's a mistake in one of the files.
  `systemd-analyze verify /etc/systemd/system/shop-backup.timer` names the line, also if it's in the service.
- **`HOME: unbound variable`**, or files in the wrong place. For a service that runs as root, `HOME` isn't set. Write full paths
  in the script.
- **`Neither a valid executable name nor an absolute path`**: `ExecStart=` needs the full path, not `./shop-backup`.
- **`>>`, `|`, `&&` or `$(date)` in `ExecStart`.** systemd isn't a shell. Such things belong in the script. A `%` has a meaning
  too, as in a crontab: write `%%`.
- **It starts some seconds late.** systemd may shift a run by up to a minute, to do several things at once. If it
  matters, add `AccuracySec=1s`.
- **The wrong hour.** The time is that of the server, often UTC; `timedatectl` shows it. You can name a time zone:
  `OnCalendar=*-*-* 03:00 Europe/Oslo`. Avoid the hour that the clock skips on a Sunday in spring, in most of Europe and
  North America the one from 2:00 to 3:00. The timer skips it too, and there's no run on that day.
- **`Failed to connect to bus: No medium found`** with `--user`: you changed to that user with `sudo` or `su`. Log in as that
  user, or write `sudo systemctl --user -M bob@ list-timers`.
