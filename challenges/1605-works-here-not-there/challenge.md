---
id: works-here-not-there
title: "Works here, not in cron"
module: servers
concept: "The bare surroundings in which cron runs a command"
introduces: [cron environment]
reuses: [crontab, PATH, absolute path, ">>", "2>&1", type, "|| exit"]
check: state
edit: [shelf/make-list.sh]
other_ways:
  all-in-the-crontab: "The script stays as it was. The crontab sets PATH itself and changes to the folder first."
---

## Story

Every morning at six, cron runs `~/shelf/make-list.sh`. It takes the supplier's prices in pounds, turns
them into euros and writes `~/shelf/list.txt`, from which the shelf labels are printed.

That was the idea. When Marisol comes in, the list is always the old one. She then types `cd ~/shelf`
and `./make-list.sh`, and it works, every time. "So the script is fine", she says, "and cron is broken."
Nobody has ever seen an error message.

## Goal

Make the job work when **cron** starts it. Change the script, the crontab or both, so that in the end:

- cron's job writes the complete `~/shelf/list.txt`, still every day at 6:00
- everything the job prints, error messages as well, is **added** to `~/shelf/job.log`

The second point is for the next time something goes wrong. The check starts the job the way cron does,
on a good morning and on a bad one.

## Hint 1

Marisol goes to the folder first. Does cron? And there is an empty `list.txt` in your home folder. Who
may have put it there? Look at each name in the script and ask: would this be found from another folder,
by somebody who knows hardly any places to look for programs?

## Hint 2

cron starts a job in your **home folder**, and its `PATH` only has the folders of the system, such as
`/usr/bin` and `/bin`. `type to-euro` tells you where that program is. You can imitate cron. `env -i`
starts a program without your variables, and only with those that you name:

```sh
cd
env -i HOME="$HOME" PATH=/usr/bin:/bin ~/shelf/make-list.sh
```

In the crontab, `>>` and `2>&1` work as they did with the nightly job in part 4: together they add all
output to a file.

## Hint 3

The script needs two changes: a line `cd /home/learner/shelf || exit 1` below the comment, and
`/usr/local/bin/to-euro` instead of `to-euro`.

In the crontab (`crontab -e`), the line becomes:

```
0 6 * * * /home/learner/shelf/make-list.sh >> /home/learner/shelf/job.log 2>&1
```

## Explanation

The script was fine, and so was cron. They only didn't mean the same by "here". A program doesn't just
run; it runs somewhere, with certain variables, and cron's surroundings are very bare:

| | In your terminal | In cron |
|---|---|---|
| Folder | wherever you are | your home folder |
| `PATH` | long, with `/usr/local/bin` | short, the folders of the system |
| `~/.bashrc` | has been read: aliases, your variables | is not read |
| Shell for the line | Bash | `sh` |
| Output | on your screen | sent as a mail, and usually lost |

So the script looked for `prices.csv` in the wrong folder and didn't find `to-euro` at all. The `>` had
created an empty `list.txt` in the home folder before that, because the shell opens the file first.

Three habits make a script independent of where it is started:

1. Go to your folder at the beginning: `cd /home/learner/shelf || exit 1`. Without the `|| exit 1`, it
   would do its work in the wrong place if the folder were missing.
2. Write programs that aren't in `/usr/bin` with their full path, or extend `PATH` at the top of the
   script: `PATH=$PATH:/usr/local/bin`.
3. In the crontab, write the full path to the script and to the log.

**The log** is what turns "it doesn't work" into something you can repair. `>>` adds to the file, so
yesterday's message is still there, and `2>&1` includes the errors. The order matters: `2>&1 >> job.log`
would leave them out.

Before you give a script to cron, try it with `env -i` as in the second hint. What fails there would
fail at six in the morning, too. Or set the job to `* * * * *` for a few minutes, watch the log with
`tail -f`, and then put the real time back.

One more trap waits in the crontab itself: a `%` there means "end of the line". Write `\%`, as in
`date +\%F`, or keep such things in the script.
