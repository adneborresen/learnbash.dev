---
id: every-night-at-three
title: Every night at three
module: servers
concept: "Letting cron start a command at fixed times"
introduces: [crontab]
reuses: [nano, "./", absolute path, "|", "{ }"]
check: state
---

## Story

`~/backup.sh` packs the shop's orders into an archive in `~/backups`. Femi starts it every evening
before he goes home. On two evenings last month he forgot, and one of the two was the evening before the
disk broke.

A server is awake at night anyway. It has a service called **cron** that starts programs at fixed times,
whether somebody is logged in or not. Each user can give it a list of jobs, one line for each. There is
one job on yours already: on weekdays at 7:15, it prints the open orders for the warehouse.

## Goal

Add a second line to your list of jobs, so that cron runs `/home/learner/backup.sh` **every night at
three o'clock**: every day of the year, once a night.

The job that is there already stays exactly as it is.

You don't have to stay up. The check reads your list, works out when the job would run, and then starts
it the way cron does.

## Hint 1

The list is called a *crontab*, a "cron table", and there is a command of the same name. It can show the
list and open it in an editor. The line that is there shows you the form: five fields for the time, then
the command.

## Hint 2

`crontab -l` shows the list. `crontab -e` opens it in nano: save and close it, and the new list is in
effect. The five fields are:

```
minute  hour  day of the month  month  day of the week   command
```

A `*` in a field means "every". Three o'clock is hour 3 **and** minute 0.

## Hint 3

Run `crontab -e` and add this line below the other one:

```
0 3 * * * /home/learner/backup.sh
```

Save with <kbd>Ctrl</kbd>+<kbd>O</kbd> and <kbd>Enter</kbd>, leave with <kbd>Ctrl</kbd>+<kbd>X</kbd>,
and look at the result with `crontab -l`.

## Explanation

**cron** wakes up once a minute, compares the clock with every line of every list, and starts what fits.

```
0 3 * * * /home/learner/backup.sh
│ │ │ │ └ day of the week (0-7, both 0 and 7 are Sunday)
│ │ │ └ month (1-12)
│ │ └ day of the month (1-31)
│ └ hour (0-23)
└ minute (0-59)
```

| Fields | Runs |
|---|---|
| `0 3 * * *` | every night at 3:00 |
| `15 7 * * 1-5` | Monday to Friday at 7:15 |
| `*/10 * * * *` | every ten minutes |
| `0 8,18 * * *` | at 8:00 and at 18:00 |
| `30 23 1 * *` | on the first of each month at 23:30 |

Two mistakes are so common that it's worth looking at each new line twice:

- **`3 0 * * *`** runs at 0:03. The minute comes first, which is the opposite of how we write the time.
- **`* 3 * * *`** runs at 3:00, 3:01, 3:02 and so on until 3:59, sixty times. The `*` means every
  minute.

| Command | Does |
|---|---|
| `crontab -l` | prints your list |
| `crontab -e` | opens it in an editor |
| `crontab FILE` | **replaces** the list with the contents of the file |
| `crontab -r` | deletes the whole list, without asking |

On the keyboard, `r` is next to `e`. So keep a copy: `crontab -l > my-jobs.txt`. The `crontab` of this
machine saves the previous list by itself and says where, but you can't count on that elsewhere. Which
editor `crontab -e` opens is different from machine to machine, too. On many servers it is vi.

If you want to add a line without an editor, put the old list and the new line together and hand both
over. `-` stands for the input:

```sh
{ crontab -l; echo '0 3 * * * /home/learner/backup.sh'; } | crontab -
```

cron goes by the clock of the server, and that is often set to UTC. "Three at night" may be the middle
of the morning for your customers. `date` shows which time it is for the server.

A job that works when you type it doesn't always work in cron. That's the subject of the next challenge.
