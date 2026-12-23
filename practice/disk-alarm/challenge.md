---
id: disk-alarm
title: Disk alarm
kind: script
level: Medium
topics: [disk, conditions, scheduling]
check: state
edit: [disk-alarm.sh]
---

## Task

Twice this year the disk with the product photos was full before anybody noticed. From now on, the
server says something in time. Write `~/disk-alarm.sh`, so that `./disk-alarm.sh LIMIT FOLDER` looks
at the disk (the file system) that FOLDER is on:

| Situation | Output | Exit status |
|---|---|---|
| LIMIT percent full, or less | nothing at all | 0 |
| more than LIMIT percent full | a warning on the error output, with the folder and how full it is | 1 |
| FOLDER doesn't exist, or an argument is missing | a message on the error output | 2 |

The warning can look like this, but the words are up to you:

```
Warning: /home is 97% full (limit: 95%)
```

Use the percentage that the system itself reports. FOLDER can be any folder on that disk, not only
the topmost one. Nothing ever comes out on the normal output.

Then let **cron** do the work: every 15 minutes, with a limit of 80 percent, for `/srv/photos`. Cron
mails you whatever a job says, so no news is good news.

## Hint 1

One command shows how full each file system is, and it takes a folder as an argument. From its
output you need a single number, without the percent sign, to compare it with the limit. Compare
them as numbers. And what does your script do if that command fails?

## Hint 2

`df --output=pcent "$folder"` prints a heading and the percentage. `tail -n 1` and `tr -dc 0-9`
leave the bare number, and `if ((used > limit))` compares. Check `[ -d "$folder" ]` first. For cron,
`crontab -e` opens your list of jobs. Every 15 minutes is `*/15 * * * *`, followed by the command
with the full path of the script.

## Explanation

```sh
used=$(df --output=pcent "$folder" | tail -n 1 | tr -dc 0-9)
if ((used > limit)); then
  echo "Warning: $folder is $used% full (limit: $limit%)" >&2
  exit 1
fi
```

`df` reports on the file system that a folder belongs to, so there's no need to know where that disk
is attached. `tr -dc 0-9` deletes everything that is not a digit: the spaces, the percent sign, the
end of the line.

`[[ $used > $limit ]]` would look right and be wrong. It compares text: `91` comes after `100`, so
there is an alarm at a limit of 100, and `36` comes before `9`, so there is none at a limit of 9.
Use `((used > limit))` or `[ "$used" -gt "$limit" ]`.

An alarm has to be checked for silence, too. If the folder is misspelt, `df` fails, `used` is empty,
and in `(( ))` an empty variable counts as 0. That is less than any limit, so the script would
report that all is well, for years. That's why the folder is checked first and has a status of its
own.

The line in the crontab:

```
*/15 * * * * /home/learner/disk-alarm.sh 80 /srv/photos
```

Five fields say when: minute, hour, day of the month, month, day of the week. `*/15` in the first
means minute 0, 15, 30 and 45. Cron mails the output of each run to the owner of the crontab, if the
machine can send mail. This is the reason for the silence: a job that says "everything is fine" 96
times a day teaches people to delete its mails unread.

To see the percentages of all file systems at once, `df --output=pcent,target` prints both columns,
and `awk` can compare them in one go.
