---
id: ask-it-to-stop
title: Ask it to stop
module: processes
concept: "Asking a process to end, so that it can finish properly"
introduces: [kill]
reuses: [pgrep, cat, ls]
check: state
---

## Story

The newsletter is on its way to 5,000 subscribers, one mail a second, and Leila has just found a wrong
price in it. It has to stop before everybody gets it. But not anyhow: once the price is corrected, it
should go on where it stopped, so that nobody gets the newsletter twice and nobody is left out. The
program that sends it, `newsletter-send`, can take care of that itself, if it gets the chance.

## Goal

Stop the running process `newsletter-send` in a way that lets it finish properly. When it has stopped:

- `~/newsletter/continue-at.txt` contains the address that comes next. The program writes this file
  itself, as its last act.
- `~/newsletter/sending.lock` is gone. The program removes it itself, too.
- `newsletter-form` is still running. It takes the names of new subscribers on the website and has
  nothing to do with the mistake.

## Hint 1

It isn't running in your terminal, so <kbd>Ctrl</kbd>+<kbd>C</kbd> doesn't reach it. You need a way to
send a message to a process somewhere else on the machine. For that you need its number.

## Hint 2

`kill` followed by a process ID asks this process to stop. The name sounds worse than it is: it is a
request, and the program can bring its work to an end first. You know how to find the number.

## Hint 3

Run `pgrep -a newsletter`. It prints two lines. Take the number in front of `newsletter-send` and type it
after `kill`, for example `kill 1234`. Nothing is printed. After a second or two, look again with `pgrep`,
and then look into the folder with `ls ~/newsletter`.

## Explanation

**`kill`** sends a **signal** to a process, a very short message. Without an option it is the signal
`TERM`, short for "terminate", and it means: please stop.

What happens next is up to the program:

- Most programs simply end, at once.
- A program with something to lose can prepare for this signal. `newsletter-send` finishes the current
  mail, writes down which address comes next, removes its lock file, and only then ends.

That is why it can take a moment until the process is gone. `kill` itself doesn't wait and doesn't say
anything. So look with `pgrep` whether it has worked.

You have used a signal before: <kbd>Ctrl</kbd>+<kbd>C</kbd> sends `INT`, "interrupt", to the program that
is running in your terminal. `kill` reaches all the others.

| Message | What it means |
|---|---|
| `No such process` | it has already ended, or the number is mistyped |
| `Operation not permitted` | the process belongs to another user |
| `arguments must be process or job IDs` | you gave `kill` a name instead of a number |

`pkill` takes a name and does both steps in one, finding and asking: `pkill newsletter-send`. Be careful
with it. Like `pgrep`, it also takes names that only contain your word, so `pkill newsletter` stops the
form on the website as well. Try the word with `pgrep -a` first. What `pgrep` lists is what `pkill` hits.

On the internet you will often read `kill -9`. That doesn't ask. It ends the process on the spot: no last
line in a file, no address to continue at, and the lock file stays behind. Here, nobody would know who has
already got the newsletter. The next challenge shows when you need it all the same.
