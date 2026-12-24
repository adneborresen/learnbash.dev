---
id: quiet-night-job
title: "Review: a quiet night job"
module: streams
concept: "Review: every line in its place"
introduces: []
reuses: ["<", ">", ">>", "2>", "2>&1", "{ }", echo, "./"]
check: state
---

## Story

From tomorrow, `~/refunds.sh` runs at night, when nobody looks at a screen. It reads refund requests
from its input, pays each one, and prints a line about it. For orders that don't exist it prints an
error message.

Tonight you start it by hand and make sure that every line ends up where somebody will look for it.
(It is a rehearsal, no money moves. You can run the job as often as you like.)

## Goal

Let `~/refunds.sh` work through the requests in `~/requests.txt`, so that afterwards there are three
files:

- `~/refunds.txt`: only the normal output of the job
- `~/problems.txt`: only its error messages
- `~/night.log`: the nights already in it, unchanged. Below them one line `--- 17 October ---`, and
  then everything the job prints, results and error messages together, in the same order as on the
  screen

Leave `~/refunds.sh` and `~/requests.txt` as they are.

## Hint 1

One run of the job doesn't have to do everything. Think of the three files separately: which of them
gets one kind of output, and which gets both kinds?

## Hint 2

The job doesn't open the request file by itself; its input has to come from there. For the log,
remember that the order in which you redirect two streams matters, and that the old entries must
survive.

## Hint 3

Compare the files with the 9 requests: 6 paid lines in the first, 3 error messages in the second, and
in the log 8 old lines, then the title, then all 9 lines in the order of the requests. If the log
went wrong, Reset brings the earlier nights back.

## Explanation

Two commands are enough:

```sh
./refunds.sh < ~/requests.txt > ~/refunds.txt 2> ~/problems.txt
{ echo "--- 17 October ---"; ./refunds.sh < ~/requests.txt; } >> ~/night.log 2>&1
```

The first gives each stream its own place. The second groups the title with the job and adds both
streams to the log. `2>&1` comes last: at that point stream 1 already leads to the log, and stream 2
is sent to the same place.

It isn't possible to build the log from the two separate files afterwards. All the lines would be
there, but nobody could tell any more which error happened after which refund.

This is the part in one table:

| Redirection | Effect |
|---|---|
| `> file`, `>> file` | results into a file: replace it, add to it |
| `2> file`, `2>> file` | the same for error messages |
| `> file 2>&1` | both into one file, in order |
| `2>&1 \|` | both through a pipe |
| `> /dev/null`, `2> /dev/null` | throw one of them away |
| `\| tee file`, `\| tee -a file` | onto the screen and into a file |
| `< file` | input from a file |
| `<<'EOF'`, `<<< text` | input from the lines below, from one text |
| `<(command)` | output of a command where a file name is expected |
| `{ …; } > file` | one redirection for several commands |

A job that runs alone can only tell you what it wrote down. Results, problems and a full log in known
places are the difference between "it stopped working at some point" and "it stopped on Tuesday, at
order 5160".
