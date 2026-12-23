---
id: cron-never-runs
title: It never runs at night
kind: fix
level: Medium
topics: [scheduling, robust scripts]
check: state
edit: [shop/daily-sales.sh]
---

## Task

Every night at half past two, cron should run `~/shop/daily-sales.sh`. It writes yesterday's sales
to a file in `~/shop/reports`, for example `~/shop/reports/2026-11-05.txt`:

```
Sales of 2026-11-05
17 sales, 803.40 in total
```

A colleague writes:

> I used to start it by hand every morning, and that always worked. Since I left it to cron, there
> has been no report at all. If I run it myself, it works at once!

Repair it, so that the report is written when cron starts the job. It should still run once a night,
at 02:30. Change the script, the crontab or both.

You don't have to wait for the night: the check reads your crontab and starts the job the way cron
does.

## Hint 1

`crontab -l` shows what cron runs, and where its messages go. Read them: there are two different
problems. For each one, ask what is different when your colleague starts the script in a terminal: which
folder are they in, and what does the terminal know that cron doesn't?

## Hint 2

Let the script go to its own folder with `cd` before it uses names such as `data/…`. `type sum-sales`
shows where that command is: either write its full path, or add its folder to `PATH` in the script.
Try the result with an empty environment:
`env -i HOME="$HOME" PATH=/usr/bin:/bin ~/shop/daily-sales.sh`

## Explanation

The crontab sends the job's messages to a log, so that is the place to look:

```sh
crontab -l                      # … >> /home/learner/shop/daily-sales.log 2>&1
tail -n 2 ~/shop/daily-sales.log
```

```
daily-sales.sh: line 6: sum-sales: command not found
daily-sales.sh: line 7: reports/….txt: No such file or directory
```

A job in cron doesn't run in your terminal. Two things are different:

- **The folder.** Cron starts every job in your home folder. By hand, you were in `~/shop`, so
  `data` and `reports` were found. From the home folder they aren't.
- **The environment.** Your terminal has read `/etc/profile` and `~/.bashrc`. Cron reads neither, and its
  `PATH` is short. `type sum-sales` says `/usr/local/bin/sum-sales`, and that folder isn't in it.

Both are repaired at the top of the script:

```sh
PATH=$PATH:/usr/local/bin
cd ~/shop || exit 1
```

Now it works from anywhere. The same is possible in the crontab, with a line `PATH=…` above the job and
`cd /home/learner/shop && ./daily-sales.sh` as the command. There the folders have to be written out:
cron doesn't replace variables in such lines, so `PATH=$PATH:/usr/local/bin` would leave it with a
folder called `$PATH`.

To try a job without waiting, start it with hardly any environment, from the home folder:

```sh
cd; env -i HOME="$HOME" PATH=/usr/bin:/bin /bin/sh -c ~/shop/daily-sales.sh
```

Or let cron run it every minute for a while (`* * * * *`), and don't forget to change it back.

Without the `>> … 2>&1` in the crontab nobody would have seen the messages. Cron tries to send them by
mail, and many servers have no mail set up. Give every job a log.
