---
id: stop-gracefully
title: Stop gracefully
module: processes
concept: "A script that reacts to the request to stop"
introduces: [trap signals]
reuses: [trap, kill, "&", wait, for over files, "[ ]", exit]
check: state
edit: [write-invoices.sh]
---

## Story

`~/write-invoices.sh` writes one invoice for each order. It works for a while, and sometimes the machine is
restarted in the middle of it, or somebody presses <kbd>Ctrl</kbd>+<kbd>C</kbd>. Last month a customer
received an invoice without a total. The script had been stopped just before it could write the last lines.

## Goal

See it happen first. Type `./write-invoices.sh & sleep 5; kill $!` and compare the files in `~/invoices`:
one of them isn't complete.

Then change `~/write-invoices.sh`, so that it reacts to `kill` (the signal `TERM`) and to
<kbd>Ctrl</kbd>+<kbd>C</kbd> (`INT`) like this:

- It **finishes the invoice** it is working on.
- It doesn't begin another one. Instead, it prints a line with the number of the last order, such as
  `Stopped after order 5102.`, and ends with status 1.

If nobody stops it, everything stays as it is. Leave the pauses (`sleep`) in the script: they stand for
the time that looking up the prices takes.

## Hint 1

You know `trap` from part 9, where it cleaned up at the end of a script. It can also wait for a signal. When
the signal comes, the script doesn't end any more. It carries out what you have told it, and then **goes
on** where it was. That is just what you need here: it only has to remember that somebody wants it to
stop.

## Hint 2

`trap 'stop=yes' TERM INT` does the remembering. Put it before the loop. In the loop, when an invoice is
complete, look at the variable.

## Hint 3

Before the loop:

```sh
stop=no
trap 'stop=yes' TERM INT
```

As the last thing in the loop:

```sh
if [ $stop = yes ]; then
  echo "Stopped after order $number."
  exit 1
fi
```

## Explanation

A signal such as `TERM` normally ends a script on the spot, between any two lines. With
**`trap 'COMMANDS' TERM INT`** you decide yourself what happens. Bash carries out the commands and then goes
on with the script, as if nothing had happened.

So a trap that only sets a variable is a polite "in a moment". The script finishes what it has begun, and
looks at the variable at a place where stopping does no harm.

| | `trap … EXIT` | `trap … TERM INT` |
|---|---|---|
| Runs | when the script ends, for almost any reason | when this signal arrives |
| Afterwards | the script is over | the script goes on, unless the commands contain `exit` |
| Good for | cleaning up | finishing, or saving where you are |

While a command is running, Bash waits for it before it carries out the trap. That's why the script reacts
after the current `sleep`, not in the middle of it. A script that starts something long, `sleep 600` for
example, would keep everybody waiting for ten minutes. <kbd>Ctrl</kbd>+<kbd>C</kbd> is different: the
terminal sends it to the running command as well, so the `sleep` ends early, and then the trap runs.

Usual mistakes:

- **`trap 'exit 1' TERM`.** The script ends at once, and the half-written invoice is still there.
- **`trap '' TERM`** ignores the signal. Then the script goes on to the last order, and sooner or later
  somebody loses patience and uses `kill -KILL`. No trap can prevent that one.
- **A trap for `INT` that only prints something.** <kbd>Ctrl</kbd>+<kbd>C</kbd> then no longer ends the
  script, not even while you are testing it.

When a machine shuts down, every process first gets `TERM`, and after a short time `KILL`. Your script has
these few seconds. So keep the steps small that it wants to finish. If a step takes minutes, it is better to
write into a temporary file and rename it when it is complete. Then a stop in the middle leaves nothing
half done where others can see it.
