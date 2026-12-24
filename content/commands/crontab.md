---
title: crontab
description: Shows and edits the list of commands that cron runs for you at fixed times.
category: Processes
keywords: [cron, schedule a job, run every day, run every 5 minutes, scheduled task, automatic backup, at night, "bad minute errors in crontab file, can't install"]
usage: crontab [-l | -e | -r] [FILE]
options:
  - flags: ["-l"]
    text: Show your scheduled jobs.
  - flags: ["-e"]
    text: Open your scheduled jobs in an editor, and put them into effect when you save.
  - flags: ["-r"]
    text: Delete all your scheduled jobs, without asking.
  - flags: ["-i"]
    text: Ask before deleting, together with -r.
  - flags: ["-u"]
    arg: USER
    text: Work on the jobs of this user. Only root may do that.
  - flags: ["-T"]
    arg: FILE
    text: Check whether the file is a valid list of jobs, without using it. Debian and Ubuntu call this option -n.
related: [guides/cron, commands/date, commands/flock, commands/nohup, commands/systemctl, howto/change-the-default-editor]
exercises: [every-night-at-three, works-here-not-there, cron-never-runs, lost-changes]
setup: |
  mkdir -p .cache
  cat > jobs.txt <<'EOF'
  # back up the orders every night
  0 3 * * * /home/learner/backup.sh >> /home/learner/backup.log 2>&1
  EOF
  printf '0 25 * * * /home/learner/backup.sh\n' > wrong.txt
---

## A line for each job

`crontab -e` opens your list in an editor. Each line is five time fields and a command:

```sh
# minute  hour  day of month  month  day of week   command
0 3 * * *  /home/ada/backup.sh
```

This runs every day at 3:00. `*` means "every". When you save and leave the editor, the list is in effect. The
first time, Debian and Ubuntu ask which editor you want; 1 is `nano`, the easiest. If you don't get on with
the editor that opens, choose another: `EDITOR=nano crontab -e`.

| Field | Values |
|---|---|
| minute | 0 to 59 |
| hour | 0 to 23 |
| day of the month | 1 to 31 |
| month | 1 to 12 |
| day of the week | 0 to 7; both 0 and 7 are Sunday |

| Example | Runs |
|---|---|
| `*/5 * * * *` | every five minutes |
| `30 8 * * 1-5` | Monday to Friday at 8:30 |
| `0 9,17 * * *` | every day at 9:00 and 17:00 |
| `0 0 1 * *` | at midnight on the first of each month |
| `@reboot` | once after the machine starts |

[When does this cron job run?](/cron/) puts a line into words and shows the next dates.

Minutes come first. `3 0 * * *` is three minutes past midnight, and `* 3 * * *` runs sixty times, every minute
from 3:00 to 3:59.

If both the day of the month and the day of the week are given, the job runs when *either* fits.

## Show and replace the list

`crontab -l` prints your jobs. `crontab FILE` replaces them all by the lines in a file, which is useful in
scripts:

```run
crontab -l
crontab jobs.txt
crontab -l
```

```output
no crontab for learner
# back up the orders every night
0 3 * * * /home/learner/backup.sh >> /home/learner/backup.log 2>&1
```

To add one line and keep the rest, print the old list and the new line into `crontab -`:

```run
(crontab -l; echo '0 * * * * /home/learner/check.sh') | crontab -
crontab -l
```

```output
...
# back up the orders every night
0 3 * * * /home/learner/backup.sh >> /home/learner/backup.log 2>&1
0 * * * * /home/learner/check.sh
```

A list with a mistake isn't accepted, and the old one stays:

```run
crontab wrong.txt
```

```output
"wrong.txt":1: bad hour
Invalid crontab file, can't install.
```

## Keep a copy

`crontab -r` deletes everything at once, without asking, and `r` is next to `e` on the keyboard. Save a copy
from time to time, and put it back like this:

```run
crontab -l > crontab.backup
crontab -r
crontab crontab.backup
crontab -l | wc -l
```

```output
...
3
```

Some versions, like the one here, save the previous list themselves, in `~/.cache/crontab/crontab.bak`.

## It works in the terminal, but not in cron

Cron starts jobs without your `~/.bashrc`, in your home folder, with `sh` and a short `PATH`: only folders of the
system, and often just `/usr/bin:/bin`. So:

- Write full paths: `/home/ada/backup.sh`, `/usr/local/bin/node`. Or put a line such as
  `PATH=/usr/local/bin:/usr/bin:/bin` at the top of the list.
- Send the output to a file with `>> FILE 2>&1`. Otherwise cron tries to mail it to you, and on most machines
  you never see it. On Ubuntu, the system's log then says `No MTA installed, discarding output`.
- A `%` in the command means "new line". Write `\%`, for example `date +\%F`, or put the command in a script.

To test a job without waiting, set it to `* * * * *` for a few minutes and watch the log. The system's own log
says whether cron started it at all: `sudo journalctl -u cron` on Debian and Ubuntu, `-u crond` on Fedora.

## Usual mistakes

- **The time zone.** Servers often run on UTC. `date` shows the time cron goes by.
- **Two runs at once.** If a job can take longer than the time between two runs, use
  [`flock`](/commands/flock/).
- **`bad minute`, `bad day-of-week`, then `errors in crontab file, can't install`**: a value is too big or a field is missing. `"c":0` before it is the
  file and the line, counted from 0. The old list stays as it was. [Check the line here](/cron/).
- **`missing newline before EOF`**: a list from a file must end with a line break. Press Enter after the last line.
- **`sudo crontab -e`** edits root's list, not yours. The jobs then run as root, and their files belong to
  root.
- **The machine was off at 3:00.** The job isn't made up for later. `anacron` or a systemd timer can do that.
