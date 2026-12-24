---
id: time-limit
title: A time limit
module: processes
concept: "Giving a command only so much time"
introduces: [timeout]
reuses: ["$?", case, for, exit, "#!", chmod]
check: state
edit: [delivery-times.sh]
---

## Story

Each morning, `~/delivery-times.sh` asks the shop's suppliers how long a delivery takes at the moment. On
most days that is a matter of seconds. But sometimes a supplier's server accepts the question and then
never answers. The script waits for it, and waits, and the suppliers after it never get their turn.
Yildiz found it this morning still waiting, since the day before.

## Goal

Run `./delivery-times.sh` and watch it get stuck; <kbd>Ctrl</kbd>+<kbd>C</kbd> ends it. Then change it, so
that every supplier gets **at most 3 seconds**, and all of them are asked, whatever happens before:

- If a supplier answers, its answer is printed, as now.
- If the 3 seconds are over, the script prints `rossi: no answer` (with the name of the supplier).
- If asking fails for another reason, it prints `tanaka: failed`.
- The script ends with status 0 only if every supplier has answered, otherwise with 1.

Leave `~/ask-supplier.sh` alone. It asks one supplier and ends with a status other than 0 if that fails.

## Hint 1

The script itself can't do anything while it waits. So somebody else has to look at the clock and stop
`ask-supplier.sh` when the time is up. There is a command that starts another command and does just that.

## Hint 2

`timeout SECONDS COMMAND` runs the command and stops it if it takes longer. The exit status tells you how
it went. If the command ended by itself, it is the command's own status. If it had to be stopped, it is 124.

## Hint 3

In the loop:

```sh
timeout 3 ~/ask-supplier.sh "$supplier"
case $? in
  0) ;;
  124) echo "$supplier: no answer"; result=1 ;;
  …
esac
```

One more branch is missing, for every other status. Set `result=0` before the loop, and end the script with
`exit $result`.

## Explanation

**`timeout`** starts a command and watches the clock. When the time is up, it sends the command the
signal `TERM`, just like `kill` does.

| What happens | Exit status of `timeout 3 COMMAND` |
|---|---|
| the command ends in time | that of the command |
| the time is up | 124 |

So with one look at `$?` you can tell three things apart: it worked, it failed, it took too long. It is worth
making that difference. "Failed" often means a mistake on your side, "no answer" a problem on the other.

The time can also be written as `0.5`, `10m` or `2h`. Without a letter, it is in seconds.

Usual mistakes:

- **The limit around everything:** `timeout 10 ./delivery-times.sh` saves you from waiting all night. But the
  suppliers after the one that hangs still aren't asked.
- **A limit without a message.** The script gets to its end, a line is missing, and nobody notices. When you
  give up on something, say so, and let the exit status say it, too.
- **`$?` too late.** The status belongs to the last command. If there is an `echo` in between, it is the
  status of the `echo`.
- **`timeout 3 cd …`** or a function of your script. `timeout` can only start programs and scripts.

A program that ignores `TERM` goes on after the time is up, and `timeout` waits with it. For such cases,
`timeout -k 5 3 COMMAND` sends the signal `KILL` 5 seconds later. The exit status is then 137 instead of 124.

Give a limit to everything a script has to wait for when nobody is watching: servers, printers, other
people's programs. Many of them have an option of their own for it, such as `curl --max-time 10`
in part 16.
