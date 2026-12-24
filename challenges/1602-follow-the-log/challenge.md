---
id: follow-the-log
title: Follow the log
module: servers
concept: "Watching a file while new lines are added to it"
introduces: ["tail -f"]
reuses: [tail, "Ctrl+C", file system layout]
check: answer
answer_label: "Code of the error"
expected_answer: "E17"
---

## Story

At each of the six warehouse gates there is a scanner. Whenever a parcel goes through, its scanner
writes a line to `/var/log/scanners.log`. The one at gate 4 has been refusing parcels, because its
battery was low. Ngozi has just put in a new one, and it still refuses.

Now she is standing at gate 4 with a parcel in her hand and scans it every few seconds. You are on the
phone with her. She can't see the log, and you can't see the scanner.

## Goal

Watch `/var/log/scanners.log` while it grows, until gate 4 reports its **next** error. Enter the code of
that error. It looks like `E00`, with other digits.

The five other gates are busy and write to the same file. The errors of gate 4 from before the new
battery are in there as well. They say something else, and they don't count any more.

First look at the end of the file with `tail /var/log/scanners.log`, then once more. You always get a
picture of one moment, and the next lines arrive when it is already out of date.

## Hint 1

`tail` prints the last lines and ends. What you need is a `tail` that doesn't end, but stays and prints
each new line as soon as somebody writes it. Ask `tail --help` for the word "grows".

## Hint 2

The option is `-f`, for "follow". Your prompt won't come back while `tail` is watching. That's how it
should be. When you have seen enough, <kbd>Ctrl</kbd>+<kbd>C</kbd> ends it.

## Hint 3

Run `tail -f /var/log/scanners.log` and wait for a line with `gate 4 ERROR` to appear at the bottom. The
code comes right after it. Then press <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Explanation

**`tail -f FILE`** prints the last ten lines and then waits. Whenever another program adds a line to the
file, `tail` prints it too. It never ends by itself, because it can't know whether there will be another
line. You decide when to stop, with <kbd>Ctrl</kbd>+<kbd>C</kbd>. That only stops `tail`: the program
that writes the log doesn't notice that somebody was watching.

This is how you look at a server when you want to know what happens **while you do something**: start
`tail -f` in one terminal, open the page or press the button that causes trouble, and read what appears.

| Command | Use |
|---|---|
| `tail -f app.log` | follow the file |
| `tail -n 50 -f app.log` | begin with the last 50 lines |
| `tail -f app.log \| grep ERROR` | show only some of the new lines |
| `tail -f app.log mail.log` | follow several files; a heading says where each line comes from |
| `tail -F app.log` | follow the **name**, even if the file is replaced |

The last one matters more than it seems. Many systems rename their logs every night: `app.log` becomes
`app.log.1`, and a new, empty `app.log` takes its place. `tail -f` holds on to the file it has opened.
It goes on watching the old one, where nothing happens any more, and you believe that all is quiet.
`tail -F` notices that there is a new file under the name and changes over. For anything longer than a
few minutes, use the capital letter.

Before you try something out, press <kbd>Enter</kbd> a few times. That puts empty lines on the screen, and
what comes below them is new. If nothing appears at all, there are three possible reasons: nothing
happens, you are watching the wrong file, or the program collects its lines and writes them in larger
portions.

In `less` you can do the same: <kbd>Shift</kbd>+<kbd>F</kbd> waits for new lines, and after
<kbd>Ctrl</kbd>+<kbd>C</kbd> you can scroll and search as usual. And on systems that keep their logs in
the journal, `journalctl -f` does the job of `tail -f`.
