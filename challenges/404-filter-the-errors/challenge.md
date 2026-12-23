---
id: filter-the-errors
title: "Search the errors too"
module: streams
concept: "A pipe carries only normal output, unless you join the streams"
introduces: []
reuses: ["2>&1", "|", grep, wc, "./"]
check: answer
answer_label: "Number of messages"
expected_answer: "36"
---

## Story

`~/newsletter.sh` sends the shop's newsletter to 120 subscribers. It prints one line for each: `sent
to …` as a normal result, or `refused by …` as an error message. (This one is a rehearsal and sends
nothing.)

The mail provider `post.example` had problems last night. Mateo is writing to them and needs to know
how many of the messages went to their addresses.

## Goal

Run `~/newsletter.sh` and count **all** the lines it prints about `post.example` addresses, sent and
refused together. Enter the number.

Begin the way you already know, with `./newsletter.sh | grep post.example`. Then look closely at the
output: do all those lines belong there?

## Hint 1

`grep` should print only lines with `post.example`, and it colours what it found. But some lines have
no colour, and a few are about other providers. They were never searched: some output is going around
the pipe, straight to your screen.

## Hint 2

A pipe connects only stream 1, the normal output. If you send stream 2 to the same place as stream 1
with `2>&1`, the error messages go through the pipe too. That belongs to the command that prints
them, so it comes before the `|`.

## Hint 3

Run `./newsletter.sh 2>&1 | grep post.example | wc -l`. Nothing slips past `grep` this time, and the last
command counts everything.

## Explanation

A **pipe** connects the normal output of the left command to the input of the right one. Stream 2
isn't part of it: error messages still go to the screen, past every `grep` and `wc` behind the pipe.
That is usually what you want, because you see the problem instead of losing it among the data.

When the errors are what you want to search, join the streams first:

```sh
./newsletter.sh 2>&1 | grep post.example | wc -l
```

Bash sets up the pipe before it handles the redirections of a command. So when it reaches `2>&1`,
stream 1 already leads into the pipe, and stream 2 follows it there.

| Command | Counts |
|---|---|
| `./newsletter.sh \| grep post.example \| wc -l` | 20 sent |
| `./newsletter.sh 2>&1 \| grep post.example \| wc -l` | 20 sent and 16 refused |

The usual mistake is to write `2>&1` further to the right, as in `grep post.example 2>&1 | wc -l`.
That joins the streams of `grep`, which has no errors to report. The messages of `newsletter.sh` have
passed by already.

There is a short form for this too: `|&` means the same as `2>&1 |`.

You will need this often, because many programs print more on stream 2 than real errors: warnings,
progress, or details you asked for. If a search finds nothing although you can see the word on your
screen, try `2>&1` before the pipe.
