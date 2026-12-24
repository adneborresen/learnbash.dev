---
id: is-the-site-up
title: Is the site up?
module: projects
concept: "Project: a watchman that remembers what it saw"
introduces: []
reuses: [curl, "curl -w", "/dev/null", crontab, "${ //}", "[ ]", "$( )", "||", if, exit, "usage message", ">&2", "mkdir -p", rm, quoted variables]
check: state
edit: [watch-site.sh]
other_ways:
  a-list-of-addresses: "One file with a list of all addresses that are down, instead of one file for each of them."
  before-and-now: "Writes down the state after every run, and compares two words: before and now."
---

## Story

Last Friday the website was down from midnight until six. Obinna was on duty. His script looked every minute
whether the site was up, and sent a text message whenever it wasn't. After the twentieth message he switched his
phone off. He would have liked two of them: one when it broke, and one when it was back.

## Goal

Write `~/watch-site.sh`. Each time it runs, it asks a website once, and then it ends:

```
./watch-site.sh http://shop.test/
```

- **The site is up** if it answers within 5 seconds with the status 200. Everything else is **down**: another
  status, no answer at all, or an answer that takes longer.
- **A text message goes out only when that has changed** since the last time:

| Last time | Now | The message |
|---|---|---|
| up | down | `DOWN: http://shop.test/ (503)`, with the status in brackets, or `(no answer)` |
| down | up | `UP: http://shop.test/` |
| the same | the same | none, even if a 503 has become a 500 |

- **An address that was never checked before** counts as up until then.
- **Several sites can be watched**, each with a run of its own. What the script remembers about one doesn't
  change anything for the other.
- **The exit status** is 0 if the site is up and 1 if it is down.
- **The script itself prints nothing.** The only exception is a call without an address: then the line
  `Usage: ./watch-site.sh URL` appears on the error output, and the exit status is 2.

To send a message, use `~/send-text.sh "MESSAGE"`. The phone here is only a file, `~/phone.txt`.

You decide how the site is doing: `http://shop.test/` answers with the status that is in `~/pretend.txt`. So
`echo 503 > ~/pretend.txt` breaks it, and `echo 200 > ~/pretend.txt` repairs it. The word `slow` in the file makes it
take a minute. At `http://shop.test:81/`, nothing answers at all.

## Hint 1

Ask yourself three questions, one after the other: How is the site now? How was it last time? What follows from the
two together? The first is work for `curl`. For the second, the script needs a memory. A variable is gone when the
script ends, so what stays?

## Hint 2

`curl` can print the status alone, without the page. With `-m 5`, short for `--max-time 5`, it gives up after 5
seconds and fails, as it does if nothing answers.

A file is a good memory, and it doesn't even need any contents: it can exist as long as the site is down, and be gone
otherwise. Each address needs a file of its own. An address can't be a file name as it is, because of the `/` in it,
but you know how to replace characters in a value.

## Hint 3

This is the frame. In both cases, look first whether the file is there, and send a message only if that is news:

```sh
mkdir -p ~/.sites-down
down=~/.sites-down/${url//\//_}
status=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$url") || status="no answer"

if [ "$status" = 200 ]; then
  …
  exit 0
fi
…
exit 1
```

Then go through a whole night by hand: 200, 503, 503, 500, 200, `slow`, 200. After each step, look into
`~/phone.txt`.

## Explanation

A script starts from nothing every time. If it should know what was before, it has to write it down. Here the
memory is a file that exists **while the site is down**, and so there are four cases:

| | The file isn't there | The file is there |
|---|---|---|
| Site is up | nothing new | back again: send `UP`, delete the file |
| Site is down | it broke: send `DOWN`, create the file | nothing new |

Only two of the four cases send anything, and at six in the morning Obinna has two messages instead of 360.

**What counts as an answer** is the other half of the work:

```sh
status=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "$url") || status="no answer"
```

- `curl` alone is happy with a 503. A page came back, even if it only says "Service Unavailable". So the script
  looks at the number.
- If nothing answers, `curl` fails and `%{http_code}` is `000`. The part after `||` puts words in its place. It stands
  outside of `$( … )`: with `|| echo "no answer"` inside, both would be in the variable, as `000no answer`.
- Without `-m 5`, `curl` can wait for minutes, or for ever. `cron` starts the next run all the same, and the next.
  In the morning, there are hundreds of them, all waiting. `--connect-timeout` isn't enough: a server that has too
  much to do often still takes the call, and then says nothing.

**Where to keep the memory.** `/tmp` looks tempting, but on many machines it is emptied at every restart. Then the
script forgets that the site was down, and the message `UP` never comes. A folder in your home is safe. It begins with
a dot, so that it isn't in the way.

**Why the script is silent.** `cron` collects everything a job prints, and mails it if that is set up. A script that
says "all is well" every minute teaches people to ignore it. This would be the line for `crontab -e`:

```
* * * * * /home/learner/watch-site.sh https://shop.example/
```

One question is left, and it has no perfect answer: what should come first, the message or the note? If the note is
written and then the message can't go out, nobody is ever told. So the message comes first, and the `&&` lets the note
follow only if it went out. The worst that can happen now is that somebody is told twice.

And who watches the watchman? If this machine goes down together with the website, the night is perfectly quiet.
That's why such a script belongs on another machine than the site.
