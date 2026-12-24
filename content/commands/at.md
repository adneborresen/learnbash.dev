---
title: at
description: Runs a command once at a later time, such as tonight at ten or in two hours; atq lists the jobs, atrm removes them.
category: Processes
keywords: [run once later, schedule a command, run at a certain time, delayed start, atq, atrm, batch, one-time job, "now + 2 hours"]
usage: at [OPTION]... TIME
options:
  - flags: ["-f"]
    arg: FILE
    text: Read the commands from this file instead of the input.
  - flags: ["-l"]
    text: List the waiting jobs, like atq.
  - flags: ["-c"]
    arg: JOB
    text: Show what this job will run.
  - flags: ["-d", "-r"]
    arg: JOB
    text: Remove this job, like atrm.
  - flags: ["-m"]
    text: Send a mail when the job has ended, even if it printed nothing.
  - flags: ["-M"]
    text: Never send a mail.
  - flags: ["-t"]
    arg: TIME
    text: Take the time as digits, in the form YYYYMMDDhhmm.
related: [commands/crontab, guides/cron, commands/sleep, commands/nohup, commands/date]
exercises: []
setup: |
  printf '#!/bin/bash\necho "214 orders exported"\n' > export.sh
  chmod +x export.sh
---

`at` isn't on this practice machine; the examples come from a server.

## Once, tonight at ten

Give the time to `at`, and the command through its input:

```sh
echo "$HOME/export.sh > $HOME/export.log 2>&1" | at 22:00
```

```
warning: commands will be executed using /bin/sh
job 4 at Sun Mar  2 22:00:00 2025
```

You can log out now. The job runs at that time, in the folder you're in at the moment and with your current environment variables.
If 22:00 has already passed today, it means tomorrow. If the machine is off at that time, the job runs as soon as it's on again.

For work that repeats, use [`crontab`](/commands/crontab/).

## Several commands

`at` without a pipe asks for them. Type one per line and press Ctrl+D at the end:

```
$ at 22:00
warning: commands will be executed using /bin/sh
at Sun Mar  2 22:00:00 2025
at> cd /srv/shop
at> ./export.sh > export.log 2>&1
at> <EOT>
job 5 at Sun Mar  2 22:00:00 2025
```

In a script, a here-document does the same, and `at -f FILE 22:00` reads them from a file.

## Say when

| Time | Meaning |
|---|---|
| `at 22:00` | today, or tomorrow if it's later already |
| `at now + 2 hours` | also with `minutes`, `days` and `weeks` |
| `at 16:00 tomorrow` | tomorrow afternoon |
| `at 9am Mon` | on Monday morning |
| `at 09:30 2025-03-14` | on this date; the time comes first |
| `at midnight` | at 0:00 tonight |

The answer shows the date it understood. Read it before you rely on it.

## Look and cancel

```sh
atq
```

```
5	Sun Mar  2 22:00:00 2025 a ada
4	Sun Mar  2 22:00:00 2025 a ada
```

The number in front is the job. `at -c 4` prints what it will do: a long list of your variables, then your command and an empty
line. So the end is enough:

```sh
at -c 4 | tail -n 2
```

```
/home/ada/export.sh > /home/ada/export.log 2>&1

```

`atrm` removes the job, without asking:

```sh
atrm 4
```

## When the machine isn't busy

`batch` has no time. It runs the job as soon as the load of the system falls below a limit, normally 1.5:

```sh
echo "/srv/shop/make-thumbs" | batch
```

## Without at

Many systems don't have it. Install the package `at` and start its service with `sudo systemctl enable --now atd`. With systemd you
can also do without:

```sh
sudo systemd-run --uid=ada --on-active=2h /home/ada/export.sh
```

`systemctl list-timers` shows it until it has run, up to a minute late, and `sudo journalctl -t export.sh` what it printed.
Unlike the jobs of `at`, it's lost when the machine restarts. For a short delay, `sleep` is enough:

```run
(sleep 2; ./export.sh > export.log) &
sleep 3
cat export.log
```

```output
[1] …
[1]+  Done                    ( sleep 2; ./export.sh > export.log )
214 orders exported
```

This one ends when you close the terminal or restart the machine. Jobs of `at` don't.

## Usual mistakes

- **You never see the output.** `at` sends it by mail, and most machines have no mail set up. The log then says
  `Exec failed for mail command`. Redirect the output into a file, as above.
- **It works in Bash, but not with `at`.** The commands are run by `sh`. Put them into a script that starts with `#!/bin/bash`, and
  give `at` the script.
- **`Can't open /run/atd.pid to signal atd. No atd running?`** The job is stored, but nothing starts it. Start the service with
  `sudo systemctl enable --now atd`.
- **`Garbled time`**: the date stands before the time, or a word is wrong. The line above it names the place: `Last token seen: 09:30`.
- **`You do not have permission to use at`**: the administrator only allows it for users in `/etc/at.allow`, or has put you into
  `/etc/at.deny`.
- **On a Mac**, `at` accepts jobs but doesn't run them until root has switched its service `atrun` on.
